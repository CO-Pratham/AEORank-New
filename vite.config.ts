import { defineConfig } from "vite";
import react from "@vitejs/plugin-react-swc";
import path from "path";
import { copyFileSync } from "fs";

// https://vitejs.dev/config/
export default defineConfig(({ mode }) => ({
  server: {
    host: "::",
    port: 8080,
  },
  plugins: [
    react(),
    // Plugin to copy .htaccess to dist after build
    {
      name: 'copy-htaccess',
      closeBundle() {
        try {
          copyFileSync('./public/_redirects', './dist/_redirects');
          copyFileSync('./.htaccess', './dist/.htaccess');
          console.log('✅ Copied .htaccess and _redirects to dist folder');
        } catch (err) {
          console.warn('⚠️ Could not copy .htaccess file');
        }
      }
    }
  ],
  resolve: {
    alias: {
      "@": path.resolve(__dirname, "./src"),
    },
  },
  base: "/",
  build: {
    // Increase chunk size warning limit to 1000kb
    chunkSizeWarningLimit: 1000,
    rollupOptions: {
      output: {
        manualChunks: {
          // Split vendor chunks
          'react-vendor': ['react', 'react-dom', 'react-router-dom'],
          'redux-vendor': ['@reduxjs/toolkit', 'react-redux'],
          'ui-vendor': ['lucide-react', 'recharts'],
        },
      },
    },
  },
}));
