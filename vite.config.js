import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

// Servie sur https://gabonnettoyage.net/devis/ (hébergement mutualisé Hostinger).
// DEVIS_BASE=/ permet de reconstruire pour une racine de domaine.
export default defineConfig({
  base: process.env.DEVIS_BASE || "/devis/",
  plugins: [react()],
});
