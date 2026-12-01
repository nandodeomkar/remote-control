---
created: 2026-12-01T15:30:55Z
title: Material 3 Expressive redesign — Split Deck layout + Signal look
status: direction-chosen
promoted: false
canvas: https://claude.ai/artifact/MfkFf1C6WJWx6p5nUvuT9K
---

# Material 3 Expressive redesign

**Decision (owner, 2026-12-01): direction C's layout ("Split Deck") with direction B's look ("Signal").**
Not yet on the ROADMAP. Next: a refinement round on the canvas, then promotion to the roadmap, then GSD implementation.

## Why this exists

After 1.8.0 shipped the true-neutral palette (quick 261201-mue), the owner's verdict was still "the app still looks ugly". Earlier the same day: "feels so AI generated, purple bluish everything", with layout/navigation and the keyboard flagged as weak. The ask: redesign with Google's latest Android design philosophy, explore a few iterations, settle on one, then implement it.

## Where the design lives

- **Canvas (claude.ai, private to the owner):** https://claude.ai/artifact/MfkFf1C6WJWx6p5nUvuT9K
  - `Main` — the three directions' first screens side by side
  - `A-Trackpad`, `A-Media`, `A-Keyboard` — A · Pixel Tonal
  - `B-Trackpad`, `B-Media`, `B-Keyboard` — B · Signal
  - `C-Presenter`, `C-Keyboard`, plus C's media + trackpad screen on `Main` — C · Split Deck
- **Local copies:** `canvas/` in this folder (`canvas.json` + one `.dc.html` per board). They are the exact source of every hex, size and radius, but they only render inside the canvas (they load its `support.js`).
- To change the canvas from a new session: Artifact `read` on the URL (the Design type's instructions come back with it), edit, publish to the same URL.

## Research (checked 2026-12-01)

- **Material 3 Expressive (M3E) is still Google's current Android design system.** It shipped with Android 16 in 2025. Android 17 (2026) carries it forward with more blur in the *system* UI; blur is not part of M3E guidance for apps.
- Signature elements: expressive shapes and shape morphing (cookie / burst / sunny silhouettes for the hero action), connected button groups whose buttons squeeze their neighbours, split buttons, floating and docked toolbars, chunky sliders with a bar handle, **Roboto Flex replacing Roboto** (variable width + weight axes), emphasized type, spring-based motion, three tiers of expression.
- Flutter: `m3e_buttons` and `material_3_expressive` exist on pub.dev — evaluate them before hand-rolling shape-morphing buttons.
- Sources: https://developer.android.com/design/ui/wear/guides/get-started/design-language · https://android-developers.googleblog.com/2025/08/introducing-material-3-expressive-for-wear-os.html · https://blog.google/products/android/material-3-expressive-android-wearos-launch/ · https://proandroiddev.com/material-3-expressive-design-a-new-era-9ea77959a262 · https://9to5google.com/2026/01/25/android-17-blur/ · https://pub.dev/packages/m3e_buttons

## The three directions explored

| | Idea | Strength | Cost |
|---|---|---|---|
| **A · Pixel Tonal** | Stock M3E, sage tonal theme (seed #4C8C64), cookie play button, floating toolbar replacing the summon bar | Most native; could follow wallpaper colours | Tonal surfaces carry a faint tint (the mechanism behind the old purple); least distinctive |
| **B · Signal** | True black + one signal-orange accent, oversized controls, scroll-wheel middle button, giant numerals | Continues 1.8.0's neutrals; most distinctive; usable without looking closely | Less "Google", more hardware brand; uppercase micro labels are a strong choice |
| **C · Split Deck** | The owner's own 2026-08-24 split-view idea: tool on top (chips to switch), permanent trackpad/keyboard deck below | Fixes navigation, not just looks: tool + mouse on one screen, nothing covers anything | Each half gets less room (pad ~300px vs ~540px full screen); replaces the Summon Bar plan |

## The chosen design: C's layout × B's look

### Layout (from C)

- **One screen, two halves. No hub grid, no summon overlay, no navigation between a tool and the mouse.**
- **Top half**
  - Header: PC name (20px, 700) · status line (accent dot + `Connected · 6 ms`) · settings icon button (48px).
  - Tool chips, horizontally scrollable, 40px tall: Media · Presenter · Shortcuts · Apps · Clipboard · Browser · Power. Selected chip filled and fully rounded; the others outlined with 12px corners.
  - The selected tool's compact content. Media: prev / hero play / next + volume row. Presenter: Start show + 00:00 timer + a Previous/Next slide pair (Next is the wider, emphasised half). Shortcuts: 3-column grid (Copy, Paste, Undo, Redo, Select all, Find, Snap left, Snap right, Show desktop).
- **Bottom half — the input deck:** a sheet with 32px top corners and a drag handle; a connected [Trackpad | Keyboard] toggle (44px); then either the pad (dot grid, hint `Drag to move the cursor`) above an L/M/R row (56px; L and R wide, M narrow), or the keyboard: modifiers row (Ctrl/Alt/Shift/Win, armed = filled), pad tabs (Type/Arrows/Numpad/Fn), keys (Home/End/PgUp/PgDn row + inverted-T arrows).
- The deck takes ~480–500px of the 844px screen in the mockups.

### Look (from B)

| Token | Hex | Use |
|---|---|---|
| bg | `#0A0A0A` | page |
| surface1 | `#161616` | pad, tiles, deck interior |
| surface2 | `#1F1F1F` | buttons, keys, the deck sheet |
| surface3 | `#2A2A2A` | secondary keys, dot grid, outlines |
| text | `#EDEDED` | primary text |
| muted | `#9C9C9C` | secondary text, micro labels |
| accent | `#FF7A1A` | the ONE colour: primary action, selected chip, armed modifier, connected dot |
| ink | `#0A0A0A` | text and icons on accent |

Contrast (WCAG): text/bg 16.91 · muted/surface3 5.23 · accent/bg 7.59 · ink/accent 7.59 · accent/surface2 6.32.

- **Type:** Roboto Flex. Headings width 125 / weight 800. Micro labels 12px, weight 650, letter-spacing 0.12em, uppercase, muted. Numerals tabular; the hero numeral (volume) at width 151.
- **Shapes:** hero action = 12-lobe "soft burst" (path in `canvas/B-Media.dc.html`); connected groups: outer corners 32, inner 12; icon buttons 48px with 16px corners; pad 40px corners; a selected chip morphs from 12px to fully round.
- **Controls:** L/R wide with a narrow M drawn as a scroll wheel (three ridges); volume = 56px-tall track + 6×72 bar handle + big numeral readout.

### C × B mapping (the C boards are drawn in gold tonal — re-skin them with these)

| In the C boards | Becomes |
|---|---|
| page `#17130B` | bg `#0A0A0A` |
| deck sheet `#2F2921` | surface2 `#1F1F1F` |
| pad / key wells `#241F17` | surface1 `#161616`, dots `#2A2A2A` |
| tonal keys `#54452A` / `#3A342B` | surface2 `#1F1F1F` / surface3 `#2A2A2A` |
| selected chip / primary `#EDC06C` on `#412D00` | accent `#FF7A1A` with ink `#0A0A0A` |
| outlines `#4E4639` | surface3 `#2A2A2A` |
| text `#ECE1D4` / `#D1C5B4` | text `#EDEDED` / muted `#9C9C9C` |
| sunny play shape | B's 12-lobe burst |

## Open questions for the refinement round

1. Is the deck resizable (drag the handle to trade pad space for tool space)?
2. Keep a full-screen trackpad mode for big cursor throws? (The summon-bar note called the full Trackpad screen "the precision surface".)
3. Power's destructive treatment: accent `#FF7A1A` and error `#FF6B6B` sit at similar lightness — decide how the four slide-to-confirm tracks look.
4. Hint text: the keyboard/trackpad hints sit at 2.38:1 today (pre-existing) — the redesign should fix it.
5. Landscape?

## Implementation notes (for the planner)

- Promoting this is a roadmap change: it supersedes the v1.1 Summon Bar overlay model (phases 15–18; 15 is planned, not built) and the hub tile grid. Record it as a Key Decisions reversal, the way `.planning/notes/summon-bar-trackpad-keyboard.md` recorded D-10 / D8-06.
- `lib/theme/tokens.dart` stays the single palette source and stays hand-written (no `ColorScheme.fromSeed`) — quick 261201-mue's principle survives; only the values change. `test/theme_tokens_guard_test.dart` pins today's hexes (#0F0F0F, #181818, #2D2D2D, #E8E8E8, #919191, #4C8DFF) and must move in the same change. #4C8DFF stops being the accent.
- Roboto Flex has to be bundled (or fetched via google_fonts); keep the app's Material Symbols Rounded icon set.
- The suite is 1,029 tests; layout tests around the hub, the summon shell and the trackpad bubble will move.
