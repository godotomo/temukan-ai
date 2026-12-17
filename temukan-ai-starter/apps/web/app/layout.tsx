import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "TEMUKAN AI — langkah dari masalah nyata",
  description:
    "Temukan sumber resmi dan langkah awal yang relevan dengan kebutuhan masyarakat Indonesia.",
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="id">
      <body>{children}</body>
    </html>
  );
}
