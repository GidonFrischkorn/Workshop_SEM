// print_pdf.mjs -- print a rendered deck to PDF through headless Chrome.
// Usage: node tools/print_pdf.mjs <deck.html> <out.pdf> [--handout] [--port N]
//   default    one page per slide, final fragment state (reveal print-pdf)
//   --handout  each slide followed by a page with its speaker notes
//              (reveal showNotes: separate-page), the participant handout
// Replaces export_pdf_handout.sh (decktape cannot print notes).
// Needs headless Chrome: run with the sandbox disabled.
import { writeFileSync } from "node:fs";
import { resolve } from "node:path";
import { pathToFileURL } from "node:url";
import { openChrome, sleep } from "./cdp.mjs";

const args = process.argv.slice(2);
const [deck, out] = args;
if (!deck || !out) { console.error("usage: node print_pdf.mjs <deck.html> <out.pdf> [--handout]"); process.exit(2); }
const handout = args.includes("--handout");
const port = args.includes("--port") ? Number(args[args.indexOf("--port") + 1]) : 9334;

const url = pathToFileURL(resolve(deck)).href + "?print-pdf" +
  (handout ? "&showNotes=separate-page" : "");
const { send, evalJS, close } = await openChrome(port);
await send("Emulation.setEmulatedMedia", { media: "print" });
await send("Page.navigate", { url });
let pages = 0;
for (let i = 0; i < 240; i++) {
  await sleep(500);
  pages = await evalJS("document.querySelectorAll('.pdf-page').length");
  const ready = await evalJS("!!(window.Reveal && Reveal.isReady && Reveal.isReady())");
  if (ready && pages > 0) break;
}
await sleep(3000); // images and fonts settle
pages = await evalJS("document.querySelectorAll('.pdf-page').length");
console.log("pdf-page elements:", pages);
const r = await send("Page.printToPDF", { preferCSSPageSize: true, printBackground: true,
  displayHeaderFooter: false, marginTop: 0, marginBottom: 0, marginLeft: 0, marginRight: 0 });
if (!r.result?.data) { console.error("printToPDF failed", JSON.stringify(r.error)); await close(); process.exit(1); }
writeFileSync(out, Buffer.from(r.result.data, "base64"));
console.log("wrote", out);
await close();
process.exit(0);
