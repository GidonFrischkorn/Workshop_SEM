// cdp.mjs -- minimal Chrome DevTools Protocol driver (no npm dependencies).
// Adapted from ComputationalValidity/talks/sidic_2026/tools/print_pdf.mjs.
// Headless Chrome cannot run inside the Claude Code sandbox: run the tools
// that use this with the sandbox disabled.
import { spawn } from "node:child_process";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

const CHROME = process.env.CHROME ||
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome";
export const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

export async function openChrome(port = 9333) {
  if (typeof WebSocket === "undefined") {
    throw new Error("Node " + process.version + " has no global WebSocket: use Node >= 22 (e.g. /opt/homebrew/bin/node)");
  }
  // a Chrome still alive on this port (previous run) would be silently reused,
  // leaking its console errors into this run: refuse instead
  try {
    await fetch(`http://127.0.0.1:${port}/json/version`);
    throw new Error(`port ${port} is already in use (a Chrome from an earlier run?): pass --port N`);
  } catch (e) { if (String(e.message).startsWith("port ")) throw e; }
  const profile = mkdtempSync(join(tmpdir(), "cdp-"));
  const proc = spawn(CHROME, ["--headless=new", "--disable-gpu",
    `--remote-debugging-port=${port}`, `--user-data-dir=${profile}`,
    "--allow-file-access-from-files", "--hide-scrollbars", "about:blank"],
    { stdio: "ignore" });
  let wsUrl;
  for (let i = 0; i < 80 && !wsUrl; i++) {
    try {
      const list = await (await fetch(`http://127.0.0.1:${port}/json/list`)).json();
      wsUrl = list.find((t) => t.type === "page")?.webSocketDebuggerUrl;
    } catch { /* not up yet */ }
    if (!wsUrl) await sleep(250);
  }
  if (!wsUrl) { proc.kill(); throw new Error("Chrome debugger did not come up"); }
  const ws = new WebSocket(wsUrl);
  await new Promise((r) => ws.addEventListener("open", r));
  let id = 0;
  const pending = new Map();
  const consoleErrors = [];
  ws.addEventListener("message", (ev) => {
    const m = JSON.parse(ev.data);
    if (m.id && pending.has(m.id)) { pending.get(m.id)(m); pending.delete(m.id); }
    if (m.method === "Runtime.exceptionThrown") {
      consoleErrors.push(m.params.exceptionDetails?.exception?.description ||
        m.params.exceptionDetails?.text);
    }
    if (m.method === "Runtime.consoleAPICalled" &&
        ["error", "warning"].includes(m.params.type)) {
      consoleErrors.push(m.params.type + ": " +
        m.params.args.map((a) => a.value ?? a.description).join(" "));
    }
  });
  const send = (method, params = {}) => new Promise((res) => {
    const i = ++id; pending.set(i, res); ws.send(JSON.stringify({ id: i, method, params }));
  });
  const evalJS = async (expr) => {
    const r = await send("Runtime.evaluate",
      { expression: expr, returnByValue: true, awaitPromise: true });
    if (r.result?.exceptionDetails) {
      throw new Error("evalJS: " + JSON.stringify(r.result.exceptionDetails.exception?.description));
    }
    return r.result?.result?.value;
  };
  const close = async () => {
    try { ws.close(); } catch {}
    const exited = new Promise((r) => proc.once("exit", r));
    proc.kill();
    await Promise.race([exited, sleep(5000)]);
  };
  await send("Page.enable");
  await send("Runtime.enable");
  return { send, evalJS, close, consoleErrors };
}

export async function waitForReveal(evalJS, extra = "true") {
  for (let i = 0; i < 240; i++) {
    await sleep(500);
    const ok = await evalJS(`!!(window.Reveal && Reveal.isReady && Reveal.isReady()) && (${extra})`);
    if (ok) return true;
  }
  return false;
}
