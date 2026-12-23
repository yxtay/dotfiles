// Ensures the local hindsight-embed daemon (profile "coding-agent", port 9077)
// is up for omp's native Hindsight backend (memory.backend: hindsight).
import { spawn } from "node:child_process";

const DEFAULT_URL = "http://127.0.0.1:9077";
const PROFILE = "coding-agent";
const WAIT_MS = 12_000;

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
  const url = (process.env.HINDSIGHT_API_URL || DEFAULT_URL).replace(/\/+$/, "");
  if (await healthy(url)) return;
  const child = spawn(
    "uvx",
    ["hindsight-embed@latest", "daemon", "--profile", PROFILE, "start"],
    { detached: true, stdio: "ignore" },
  );
  child.on("error", () => {});
  child.unref();
  const deadline = Date.now() + WAIT_MS;
  while (Date.now() < deadline) {
    await new Promise((r) => setTimeout(r, 500));
    if (await healthy(url)) return;
  }
  ctx?.ui?.notify?.(
    `Hindsight daemon not ready after ${WAIT_MS / 1000}s on ${url} (profile ${PROFILE}; check ~/.hindsight/profiles/${PROFILE}.log)`,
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
