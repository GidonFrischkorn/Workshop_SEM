// check_slides.mjs -- deterministic layout check for a rendered deck.
// Usage: node tools/check_slides.mjs <deck.html> [--shots <dir>] [--port N]
// For every slide (all fragments shown) it reports:
//   OVERFLOW  an element that leaves the 1280x720 canvas (8px tolerance)
//   CODE      a code block that scrolls (content larger than its box)
//   KICKER    a content slide inside a unit without the generated .track
//   STYLE     an element carrying an inline style= written in the source
//   ARROW     a Graphviz arrowhead whose tip is inside its node or short of it
// --shots writes one PNG per slide (final fragment state) for a visual pass.
// Exit code 1 when any OVERFLOW or CODE issue is found.
// Needs headless Chrome: run with the sandbox disabled.
import { mkdirSync, writeFileSync } from "node:fs";
import { resolve } from "node:path";
import { pathToFileURL } from "node:url";
import { openChrome, waitForReveal, sleep } from "./cdp.mjs";

const args = process.argv.slice(2);
const deck = args[0];
if (!deck) { console.error("usage: node check_slides.mjs <deck.html> [--shots dir]"); process.exit(2); }
const shots = args.includes("--shots") ? args[args.indexOf("--shots") + 1] : null;
const port = args.includes("--port") ? Number(args[args.indexOf("--port") + 1]) : 9334;

const { send, evalJS, close, consoleErrors } = await openChrome(port);
await send("Emulation.setDeviceMetricsOverride",
  { width: 1280, height: 720, deviceScaleFactor: 1, mobile: false });
// a deck path, or an http(s) URL (OJS needs http: present.sh serves on :8123)
await send("Page.navigate", { url: /^https?:/.test(deck) ? deck : pathToFileURL(resolve(deck)).href });
if (!(await waitForReveal(evalJS, "document.body.classList.contains('kicker-ready')"))) {
  console.error("Reveal or the kicker script never became ready"); await close(); process.exit(1);
}
await evalJS("Reveal.configure({ transition: 'none', backgroundTransition: 'none', controls: false, progress: false })");
await evalJS("document.fonts.ready.then(() => true)");
await sleep(800);
if (shots) mkdirSync(shots, { recursive: true });

const n = await evalJS("Reveal.getSlides().length");
const issues = [];
for (let k = 0; k < n; k++) {
  const res = await evalJS(`(async () => {
    const s = Reveal.getSlides()[${k}];
    const idx = Reveal.getIndices(s);
    Reveal.slide(idx.h, idx.v, s.querySelectorAll('.fragment').length);
    await new Promise(r => setTimeout(r, 350));
    const box = document.querySelector('.reveal .slides').getBoundingClientRect();
    const scale = Reveal.getScale();
    const tol = 8 * scale;
    const out = [];
    const title = (s.querySelector('h2,h3')?.textContent || s.id || '').trim().slice(0, 60);
    const skip = (el) => el.closest('aside.notes, .speaker-notes, .slide-number, .track, script, style') || (el.parentElement && el.parentElement.closest('pre'));
    s.querySelectorAll('*').forEach(el => {
      if (skip(el)) return;
      const cs = getComputedStyle(el);
      if (cs.display === 'none' || cs.visibility === 'hidden' || +cs.opacity === 0) return;
      const r = el.getBoundingClientRect();
      if (!r.width || !r.height) return;
      const over = [];
      if (r.bottom > box.bottom + tol) over.push('bottom +' + Math.round((r.bottom - box.bottom) / scale) + 'px');
      if (r.right > box.right + tol) over.push('right +' + Math.round((r.right - box.right) / scale) + 'px');
      if (r.left < box.left - tol) over.push('left');
      if (r.top < box.top - tol) over.push('top');
      if (over.length) {
        // report the outermost overflowing element only
        const p = el.parentElement;
        const pr = p && p !== s ? p.getBoundingClientRect() : null;
        const parentAlso = pr && (pr.bottom > box.bottom + tol || pr.right > box.right + tol);
        if (!parentAlso) out.push(['OVERFLOW', el.tagName.toLowerCase() + (el.className && typeof el.className === 'string' ? '.' + el.className.split(' ').join('.') : ''), over.join(', ')]);
      }
    });
    s.querySelectorAll('pre code, pre').forEach(el => {
      if (el.scrollHeight > el.clientHeight + 2 || el.scrollWidth > el.clientWidth + 2) {
        out.push(['CODE', el.tagName.toLowerCase(), 'scrolls ' + el.scrollWidth + 'x' + el.scrollHeight + ' in ' + el.clientWidth + 'x' + el.clientHeight]);
      }
    });
    // ARROW: every Graphviz arrowhead tip must sit on the node's border:
    // outside the node's fill, and within 3 units of it.
    s.querySelectorAll('div.cell svg g.edge').forEach(edge => {
      const svg = edge.ownerSVGElement;
      const title = edge.querySelector('title')?.textContent || '';
      const ends = title.split(/->|--/);
      const path = edge.querySelector('path');
      if (ends.length !== 2 || !path) return;
      const len = path.getTotalLength();
      const p0 = path.getPointAtLength(0), p1 = path.getPointAtLength(len);
      edge.querySelectorAll('polygon').forEach(poly => {
        const m = poly.transform.baseVal.consolidate()?.matrix;
        const pts = Array.from(poly.points).map(q => m ? q.matrixTransform(m) : q);
        if (pts.length < 3) return;
        const c = pts.reduce((a, q) => ({ x: a.x + q.x / pts.length, y: a.y + q.y / pts.length }), { x: 0, y: 0 });
        const atEnd = Math.hypot(c.x - p1.x, c.y - p1.y) <= Math.hypot(c.x - p0.x, c.y - p0.y);
        const base = atEnd ? p1 : p0;
        const name = (atEnd ? ends[1] : ends[0]).split(':')[0].trim();
        let tip = pts[0], far = -1;
        pts.forEach(q => { const d = Math.hypot(q.x - base.x, q.y - base.y); if (d > far) { far = d; tip = q; } });
        const node = Array.from(svg.querySelectorAll('g.node')).find(n => n.querySelector('title')?.textContent.trim() === name);
        const shp = node?.querySelector('polygon, ellipse, path');
        if (!shp || far <= 0) return;
        const ux = (tip.x - base.x) / far, uy = (tip.y - base.y) / far;
        // visual tip = geometric tip + the stroke's overshoot: half the edge
        // width for a round join; for a mitre join (half width) / sin(half angle)
        const ew = parseFloat(poly.getAttribute('stroke-width') || path.getAttribute('stroke-width') || '1');
        const i = pts.indexOf(tip);
        const a1 = pts[(i + pts.length - 1) % pts.length], a2 = pts[(i + 1) % pts.length];
        const ang = Math.abs(Math.atan2(a1.y - tip.y, a1.x - tip.x) - Math.atan2(a2.y - tip.y, a2.x - tip.x));
        const half = Math.min(ang, 2 * Math.PI - ang) / 2;
        const round = (poly.getAttribute('stroke-linejoin') || getComputedStyle(poly).strokeLinejoin) === 'round';
        const mitre = half > 0 ? 1 / Math.sin(half) : 1;
        const over = poly.getAttribute('stroke') === 'none' ? 0 : (round || mitre > 4 ? ew / 2 : (ew / 2) * mitre);
        const vx = tip.x + ux * over, vy = tip.y + uy * over;
        const P = (x, y) => { const p = svg.createSVGPoint(); p.x = x; p.y = y; return p; };
        const hit = (x, y) => shp.isPointInFill(P(x, y)) || shp.isPointInStroke(P(x, y));
        // into the border by more than 0.3 units: pokes in; more than 1.5 units
        // short of the border: a gap
        if (hit(vx - ux * 0.3, vy - uy * 0.3)) out.push(['ARROW', title.trim(), 'tip pokes into the node border']);
        else if (!hit(vx + ux * 1.5, vy + uy * 1.5)) out.push(['ARROW', title.trim(), 'tip stops short of the node']);
      });
    });
    s.querySelectorAll('[style]').forEach(el => {
      // the editable plugin builds its toolbars and colour swatches at runtime
      if (el.closest('svg, .cell-output-display, .observablehq, .editable-container, aside.notes, [class*="editable-"], [class*="arrow-color"], [class*="arrow-toolbar"], [class*="arrow-style"]')) return;
      if (['IMG', 'SVG', 'TD', 'TH', 'COL', 'TR'].includes(el.tagName)) return;
      const st = el.getAttribute('style');
      if (/text-align|font-size|color|opacity|background|border|margin|padding/.test(st) && !el.closest('[data-src-style-ok]')) {
        out.push(['STYLE', el.tagName.toLowerCase(), st.slice(0, 60)]);
      }
    });
    return { title, h: idx.h, cls: s.className + ' ' + s.id, hasTrack: !!s.querySelector(':scope > .track'), out };
  })()`);
  const label = `slide ${String(k + 1).padStart(2, "0")} [${res.title}]`;
  res.out.forEach((o) => issues.push([label, ...o]));
  if (!res.hasTrack && !/session|backup|no-track|title-slide/.test(res.cls) && res.title &&
      !(res.cls || "").includes("section-divider")) {
    issues.push([label, "KICKER", "", "no .track (outside a unit?)"]);
  }
  if (shots) {
    const shot = await send("Page.captureScreenshot", { format: "png" });
    writeFileSync(`${shots}/slide-${String(k + 1).padStart(2, "0")}.png`,
      Buffer.from(shot.result.data, "base64"));
  }
}
console.log(`${deck}: ${n} slides`);
for (const i of issues) console.log(i.join("  "));
for (const e of consoleErrors) console.log("CONSOLE  " + e);
const hard = issues.filter((i) => ["OVERFLOW", "CODE", "ARROW"].includes(i[1])).length;
console.log(`SUMMARY overflow/code/arrow=${hard} arrow=${issues.filter((i) => i[1] === "ARROW").length} kicker=${issues.filter((i) => i[1] === "KICKER").length} style=${issues.filter((i) => i[1] === "STYLE").length} console=${consoleErrors.length}`);
await close();
process.exit(hard ? 1 : 0);
