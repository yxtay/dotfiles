// Ensures the local Hindsight daemon is up for omp's native Hindsight backend
// (memory.backend: hindsight). daemon-start.js is the entry the other agents' hooks use: it reads
// ~/.hindsight/coding-agent.json, exits if the daemon is already healthy, and otherwise starts it
// with the LLM provider and key from this process's environment. Failures go to Hindsight's log.
import { spawn } from "node:child_process";
import { existsSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";

const DAEMON_START = join(homedir(), ".hindsight", "coding-agents", "dist", "daemon-start.js");

export default function (pi) {
  pi.on("session_start", (_event, ctx) => {
    if (!existsSync(DAEMON_START)) {
      ctx?.ui?.notify?.(`Hindsight daemon-start.js missing: ${DAEMON_START} (run chezmoi apply)`, "warning");
      return;
    }
    // The file's shebang is `#!/usr/bin/env node`.
    const child = spawn(DAEMON_START, ["--harness", "omp"], { detached: true, stdio: "ignore" });
    child.on("error", () => {});
    child.unref();
  });
}
