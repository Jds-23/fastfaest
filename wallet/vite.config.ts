import { existsSync, readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { defineConfig, type Plugin } from "vite";
import react from "@vitejs/plugin-react";

const REPOSITORY_ROOT = fileURLToPath(new URL("..", import.meta.url));
const ADDRESSES_FILE = fileURLToPath(new URL("../devnet/addresses.json", import.meta.url));
const ADDRESSES_MODULE_ID = "virtual:devnet-addresses";
const ADDRESSES_RESOLVED_ID = `\0${ADDRESSES_MODULE_ID}`;
const WALLET_PORT = 5174;

function devnetAddresses(): Plugin {
  return {
    name: "devnet-addresses",
    resolveId(id) {
      return id === ADDRESSES_MODULE_ID ? ADDRESSES_RESOLVED_ID : null;
    },
    load(id) {
      if (id !== ADDRESSES_RESOLVED_ID) return null;
      if (!existsSync(ADDRESSES_FILE)) {
        throw new Error(`${ADDRESSES_FILE} is missing: start the devnet (devnet/up) and run devnet/deploy first`);
      }
      this.addWatchFile(ADDRESSES_FILE);
      return `export default ${JSON.stringify(JSON.parse(readFileSync(ADDRESSES_FILE, "utf8")))};`;
    },
  };
}

export default defineConfig({
  plugins: [react(), devnetAddresses()],
  resolve: { dedupe: ["viem"] },
  optimizeDeps: { exclude: ["fastfaest"] },
  worker: { format: "es" },
  build: { target: "es2022" },
  server: { port: WALLET_PORT, strictPort: true, fs: { allow: [REPOSITORY_ROOT] } },
  preview: { port: WALLET_PORT, strictPort: true },
});
