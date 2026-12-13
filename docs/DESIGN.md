# Design

Stillliving should feel like a well-made book left open on a quiet table: warm paper, dark ink, one ember accent, and enough space for the number to land.

## Brand

**Name:** Stillliving (one word). The three consecutive Ls are the hinge of the wordmark.

**Tagline:** Still here. Still counting.

**Supporting line:** A quiet view of your life in weeks.

**Mark:** The three Ls become three plain vertical tally strokes on paper, crossed by one ember diagonal: a completed count, a day marked, a life still going. The same source is used for the app icon, Android adaptive/monochrome icon, splash, favicon, and desktop icons.

**Voice:** Calm, direct, never guilt-tripping. No exclamation marks, productivity jargon, streak pressure, or “crush your goals.” State the math honestly, then offer one humane action.

## Palette

The palette is a `ThemeExtension` (`StillPalette`), not a set of hard-coded widget colours.

| Token | Light | Dark | Use |
| --- | --- | --- | --- |
| Paper | `#F6F0E5` | `#12100E` | App background |
| Surface | `#FFFBF4` | `#1C1916` | Cards, sheets |
| Ink | `#1C1A17` | `#F3ECDF` | Primary text |
| Muted ink | `#6E675B` | `#A89E8D` | Secondary text, labels |
| Hairline | `#E5DAC8` | `#302A22` | Borders, rules |
| Ember | `#A94B2F` | `#E18962` | Primary action, today, focus |
| On ember | `#FFFBF4` | `#1C1916` | Text on ember |
| Ember soft | `#F2DCD2` | `#3A241B` | Selected navigation, tint |
| Moss | `#5F6F57` | `#95A585` | Counted days |
| Gold | `#B58B45` | `#D6B36C` | Milestone marks |
| Danger | `#9E3B32` | `#E08A80` | Destructive actions, errors |

### Contrast

Measured with the WCAG relative-luminance formula:

| Pair | Ratio | Verdict |
| --- | --- | --- |
| Light ink / paper | 15.31:1 | AAA |
| Light muted / paper | 4.93:1 | AA normal text |
| Light ember / paper | 4.96:1 | AA normal text |
| Light on-ember / ember | 5.45:1 | AA normal text |
| Light moss / paper | 4.75:1 | AA normal text |
| Light gold / paper | 2.75:1 | Decorative only |
| Dark ink / paper | 16.16:1 | AAA |
| Dark muted / paper | 7.18:1 | AAA |
| Dark ember / paper | 7.19:1 | AAA |
| Dark moss / paper | 7.23:1 | AAA |

Gold is deliberately restricted to dots, rings, and large non-text indicators in the light theme. Mood is always labelled in words; colour is never the only signal.

## Typography

Both typefaces are bundled variable TTFs with their OFL licence files; nothing is fetched at runtime.

- **Fraunces**: display serif. Hero numbers, headlines, pull quotes, the wordmark. Weight axis 400–600, slightly negative tracking at display sizes.
- **Instrument Sans**: UI grotesk. Labels, forms, navigation, body copy, buttons. 400–600.

The theme maps:

| Style | Font | Size / line height |
| --- | --- | --- |
| displayLarge | Fraunces | 64 / 1.02, −1.8 tracking |
| displayMedium | Fraunces | 50 / 1.04 |
| displaySmall | Fraunces | 38 / 1.08 |
| headlineLarge | Fraunces | 30 / 1.12 |
| headlineMedium | Fraunces | 24 / 1.16 |
| titleLarge | Instrument Sans | 20 / 1.25, 600 |
| bodyLarge | Instrument Sans | 16 / 1.6 |
| bodyMedium | Instrument Sans | 14 / 1.55 |
| labelSmall | Instrument Sans | 11 / 1.2, 600, 1.3 tracking |

Micro-labels are uppercase and letter-spaced to create editorial rhythm. Day counts use tabular figures where the platform provides them. The hero deliberately uses Fraunces rather than a monospaced or dashboard-style numeral.

## Layout

Spacing scale: **4 / 8 / 12 / 16 / 24 / 32 / 48 / 64**.

Radii: 8–12 px for controls, 16 px for cards and dialogs, 20 px for the top of sheets. Flat surfaces, hairline rules, no glassmorphism, no decorative gradients, no emoji.

Breakpoints:

- **Compact:** < 640 px. One column, bottom navigation, full-width cards.
- **Medium:** 640–1020 px. One column with wider gutters, bottom navigation.
- **Expanded:** ≥ 1020 px. 232 px left rail, content pane, two-column Today layout.

Content widths:

- Today: 1120 px
- Milestones: 900 px
- Settings: 860 px

## Screen hierarchy

### Onboarding

Two quiet steps, no carousel:

1. “Still here. Still counting.” + a short explanation and **Begin**.
2. Birthdate, horizon slider (20–150, default 75), live day preview, **Begin counting**. The slider stays disabled until a birthdate exists, and its floor rises to the next birthday once the person is older than 20.

The horizon note is explicit: *“A horizon, not a prediction.”* No permissions are requested during onboarding.

### Today

The emotional centre of the app.

1. Date line, percentage lived, settings access in the shell.
2. **Hero:** days remaining at display scale, followed by “days left,” the horizon basis, and days lived.
3. A thin lived/ahead progress bar.
4. Week strip: day initials, dates, ember ring for today, moss fill for counted days, gold dot for notes/milestones. Tapping a past or present day opens the editor.
5. Reflection card: prompt, saved note, labelled mood, counted state, edit action.
6. Stats row (age, weeks lived, days to birthday) opening “Life in numbers.”
7. “Remembered”: the nearest (or a stable daily random) mark behind and milestone ahead, with relative-day copy. The whole card disappears when neither exists.
8. Past-horizon state: honest copy and a direct action to raise the horizon.

### Life

“One square, one day.” The Days view fits one square per day for the whole horizon into the available window, with no page scroll. Hovering enlarges a day and reads out its date, age, mark, mood, note, and milestone; tapping a past or present day opens the editor.

The Weeks view keeps 52 columns, one row per year, decade labels in the gutter. Lived weeks in ink, current week in ember, future weeks as hairlines, milestones as gold dots. It keeps legible squares and scrolls inside the page. Days / Weeks / Years / Months segmented views share one legend that changes with the active view. Hovering gives a quiet caption; tapping opens a week sheet with dates, reflections, milestones, and a route into the year.

The Months view shows 13 cards per life year so the birthday-to-birthday range is fully covered, with the partial first and last months clipped to the in-year days. On desktop, the sidebar collapses to an icon rail for more grid room. The week grid carries a screen-reader summary, because 5–17 px cells are not accessible touch targets on their own.

### Milestones

Timeline grouped into **Ahead** and **Behind**, with date blocks, a hairline spine, gold dots, kind chips, and relative-day copy. Empty state: “No marks yet. The first can be today.”

### Settings

Grouped, hairline-separated sections:

- **You:** birthdate, horizon (disabled until a birthdate exists)
- **Today:** nearest or random marks and milestones
- **Appearance:** system/light/dark, week start
- **Reminders:** platform-aware copy, permission state, time
- **Your data:** export, import, counts, last backup
- **About:** version, privacy statement, typeface licences
- **Reset everything**

Destructive actions always confirm and never silently remove reflections or milestones.

## Components

- **PaperCard**: surface fill, 1 px hairline, 16 px radius, no shadow.
- **SectionLabel**: uppercase Instrument Sans, muted, 1.3 tracking.
- **Hairline**: one-pixel divider using the palette token.
- **BrandWordmark / TallyMark**: three tally strokes and ember slash; never redrawn ad hoc in features.
- **FilledButton**: ember fill, on-ember text, 10 px radius, 48 px minimum height.
- **OutlinedButton**: hairline border, ink text.
- **SegmentedButton**: system/light/dark, week start, and Today marks.
- **Dialogs and sheets**: paper background, no elevation, 16–20 px top radii, drag affordance on mobile.

## Motion

- 250–400 ms fades and 8–12 px translations.
- Progress bars animate once on entry, never loop.
- Hover, focus, and pressed states are quiet: a 3.5% ink wash, ember-soft selection, no bounce.
- Reduced-motion preferences are respected by keeping transitions short and non-essential animation out of the core reading flow.

## Accessibility

- Text contrast is AA or better for all body and UI text; gold is decorative only in light mode.
- Moods are labelled (Low, Tender, Steady, Good, Bright), not colour-only.
- The life grid has an accessible summary and alternate year navigation.
- Day cells expose full dates and state through semantics.
- Buttons use text labels or semantic labels; icon-only controls carry tooltips.
- Layout reflows at phone, tablet, and desktop widths, and text scaling is expected to wrap rather than clip.
- Focus rings use the ember token.

## Brand asset pipeline

`tool/generate_brand_assets.ps1` draws the icon and splash sources with GDI+ (no external design dependency). Then:

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

Generated outputs live in the platform folders; sources stay in `assets/brand/`.
