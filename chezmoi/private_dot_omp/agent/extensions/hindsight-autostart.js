// Ensures the local Hindsight daemon (port 9077) is up for omp's native Hindsight backend
// (memory.backend: hindsight). It runs the plugin's own daemon-start.js, the same entry the other
// agents' hooks use, so the profile gets the LLM provider and key from the environment.
import { spawn } from "node:child_process";
import { existsSync, readFileSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";

const HINDSIGHT_DIR = join(homedir(), ".hindsight");
const DAEMON_START = join(HINDSIGHT_DIR, "coding-agents", "dist", "daemon-start.js");
const DEFAULT_PORT = 9077;
const WAIT_MS = 60_000;

// Same port daemon-start.js uses: HINDSIGHT_API_PORT, then apiPort in coding-agent.json.
function daemonUrl() {
  let port = Number(process.env.HINDSIGHT_API_PORT);
  if (!port) {
    try {
      port = Number(JSON.parse(readFileSync(join(HINDSIGHT_DIR, "coding-agent.json"), "utf8")).apiPort);
    } catch {}
  }
  return `http://127.0.0.1:${port || DEFAULT_PORT}`;
}

let inflight = null;

async function healthy(url) {
  try {
    const res = await fetch(`${url}/health`, {
      signal: AbortSignal.timeout(1500),
    });
    return res.ok;
  } catch {
    return false;
  }
}

async function start(ctx) {
  const url = daemonUrl();
  if (await healthy(url)) return;
  if (!existsSync(DAEMON_START)) {
    ctx?.ui?.notify?.(`Hindsight daemon-start.js missing: ${DAEMON_START} (run chezmoi apply)`, "warning");
    return;
  }
  // The file's shebang is `#!/usr/bin/env node`; the child inherits omp's env, which holds the key.
  const child = spawn(DAEMON_START, ["--harness", "omp"], { detached: true, stdio: "ignore" });
  child.on("error", () => {});
  child.unref();
  const deadline = Date.now() + WAIT_MS;
  while (Date.now() < deadline) {
    await new Promise((r) => setTimeout(r, 500));
    if (await healthy(url)) return;
  }
  ctx?.ui?.notify?.(
    `Hindsight daemon not ready after ${WAIT_MS / 1000}s on ${url} (see ~/.hindsight/profiles/coding-agent.log)`,
    "warning",
  );
}

export default function (pi) {
  pi.on("session_start", (_event, ctx) => {
    if (!inflight) {
      inflight = start(ctx)
        .catch(() => {})
        .finally(() => {
          inflight = null;
        });
    }
  });
}
