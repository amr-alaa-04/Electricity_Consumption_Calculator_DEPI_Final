---
name: Electricity Consumption Calculator (حاسبة استهلاك الكهرباء)
colors:
  surface: '#e7fff3'
  surface-dim: '#c8dfd4'
  surface-bright: '#e7fff3'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#e1f9ee'
  surface-container: '#dcf3e8'
  surface-container-high: '#d6eee2'
  surface-container-highest: '#d0e8dd'
  on-surface: '#0b1f19'
  on-surface-variant: '#404944'
  inverse-surface: '#20342d'
  inverse-on-surface: '#dff6eb'
  outline: '#707974'
  outline-variant: '#bfc9c3'
  surface-tint: '#276954'
  primary: '#004131'
  on-primary: '#ffffff'
  primary-container: '#145a46'
  on-primary-container: '#8ecfb6'
  inverse-primary: '#92d4ba'
  secondary: '#006c53'
  on-secondary: '#ffffff'
  secondary-container: '#9af4d4'
  on-secondary-container: '#027259'
  tertiary: '#2a3d36'
  on-tertiary: '#ffffff'
  tertiary-container: '#40544d'
  on-tertiary-container: '#b2c7be'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#aef0d6'
  primary-fixed-dim: '#92d4ba'
  on-primary-fixed: '#002117'
  on-primary-fixed-variant: '#04513d'
  secondary-fixed: '#9af4d4'
  secondary-fixed-dim: '#7ed7b8'
  on-secondary-fixed: '#002117'
  on-secondary-fixed-variant: '#00513e'
  tertiary-fixed: '#d2e7de'
  tertiary-fixed-dim: '#b6cbc2'
  on-tertiary-fixed: '#0c1f19'
  on-tertiary-fixed-variant: '#384b44'
  background: '#e7fff3'
  on-background: '#0b1f19'
  surface-variant: '#d0e8dd'
typography:
  headline-xl:
    fontFamily: IBM Plex Sans
    fontSize: 36px
    fontWeight: '700'
    lineHeight: 48px
    letterSpacing: -0.02em
  headline-xl-mobile:
    fontFamily: IBM Plex Sans
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 36px
    letterSpacing: -0.01em
  headline-lg:
    fontFamily: IBM Plex Sans
    fontSize: 28px
    fontWeight: '600'
    lineHeight: 38px
    letterSpacing: -0.01em
  headline-lg-mobile:
    fontFamily: IBM Plex Sans
    fontSize: 22px
    fontWeight: '600'
    lineHeight: 30px
    letterSpacing: 0em
  headline-md:
    fontFamily: IBM Plex Sans
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
  title-sm:
    fontFamily: IBM Plex Sans
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 24px
  body-lg:
    fontFamily: IBM Plex Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 26px
  body-md:
    fontFamily: IBM Plex Sans
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 22px
  body-sm:
    fontFamily: IBM Plex Sans
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 18px
  label-md:
    fontFamily: IBM Plex Sans
    fontSize: 13px
    fontWeight: '500'
    lineHeight: 18px
  label-sm:
    fontFamily: IBM Plex Sans
    fontSize: 11px
    fontWeight: '500'
    lineHeight: 14px
    letterSpacing: 0.02em
  numeric-metric:
    fontFamily: IBM Plex Sans
    fontSize: 44px
    fontWeight: '700'
    lineHeight: 52px
    letterSpacing: -0.03em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1rem
  gutter-md: 1.5rem
  gutter-lg: 2rem
  margin: 1rem
  margin-md: 2rem
  margin-lg: 3rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
---

## Brand & Style
This design system provides a clear, utilitarian, and focused environment for tracking personal home energy metrics and wattage computations. The product serves homeowners, tenants, and facilities monitors seeking unencumbered visibility into consumption patterns. The visual tone is disciplined, trustworthy, and modern—dispensing with superfluous gamification, decorative gradients, or artificial scoring.

The design movement is **Clean Modernism** augmented with soft tactile card surfaces. Key principles include:
- **Bi-directional Parity:** Seamless native rendering across Right-to-Left (Arabic) and Left-to-Right (English) orientations without visual distortion or misaligned hierarchies.
- **Utilitarian Transparency:** Metrics, kilowatt-hour tallies, and configurable tier bands are delivered with precise mathematical clarity.
- **Responsible Restraint:** Color is deployed functionally to signify electrical thresholds, capacity limits, and system warnings rather than ornament.

## Colors
The palette derives from botanical mineral tones, balanced by calm technical neutrals to support data density without visual exhaustion.

### Palette Architecture
- **Primary (`#145A46` - Deep Forest Green):** Anchors core actions, primary active toggles, calculated summaries, and brand presence.
- **Secondary (`#2E8B70` - Soft Emerald):** Designates secondary interactives, verified sub-states, and chart progress segments.
- **Accent / Container (`#DDF3E9` - Light Mint):** Provides low-contrast fills for active selections, highlighted metrics, and badge containers.
- **Neutral Surface / Canvas:** Background is locked to `#F7F9F7`, with card surfaces resting on pure `#FFFFFF`.
- **Text Tiers:** Primary body and headings utilize deep carbon `#172B24`, while metadata, peripheral formulas, and inactive labels use muted sage `#718078`.

### Threshold Semantics
- **Warning Amber (`#F59E0B`):** Strictly triggers when cumulative usage reaches 80% to 99% of user-defined thresholds or quota limits.
- **Exceeded Alert (`#D9534F`):** Triggers at 100% capacity and beyond, signaling consumption overages.

### Dark Mode Semantic Mapping
When rendering in dark mode:
- Primary canvas switches to `#0E1714`.
- Card surfaces shift to `#14221D` with a subtle 1px border of `#1E352D`.
- Primary Green shifts to `#38A385` for accessible contrast against dark surfaces.
- Text shifts to `#EBF2EE` (primary) and `#97A8A0` (secondary).
- Accent tint becomes `rgba(46, 139, 112, 0.2)`.

## Typography
The system enforces unified typography across Latin and Arabic scripts using **IBM Plex Sans** paired seamlessly with **IBM Plex Sans Arabic**. 

### Bi-directional Considerations
- Line heights in Arabic typography require proportional breathing room (minimum 1.5x to 1.6x) to accommodate contextual ascenders, descenders, and diacritics without clipping.
- Numerical units (kWh, W, currency codes) use tabular figures to maintain vertical decimal alignment across dynamic calculation grids.
- Font weight distributions are mirrored: 700 for key computed totals, 600 for category headings, 400 for structural explanations, and 500 for field indicators.

## Layout & Spacing
A fluid 12-column responsive layout anchors all consumption dashboards, transitioning to 8 columns on tablet viewports and 4 columns on mobile handsets.

### Spatial Rhythm
- **Rhythm Base:** A 4px/8px modular base scale governs structural margins, inner padding, and inter-card stacking.
- **Touch Ergonomics:** All actionable elements—such as incrementers, tariff category switchers, and appliance toggles—meet a strict minimum interactive footprint of 48px × 48px on mobile devices.
- **RTL/LTR Grid Behavior:** Structural margins and gutter alignments automatically mirror when flipping layout directions (`dir="rtl"`). Data entry units (e.g., standard symbols like `ك.و.س` or `kWh`) sit logically adjacent to input boxes without displacing alignment baselines.

## Elevation & Depth
Depth is built primarily through tonal contrast and soft, diffused surfaces to maintain crisp legibility in technical reading contexts.

- **Level 0 (Base Canvas):** Flat tint (`#F7F9F7` in light mode, `#0E1714` in dark mode).
- **Level 1 (Cards & Data Sections):** High-surface white (`#FFFFFF`) with a micro-border of `rgba(23, 43, 36, 0.06)` and an ambient shadow: `0px 2px 8px -2px rgba(20, 90, 70, 0.05), 0px 4px 16px -4px rgba(20, 90, 70, 0.04)`.
- **Level 2 (Popovers, Threshold Modals, Active Dropdowns):** Elevated card surface with `0px 8px 24px -4px rgba(20, 90, 70, 0.08), 0px 4px 12px -2px rgba(23, 43, 36, 0.04)`.
- **Threshold Highlights:** Cards hitting the 80% amber threshold or 100% alert threshold switch their ambient border to an inner stroke of 1.5px using `#F59E0B` and `#D9534F` respectively, dispensing with loud decorative glowing.

## Shapes
The design adopts balanced geometry with explicit `rounded-xl` envelopes for primary metric cards and calculation panels.

- **Appliance & Result Cards:** Built with `rounded-xl` (1.5rem / 24px) to present soft, accessible edges.
- **Standard Controls & Input Elements:** Utilize `rounded` (0.5rem / 8px) for crisp field definitions and firm clickable affordance.
- **Badges, Numeric Chips, and Pill Selectors:** Sized as full stadium/pill shapes (9999px) for ergonomic distinction from rectangular form controls.

## Components

### 1. Calculation & Metric Cards
- **Structure:** Encased in `rounded-xl` panels with Level 1 elevation and 1.5rem internal padding.
- **Display:** Big numerical tallies (`numeric-metric`) with contextual metadata (`label-md`) situated directly below or aligned to the inline end.
- **Alert States:** Integrated top-edge progress track showing tier utilization (Green `<80%`, Amber `80%-99%`, Red `>=100%`).

### 2. Buttons
- **Primary Button:** Filled Deep Forest Green (`#145A46`) with white text, minimum height 48px, `rounded-md` (8px), font weight 600. Active state dims to `#0D3C2E`.
- **Secondary Button:** Outlined with 1.5px border of `#2E8B70`, transparent background, text color `#145A46`. Hover reveals 8% tint of `#DDF3E9`.
- **Danger / Reset Button:** Transparent base with `#D9534F` text; filled `#D9534F` only for destructive confirmations.

### 3. Input Fields & Steppers
- **Text & Number Inputs:** 48px height, 1px border using `rgba(113, 128, 120, 0.3)`, background `#FFFFFF`, text `#172B24`. Focus triggers a 2px `#145A46` ring with zero shadow bleeding.
- **Inline Steppers (+ / -):** Symmetrical 44px buttons hugging number inputs for rapid wattage and run-time hour updates without requiring a virtual keyboard.

### 4. Chips & Selectors
- **Device Filter & Quota Chips:** 36px height, rounded-full pill styling. Inactive state: `#F7F9F7` background with `#718078` text. Selected state: `#DDF3E9` background with `#145A46` bold text and subtle border.

### 5. Checkboxes & Radio Controls
- **Geometry:** 20px boxes (checkbox) and 20px circles (radio), using a 1.5px border of `#718078`.
- **Selected State:** Solid `#145A46` fill with crisp white check/dot markers.
- **Touch Target:** Padded out to a 48px hit area transparent envelope for universal accessibility.

### 6. Appliance Consumption List Item
- **Layout:** Row-based list item containing appliance icon, title, customized wattage rating, estimated daily runtime, and calculated monthly sum.
- **RTL Compatibility:** Icon and title anchor inline-start; delete/edit actions and resulting metrics align inline-end without manual margin overrides.