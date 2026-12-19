import type { Metadata } from "next";
import "./globals.css";
import Header from "@/components/Header";
import Footer from "@/components/Footer";
export const metadata: Metadata = {
  title: "D'Todo Santa Cruz | Variedad · Calidad · Estilo",
  description: "Tu tienda online de variedades. Comprá desde Santa Cruz y enviamos a toda Bolivia."
};
export default function RootLayout({children}:{children:React.ReactNode}) {
  return <html lang="es"><body><div className="topbar">COMPRÁ FÁCIL · PAGÁ POR QR O TRANSFERENCIA · ENVÍOS A TODA BOLIVIA</div><Header/>{children}<Footer/></body></html>;
}
