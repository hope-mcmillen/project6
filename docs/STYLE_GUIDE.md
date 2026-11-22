# FitCheck AI style guide

The app follows this guide. The tokens and component styles live in
`lib/core/theme/app_theme.dart` (see [Flutter mapping](#flutter-mapping)), and
screens read colors from `Theme.of(context)` instead of hard-coding them.

## Concept: find your fit

The look comes from a retro word-search poster: warm paper, heavy black ink,
and bright marker-pill highlights.

- **The closet is the grid.** Clothing items sit in square tiles with ink borders.
- **The AI finds the outfit.** Picked items get a tomato pill or fill, like a
  word circled in a word search.
- **Stickers add the fun.** Badges such as "AI pick" or "Worn 3×" are yellow
  starburst stickers. Use them sparingly.

### When to go full poster

| Poster style (loud) | Calm style (paper and ink) |
| --- | --- |
| Welcome screen | Closet list and filters |
| Empty states ("Your closet's empty") | Add item and tag review forms |
| AI outfit results and the Fit Check reveal | Item details |
| Onboarding and celebration moments | Settings, privacy, age gate |

Calm screens still use the palette and type. They just skip the grid lines,
stickers and big display type.

## Color

Tomato leads. It's the only color for primary actions and selection. Cobalt
and sun are supporting colors for tags, badges and stickers. Never use them as
a second primary button.

### Light tokens

| Token | Hex | Use | Text on it |
| --- | --- | --- | --- |
| `paper` | `#EEEBE4` | Scaffold background | Ink (15.5:1) |
| `card` | `#FAF8F3` | Cards, sheets, inputs | Ink (17.4:1) |
| `ink` | `#141414` | Text, icons, 2px borders, grid lines | Paper or card |
| `muted` | `#5E5A54` | Secondary text, captions | Use on paper (5.8:1) or card (6.5:1) |
| `hairline` | `#D9D4CA` | Decorative dividers only | None |
| `tomato` | `#E5432B` | Primary buttons, selected tiles, FIT pill | **Ink only** (4.5:1). White fails (4.1:1). |
| `tomatoTint` | `#F9D3CB` | Selected chip background | Ink (13.3:1) |
| `cobalt` | `#2563C9` | Category tags, links | White (5.7:1). As text on paper: 4.8:1. |
| `cobaltTint` | `#D9E5F8` | Quiet info background | Ink (14.5:1) |
| `sun` | `#F3CF2E` | Stickers, "AI pick" badge, highlights | **Ink only** (12.1:1). Never use sun as text. |
| `sunTint` | `#FBEFB8` | Highlight wash behind text | Ink (15.9:1) |
| `error` | `#B42318` | Error text and icons | White (6.6:1). As text: 5.5:1 on paper. |
| `errorTint` | `#FBE4DF` | Error banner background | Ink or error (5.4:1) |
| `success` | `#1F7A3A` | Success text and icons | White (5.4:1). As text: 4.5:1 on paper. |
| `successTint` | `#E1F0E3` | Success banner background | Ink or success (4.6:1) |

### Dark tokens

| Token | Hex | Text on it |
| --- | --- | --- |
| `paper` (background) | `#161514` | Paper text `#EEEBE4` (15.3:1) |
| `card` | `#211F1D` | Paper text (13.8:1) |
| `ink` → text | `#EEEBE4` | Use for text and poster borders |
| `muted` | `#A8A39B` | 7.3:1 on background, 6.6:1 on card |
| `hairline` | `#3A3633` | Decorative dividers only |
| `tomato` | `#EF5B41` | Ink `#141414` (5.5:1) |
| `tomatoTint` | `#4A2019` | Paper text (11.7:1) |
| `cobalt` | `#6E9BF2` | Ink (6.7:1). As text: 6.6:1 on background. |
| `cobaltTint` | `#1C2D4F` | Paper text (11.5:1) |
| `sun` | `#F3CF2E` | Ink (12.1:1) |
| `sunTint` | `#463B0E` | Paper text (9.3:1) |
| `error` | `#FF8A7A` | Ink (8.0:1). As text: 8.0:1 on background. |
| `success` | `#6FCF8A` | Ink (9.6:1). As text: 9.5:1 on background. |

In dark mode, the colored fills (tomato, cobalt, sun) all take **ink** text.

### Color rules

1. **Text on tomato and sun is always ink**, in both modes. The poster does this
   too, and it's the only accessible choice.
2. **Don't use tomato for text** on paper (3.4:1). Use it for fills, icons
   24px and up, and large display type only.
3. **Errors are not tomato.** Since tomato is our action color, errors use the
   darker `error` red, and always come with an icon and a message. Color is
   never the only signal.
4. **Interactive borders use ink**, not `hairline`. Hairlines are too faint
   (1.2:1) to mark a control's edge.
5. **One loud color per element.** A tile can be tomato *or* hold a sun sticker
   on it. Don't do both plus a cobalt tag.

## Type

The target family is **Archivo** (free, SIL Open Font License). Until its font
files are bundled, the app uses the system font (Roboto on Android) with the
same weights and sizes, so the heavy Black 900 headings keep the poster look.

| Style | Weight | Size / line height | Use |
| --- | --- | --- | --- |
| Display | Black 900, uppercase | 40 / 44 | Welcome, results headline (poster screens only) |
| Headline | Black 900 | 28 / 34 | Screen titles |
| Tagline | Black 900 *italic* | 16 / 22 | Subtitle under a display title ("find today's fit") |
| Title | Semibold 600 | 20 / 26 | Card and section titles |
| Body | Regular 400 | 16 / 24 | Paragraphs, descriptions |
| Label | Medium 500 | 14 / 20 | Buttons, chips, form labels |
| Caption | Regular 400 | 12 / 16 | Metadata ("Worn 3 days ago"), muted color |

Uppercase is for display type and the logo only. Everything else is sentence
case.

## Shape and components

Corner radius stays at **18**, matching today's buttons and inputs. Pills use
a fully rounded radius.

- **Item tile.** Square, `card` fill, 2px `ink` border, radius 18 (calm
  screens) or 0 with shared grid lines (poster screens). Selected: `tomato`
  fill or a tomato pill behind the item name.
- **Primary button.** `tomato` fill, ink label in Label style but uppercase
  Black 900 on poster screens, 2px ink border, radius 18, padding 24 × 17.
  At most one per screen.
- **Secondary button.** `card` fill, 2px ink border, ink label.
- **Tag chip.** Pill. Category tags use `cobalt` with white text (dark mode:
  ink text). Weather or occasion tags use an ink outline on transparent.
  Selected filter chip uses `tomatoTint`.
- **AI pick sticker.** Yellow starburst (`sun`, 1.5px ink outline), ink text,
  rotated about −8°. At most one sticker in view.
- **Inputs.** `card` fill, radius 18, no border at rest, 2px ink border on
  focus.
- **Banners.** Tint background (`errorTint`, `successTint`, `cobaltTint`),
  matching icon, ink text.

## Logo

The logo is the **word-search grid**: a 3×3 letter grid in a heavy ink frame,
with the middle row, "FIT", found by a tomato pill. Its tile color, `#C8D1D9`,
is used only inside the logo.

| File | Use |
| --- | --- |
| [`brand/FitCheckAI.png`](brand/FitCheckAI.png) | Source artwork, 2000 × 2000 |
| `assets/brand/fitcheck_logo.png` | In-app copy, 512 × 512, transparent corners. Shown with the `AppLogo` widget. |
| `android/app/src/main/res/mipmap-*/ic_launcher.png` | Android launcher icon, 48–192px |

- **In the app:** 40px next to "FitCheck AI" in the header, and 128px on the
  welcome screen. It works on light and dark backgrounds as is.
- **Clear space:** keep at least one grid letter's width empty on every side.
- **Minimum size:** 32px. Below that the letters blur together.
- **Don't** recolor the pill or tile, change the letters, add shadows, or
  stretch it.

## Flutter mapping

How the tokens map onto Material 3 `ColorScheme` slots in `lib/app/app.dart`.
This replaces the current `plum`, `ink` and `0xFFFAF8FC` values. `success` has
no `ColorScheme` slot and needs a small `ThemeExtension`.

| `ColorScheme` slot | Light | Dark |
| --- | --- | --- |
| `primary` / `onPrimary` | `#E5432B` / `#141414` | `#EF5B41` / `#141414` |
| `primaryContainer` / `onPrimaryContainer` | `#F9D3CB` / `#141414` | `#4A2019` / `#EEEBE4` |
| `secondary` / `onSecondary` | `#2563C9` / `#FFFFFF` | `#6E9BF2` / `#141414` |
| `secondaryContainer` / `onSecondaryContainer` | `#D9E5F8` / `#141414` | `#1C2D4F` / `#EEEBE4` |
| `tertiary` / `onTertiary` | `#F3CF2E` / `#141414` | `#F3CF2E` / `#141414` |
| `tertiaryContainer` / `onTertiaryContainer` | `#FBEFB8` / `#141414` | `#463B0E` / `#EEEBE4` |
| `error` / `onError` | `#B42318` / `#FFFFFF` | `#FF8A7A` / `#141414` |
| `errorContainer` / `onErrorContainer` | `#FBE4DF` / `#141414` | `#4A2019` / `#EEEBE4` |
| `surface` (and `scaffoldBackgroundColor`) / `onSurface` | `#EEEBE4` / `#141414` | `#161514` / `#EEEBE4` |
| `surfaceContainerLowest` (cards, inputs) | `#FAF8F3` | `#211F1D` |
| `onSurfaceVariant` | `#5E5A54` | `#A8A39B` |
| `outline` / `outlineVariant` | `#141414` / `#D9D4CA` | `#EEEBE4` / `#3A3633` |

Build the scheme with the `ColorScheme(...)` constructor, not
`ColorScheme.fromSeed`. A seeded scheme would shift these exact colors.
