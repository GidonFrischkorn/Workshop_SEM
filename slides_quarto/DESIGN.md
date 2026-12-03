# SEM workshop slides: design system

The design is the **reduced layout** of the SIDIC 2026 and Bern 2026 talks, adapted for teaching (December 2026). It replaces the September 2026 hexagon system, which is archived with the old decks in `archive/2026-09-decks/`.

**What this file covers.** The rules every unit follows, the layout of the folder, a catalog of the components, and how the old markup maps to the new.

**Where to see it.** `sessions/reference/00_DesignSystem.qmd` shows every component on a slide of its own. Its source is the snippet to copy.

## 1. Folder layout

```
slides_quarto/
  theme/custom.scss            the one stylesheet (change components here, never per slide)
  theme/fonts.css, fonts/      self-hosted Source Sans Pro (offline)
  theme/filters/slide-backgrounds.lua   slide class -> background colour
  theme/js/section-kicker.html          kicker, Graphviz SVG fix, editable chrome
  theme/partials/title-slide.html       blue title slide with the white UZH logo
  R/_common.R                  wk_colors, theme_workshop(), plot_sem_model()
  units/_uNN-name.qmd          content: one unit per file, no YAML, never rendered alone
  sessions/_metadata.yml       shared deck options for everything under sessions/
  sessions/<program>/<deck>.qmd  thin session decks that include units
  sessions/reference/00_DesignSystem.qmd  the reference deck
  programs/<program>.yml       which units run in which session
  tools/check_slides.mjs       layout check (overflow, kicker, inline styles) + screenshots
  tools/print_pdf.mjs          slides PDF, or handout PDF with the notes (--handout)
```

**Path rule.** Every deck sits exactly two levels below `slides_quarto/`, at `sessions/<program>/<deck>.qmd`. The relative paths in `_metadata.yml` and the title partial depend on that. Inside a unit, two kinds of path apply:
- **Images:** `../../images/<file>`. Units are resolved from the including deck.
- **R files:** `here::here("slides_quarto/…")`.

Decks are rendered with `embed-resources: true`, so each session becomes one self-contained HTML file.

## 2. Rules

1. **Title = the take-home.** Each slide title is one short sentence that states what the slide shows. It is not a topic label: "Fit indices have conventional cut-offs", not "Fit indices".
2. **Body = figure, diagram or labels.** Keep readable prose to about 15 words per slide. Use short phrases rather than sentences: `.labels`, `.chips`, `.cards`, `.pipeline`. Definitions may stand on a slide as one short line.
3. **Sentences go in the notes.** Every explanation goes in `::: notes`. Notes are written as readable prose, because `tools/print_pdf.mjs --handout` prints them on their own page after each slide, and that PDF is the participants' handout. Mark each click with `▸` in the order you speak. Presenter-only remarks (timing, "ask the room") go in a final line that starts with `Presenter:`.
4. **One click per `▸`.** Fragments follow the order of the notes. Titles, the `.src` footer and the kicker are on screen from the start.
5. **Sources go in `.src`.** Each slide that shows a published figure, number or claim carries a `[Author (Year) …]{.src}` footer. Figure captions are hidden on screen. Keep `fig-cap` for accessibility and put the essentials in `.src`. Citations come from a source already in the deck or from the Zotero library. Write `[source needed]{.needed}` rather than reconstructing one. As a footer, nest it: `[[source needed]{.needed}]{.src}`.
6. **No `style=` attributes.** If a component is missing, the slide uses the nearest existing one, and the request goes to `local/redesign/requests-<agent>.md`. Components are added to `theme/custom.scss` only.
7. **No hand-written kicker.** The kicker (UNIT · SECTION, top left) is generated from the dividers. Do not write `.track`.
8. **Graphviz (`{dot}`):**
   - Font `Source Sans Pro` at size 14 or larger (16 is the default in the reference deck).
   - Colours:
     - ink `#1a2340` for lines and text
     - blue `#0028a5` for the focal element
     - orange `#dc6800` for a highlight
     - grey `#7f7f7f` for de-emphasis
     - red `#c53030` only for misfit or errors
   - Edge labels are white-filled offset nodes (`style=filled, fillcolor=white`), or `shape=plaintext` nodes where they do not overlap an edge, not text on the arrow.
   - Decisions in a workflow are step boxes too (the orange `.hl` variant for the question), not diamonds: arrowheads into diamond corners cannot be placed cleanly.
   - Write Graphviz attributes without spaces (`style=filled`); the static grep in section 6 skips `{dot}` cells.
   - Workflow and process diagrams use the step-box look of `.pipeline`: `shape=box, style="rounded,filled", color="#0028a5", fillcolor="#eef1f8", fontcolor="#0028a5", penwidth=2`, edges `penwidth=2`. The highlighted step is orange (`color="#dc6800", fillcolor="#fff4ea", fontcolor="#b55400"`). Rounded, filled boxes mean process steps only: observed variables in path diagrams stay plain rectangles, latent variables stay ellipses.
   - Arrowheads end on the node border: `theme/js/section-kicker.html` moves every Graphviz arrowhead back by half the node border plus the stroke overshoot at render time (further for edges that meet the outline at a slant), so write edges normally (no manual `headclip`, no shortened coordinates). Curved or back edges between boxes use compass ports (`rev:e -> spec:e`), so they meet a straight side, not a rounded corner. `tools/check_slides.mjs` reports any tip that pokes into a border or stops short (`ARROW`).
   - Never set `fig-width`/`fig-height` on a `{dot}` cell. Size the diagram with a `.dg-*` slide class instead.
9. **ggplot:** `theme_workshop()` and `wk_colors` (in `R/_common.R`). No hex colours written in the chunk.
10. **Figure chunks** carry `label: fig-<name>` and `fig-cap:`.
11. **Math:** MathML only. Write `\text{…}` and avoid `\mathcal{}`, which renders as an empty box offline.
12. **Units are schedule-free.** Day overviews, timetables, breaks, "by noon you can", cross-day recaps and the thank-you slide belong in the session deck, not in a unit. A unit must make sense in any program.

## 3. Slide types

| Markup | Use |
|---|---|
| `## Title {.section-divider data-unit="07"}` | Unit opener (blue). The title becomes the kicker of the unit. Body: `.labels` listing 2–3 things participants can do afterwards |
| `## Title {.section-divider}` | Section inside a unit (blue). Becomes the second part of the kicker |
| `## Title` | Content slide (white). Add `.vcenter` to balance a short body below the title band: a third of the free space goes above it, at most 100 px, so the body starts 90–190 px from the top on every slide |
| `## {.question-slide}` + `### Check: …` | Retrieval check (blue, centred). Put the answer behind a `.fragment` |
| `## Title {.exercise-slide}` | Exercise (blue tint, orange bar). The task goes in `::: {.exercise data-label="Exercise 5 · 20 min"}` |
| `## Claim {.anchor .claim-slide}` | One large claim (blue). Use once per unit at most |
| `## Title {.anchor .takehome-slide}` + `::: takehome` (numbered list) | Unit close: at most three take-homes |
| `## Title {.backup}` | After the unit's take-home. Grey "Backup" kicker, no unit kicker |
| `## Title {.session}` | Session deck slides only (timetable, break, close). No kicker, and the unit resets |

The backgrounds come from the class through the Lua filter. Never write `background-color`.

## 4. Component catalog

All of these appear in the reference deck. The class names are the CSS; the markup is Quarto divs and spans.

| Component | Markup | Notes |
|---|---|---|
| Labels | `::: labels` + list | Blue dots. A nested list or `ul.sub` gives hollow dots, an `ol` gives a ladder. `b.c-blue/.c-orange/.c-red/.c-grey` colour keywords to match figure series |
| Punch | `::: {.punch .fragment}` | The one conclusion, blue and bold, usually last |
| Chips | `::: chips` + `[ML]{} [MLR]{.hl} [Bayes]{.muted}` | Tags. `.chip-label` gives an uppercase caption above them |
| Pill | `[prior]{.pill .prior}` | Inline roles: `.prior`, `.likelihood`, `.posterior` |
| Stats | `::: stats` > `::: stat` with `**301**` + `[children]{}` | A big number with a small label; `::: {.stats .center}` centres the row |
| Concept tree | `::: concept` > `::: whole` (kicker, `**Head**`, `[detail]{}`) + `::: parts` > `::: {}` per part | A concept and its parts: the whole in solid blue on top, 2–4 parts in shaded boxes below, joined by tree lines without arrowheads (composition, not sequence). `.hl`, `.bad`, `.muted` on parts |
| Cards | `::: cards` > `::: {}` per card: `[kicker]{.verb}`, `**Head**`, a short line | 2–4 parallel items with no hierarchy, in rounded, shaded step boxes. `.hl` (orange), `.bad` (red), `.muted`. `.cards.stack` stacks them vertically, `.cards.compare` is the tight version. `.step` is a numbered disc |
| Pipeline | `::: pipeline` > `::: {}` per step: `**Step**` + `[detail]{}` | Workflow: rounded, shaded step boxes, arrows from border to border. `.vertical` runs top to bottom. `.hl` marks the current step, `.muted` an out-of-scope one, `.bad` a step that fails. `::: pipeline-result` adds a line below |
| Formula box | `::: {.formula-box data-tag="CFA"}` + `$$…$$` | `.lg` makes it bigger. `::: formula-pair` puts two side by side |
| Exercise | `::: {.exercise data-label="Exercise 3 · 20 min"}` | Orange outlined box. Usually on an `.exercise-slide` |
| Callouts | `::: callout-note` / `callout-important` / `callout-tip` | Simple style: blue / orange / grey. Use at most one per slide |
| Console | ```` ```{.console} ```` | Printed R output (lavaan summaries). Show only the lines that matter |
| Code sizing | slide `.code-lg` (≤ 8 lines), `.code-md` (9–12), chunk `#| class-source: code-small` | Longer code: split the slide |
| Argument highlight | `<span class="arg-hl fragment custom">model</span>` in a raw-HTML code block | Lights up on its click |
| Threshold bar | `::: threshold` + `[< .05 close]{.good w=5} [.05–.08 fair]{.ok w=3} [.08–.10]{.meh w=2} [> .10 poor]{.poor w=2}`, with `[RMSEA]{.threshold-label}` above | Fit-index cut-offs. `w` (1–12) = the band's share of the axis, proportional to its value range. Every band carries its range as text. Name the source of the bands in `.src` |
| Fit verdicts | `[good]{.fit-good}`, `.fit-acceptable`, `.fit-poor` | |
| Tables | pipe tables | Booktabs style. Slide `.tbl-lg` for a short table on a slide of its own. `tr.hl` / `td.hl` mark the row to look at |
| Caption line | `::: caption-line` | One centred grey line under a figure or code block |
| Recap | `::: recap` + list | Grey list; the open question goes in `**bold**` |
| Do / don't | `::: do-dont` > `::: {}` and `::: {.dont}`, each with `[follow]{.verb}` | Two columns, blue against red. The verb is free text (`good`/`bad`, `use`/`with care`); a short list in a column renders without bullets |
| Source footer | `[Bollen (1989), ch. 1]{.src}` | Bottom left, 15 px |
| Status / needed | `[preprint]{.status}`, `[source needed]{.needed}` | `.needed` never ships |
| Diagram size | slide `.dg-xl/.dg-lg/.dg-md/.dg-sm/.dg-fill` | Target height for `{dot}` and figure cells |
| Columns | `:::: {.columns .vcenter}` | `.vcenter` centres the columns against each other |
| Staged figure | `::: {.r-stack .build}`, with every stage drawn at the same size | Stages 2+ get `.fragment` |
| Type ladder | slide `.small` (0.82) / `.smaller` (0.7) | Last resort. Split the slide first |
| Portrait | `![](../../images/portrait_gidon.jpg){.portrait width=220}` | Round crop |
| Faces row | `::: {.faces .row}` > `::: face` | Thank-you slide (session deck) |

## 5. Mapping from the September 2026 markup

| Old | New |
|---|---|
| `.hex-cluster` with `.hex .anchor` + satellites | `.concept` (anchor = `.whole`, satellites = `.parts`); with more than four satellites, `.labels` with a bold first item |
| `.hexes` (numbered chips) | `.pipeline` (sequence) or `.cards` (parallel items) |
| `.hexes-stagger` timetable | a pipe table on a `.session` slide (session deck) |
| `.hex.berry/.orange/…` colour coding | `.chips` with `.hl`/`.muted`, or `b.c-*` keywords in `.labels` |
| `.statement` | `.anchor .claim-slide`, or `.vcenter` + `.punch` |
| `.takeaway` | `.punch` |
| `.split` | slide `.vcenter` + `:::: {.columns .vcenter}` |
| `.center-v` | slide `.vcenter` |
| `.callout-exercise` | `::: {.exercise data-label="…"}` |
| `.no-badge` | (gone) unit slides get the kicker; session slides use `.session` |
| hand-drawn console `<div style=…>` | ```` ```{.console} ```` |
| centred `<p style="text-align:center">` | `::: caption-line` |
| `opacity: 0.5` recap | `::: recap` |
| coloured `<span style="color:…">` | `b.c-*` inside `.labels`, `.pill`, `.fit-*` |
| `fontcolor="#333333"` and other greys in dot | ink `#1a2340` (or remove it: node defaults are ink) |
| UZH CD colours in figures (apple, berry, gold, cyan) | `wk_colors` (blue/orange/grey/red/green) |
| `source("R/plot_sem_model.R")` | already loaded by `R/_common.R` in the session setup chunk |

## 6. Checks before a unit is done

Run these from the repo root. Rendering and checking need the session deck that includes the unit.

```sh
cd slides_quarto/sessions/2027-01
timeout 900 quarto render d2-am.qmd > /tmp/render.log 2>&1; echo "EXIT $?" >> /tmp/render.log
cd ../../..
node slides_quarto/tools/check_slides.mjs _output/slides_quarto/sessions/2027-01/d2-am.html --shots /tmp/shots
# outside {dot} cells (Graphviz style= attributes are fine)
awk '/^```\{dot\}/{d=1} /^```$/{d=0} !d' slides_quarto/units/_u07-*.qmd | grep -nE 'style=|hex|\.statement|\.split|center-v|takeaway|callout-exercise|no-badge'
```

**Expected results:**
- Render ends with `EXIT 0`.
- `SUMMARY overflow/code/arrow=0 arrow=0 kicker=0 style=0 console=0`.
- The grep returns no hits.

**Practicalities:**
- Render one file per `quarto render` call.
- Quarto's Sass cache and headless Chrome need the sandbox disabled: Chrome cannot create its profile socket inside it.
- The tools need Node ≥ 22 (`/opt/homebrew/bin/node`).
- Parallel checks use different `--port` values (default 9334). A port still held by an earlier Chrome is refused, so console errors from one deck cannot leak into another deck's report.
- Every `{ojs}` cell needs `//| eval: true`: the shared `execute: eval: false` (display-only R code) also switches OJS cells off, and they then compile to nothing. A cell that only loads a library adds `//| output: false`. `require()` loads from the jsDelivr CDN, so OJS demos need internet in the room.
- Decks with `{ojs}` cells (u08, u13) log `setLocalResolver` under `file://`: OJS needs http. Check them served (`python3 -m http.server 8124 -d _output/slides_quarto`, then pass `http://127.0.0.1:8124/sessions/2027-01/d2-am.html` to `check_slides.mjs`) and expect `console=0` there.
