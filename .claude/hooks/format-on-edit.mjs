#!/usr/bin/env node
// gerado por cursor2claude — equivalente ao "editor.formatOnSave" do Cursor.
// Formata o arquivo que o Claude acabou de editar. Nunca bloqueia: sai sempre com 0.
import { spawnSync } from "node:child_process";
import { existsSync, readFileSync } from "node:fs";
import { join, extname } from "node:path";

let input = "";
try { input = readFileSync(0, "utf8"); } catch { process.exit(0); }
let file;
try { file = JSON.parse(input)?.tool_input?.file_path; } catch { process.exit(0); }
if (!file || !existsSync(file)) process.exit(0);

const root = process.env.CLAUDE_PROJECT_DIR || process.cwd();
const ext = extname(file).toLowerCase();
const run = (cmd, args) => spawnSync(cmd, args, { cwd: root, stdio: "ignore", shell: process.platform === "win32", timeout: 25000 });
const q = (p) => (process.platform === "win32" ? `"${p}"` : p);

if (ext === ".dart") {
  if (/\.(g|freezed|gr|config)\.dart$/.test(file)) process.exit(0);
  const useFvm = existsSync(join(root, ".fvmrc")) && spawnSync("fvm", ["--version"], { stdio: "ignore", shell: process.platform === "win32" }).status === 0;
  useFvm ? run("fvm", ["dart", "format", q(file)]) : run("dart", ["format", q(file)]);
} else if ([".ts", ".tsx", ".js", ".mjs", ".jsx", ".json", ".scss", ".css", ".html", ".md"].includes(ext)) {
  const hasPrettier = [".prettierrc", ".prettierrc.json", ".prettierrc.js", "prettier.config.js"].some((f) => existsSync(join(root, f)))
    && existsSync(join(root, "node_modules", ".bin", process.platform === "win32" ? "prettier.cmd" : "prettier"));
  if (hasPrettier && ext !== ".md") run("npx", ["--no-install", "prettier", "--write", q(file)]);
}
process.exit(0);
