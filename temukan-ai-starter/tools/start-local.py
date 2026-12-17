"""Bootstrap and run TEMUKAN AI locally (Python 3.11+ and Node.js 20.9+)."""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import threading
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
API_DIR = ROOT / "apps" / "api"
WEB_DIR = ROOT / "apps" / "web"
VENV_DIR = API_DIR / ".venv"


def run_setup(command: list[str], *, cwd: Path) -> None:
    subprocess.run(command, cwd=cwd, check=True)


def relay(label: str, process: subprocess.Popen[str]) -> None:
    assert process.stdout is not None
    for line in process.stdout:
        print(f"[{label}] {line}", end="", flush=True)


def main() -> int:
    if sys.version_info < (3, 11):
        print("Python 3.11 atau lebih baru diperlukan.", file=sys.stderr)
        return 2
    if shutil.which("node") is None or shutil.which("npm") is None:
        print("Node.js 20.9+ dan npm diperlukan. Instal Node.js, lalu jalankan skrip ini kembali.", file=sys.stderr)
        return 2
    node_version = subprocess.check_output(["node", "--version"], text=True).strip().lstrip("v").split(".")
    if tuple(map(int, node_version[:2])) < (20, 9):
        print(f"Versi Node.js {'.'.join(node_version)} terlalu lama; perlu 20.9 atau lebih baru.", file=sys.stderr)
        return 2

    python_exe = VENV_DIR / ("Scripts/python.exe" if os.name == "nt" else "bin/python")
    if not python_exe.exists():
        print("Membuat virtual environment Python…")
        run_setup([sys.executable, "-m", "venv", str(VENV_DIR)], cwd=ROOT)
    check = subprocess.run(
        [str(python_exe), "-c", "import fastapi,uvicorn,sqlalchemy,cryptography,httpx,itsdangerous"],
        cwd=API_DIR,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    if check.returncode:
        print("Memasang dependensi API…")
        run_setup([str(python_exe), "-m", "pip", "install", "-r", "requirements.txt"], cwd=API_DIR)
    run_setup([str(python_exe), "bootstrap_local.py"], cwd=API_DIR)

    if not (WEB_DIR / "node_modules" / "next").exists():
        print("Memasang dependensi web…")
        run_setup(["npm", "ci"], cwd=WEB_DIR)

    print("\nTEMUKAN AI berjalan di http://localhost:3000")
    print("Admin: http://localhost:3000/admin | API docs: http://localhost:8000/docs")
    print("Tekan Ctrl+C pada jendela ini untuk menghentikan kedua server.\n")
    api = subprocess.Popen(
        [str(python_exe), "-m", "uvicorn", "app.main:app", "--host", "127.0.0.1", "--port", "8000", "--reload"],
        cwd=API_DIR,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
        encoding="utf-8",
        errors="replace",
        bufsize=1,
    )
    web_env = os.environ.copy()
    web_env["TEMUKAN_API_ORIGIN"] = "http://127.0.0.1:8000"
    web = None
    try:
        threading.Thread(target=relay, args=("API", api), daemon=True).start()
        time.sleep(1)
        if api.poll() is not None:
            return api.returncode or 1
        web_command = "npm.cmd run dev" if os.name == "nt" else "npm run dev"
        web = subprocess.Popen(
            web_command,
            cwd=WEB_DIR,
            env=web_env,
            shell=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
            encoding="utf-8",
            errors="replace",
            bufsize=1,
        )
        threading.Thread(target=relay, args=("WEB", web), daemon=True).start()
        while api.poll() is None and web.poll() is None:
            time.sleep(0.5)
        if api.poll() is not None:
            print("Server API berhenti.", file=sys.stderr)
            return api.returncode or 1
        print("Server web berhenti.", file=sys.stderr)
        return web.returncode or 1
    except KeyboardInterrupt:
        print("\nMenghentikan server…")
        return 0
    finally:
        for process in (web, api):
            if process is not None and process.poll() is None:
                if os.name == "nt":
                    subprocess.run(["taskkill", "/PID", str(process.pid), "/T", "/F"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=False)
                else:
                    process.terminate()
        for process in (web, api):
            if process is not None:
                try:
                    process.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    process.kill()


if __name__ == "__main__":
    raise SystemExit(main())
