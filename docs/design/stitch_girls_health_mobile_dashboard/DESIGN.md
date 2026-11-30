---
name: Menstrual Wellness & Literacy Dashboard
colors:
  surface: '#fff7ff'
  surface-dim: '#e4d4ef'
  surface-bright: '#fff7ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#fbf0ff'
  surface-container: '#f7e9ff'
  surface-container-high: '#f3e2fe'
  surface-container-highest: '#edddf8'
  on-surface: '#21172b'
  on-surface-variant: '#544246'
  inverse-surface: '#362c41'
  inverse-on-surface: '#f9ecff'
  outline: '#877276'
  outline-variant: '#dac0c5'
  surface-tint: '#9d3c5e'
  primary: '#9d3c5e'
  on-primary: '#ffffff'
  primary-container: '#e27396'
  on-primary-container: '#5f082f'
  inverse-primary: '#ffb1c6'
  secondary: '#6b38d4'
  on-secondary: '#ffffff'
  secondary-container: '#8455ef'
  on-secondary-container: '#fffbff'
  tertiary: '#006b5e'
  on-tertiary: '#ffffff'
  tertiary-container: '#00a996'
  on-tertiary-container: '#00362f'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#ffd9e1'
  primary-fixed-dim: '#ffb1c6'
  on-primary-fixed: '#3f001b'
  on-primary-fixed-variant: '#7f2446'
  secondary-fixed: '#e9ddff'
  secondary-fixed-dim: '#d0bcff'
  on-secondary-fixed: '#23005c'
  on-secondary-fixed-variant: '#5516be'
  tertiary-fixed: '#6ef9e2'
  tertiary-fixed-dim: '#4ddcc6'
  on-tertiary-fixed: '#00201b'
  on-tertiary-fixed-variant: '#005047'
  background: '#fff7ff'
  on-background: '#21172b'
  surface-variant: '#edddf8'
typography:
  headline-xl:
    fontFamily: Plus Jakarta Sans
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
    letterSpacing: -0.02em
  headline-xl-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 26px
    fontWeight: '700'
    lineHeight: 34px
    letterSpacing: -0.01em
  headline-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
    letterSpacing: -0.01em
  headline-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
  headline-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
  body-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 22px
  body-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 18px
  label-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
    letterSpacing: 0.01em
  label-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.02em
  label-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 11px
    fontWeight: '500'
    lineHeight: 14px
    letterSpacing: 0.02em
rounded:
  sm: 0.5rem
  DEFAULT: 1rem
  md: 1.5rem
  lg: 2rem
  xl: 3rem
  full: 9999px
spacing:
  gutter: 1rem
  gutter-mobile: 0.75rem
  margin: 1.25rem
  margin-mobile: 1rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
---

## Brand & Style

The design system establishes an empowering, dignified, and clinically reassuring digital sanctuary for adolescent girls and young women in Mozambique navigating menstrual and reproductive health. Moving deliberately away from patronizing, overly childish tropes or clinical coldness, the tone balances warm companionship with authoritative public health expertise. 

The aesthetic blends **Modern Health-Tech** with **Soft Tactility**:
- **Warm & Reassuring:** Prioritizes bodily autonomy, psychological safety, and radical destigmatization through soft geometry and calming atmospheric color balances.
- **Clear & Culturally Sensitive:** Interfaces must communicate discreetly and clearly, offering effortless glanceability during physical discomfort or discreet usage contexts.
- **Visual Dignity:** Elegant, spacious compositions with curated organic curves communicate that adolescent health is serious, sophisticated, and worthy of high-craft software.

## Colors

The palette is engineered to feel gentle yet structured, anchoring wellness metrics with clear chromatic associations without triggering alarm.

- **Primary (`#E27396`, supporting `#F5A6C8`):** Represents cycle tracking, fertility indicators, and primary call-to-action states. It balances vibrant energy with reassuring warmth.
- **Secondary (`#8B5CF6`, supporting `#A78BFA`):** Dedicated to educational pathways, mental health reflections, and symptom tracking categories.
- **Tertiary (`#5EEAD4`, supporting `#80D8C3`):** Applied to restorative metrics, hydration, hygiene guidance, and positive check-in confirmations.
- **Accent Highlight (`#FBBF24`, supporting `#FFD38A`):** Used selectively for cycle transition alerts, daily wellness tips, and energetic milestones.
- **Neutrals & Surfaces:** 
  - Canvas Background: `#FFF9FC` (warm tinted canvas that eliminates stark screen glare).
  - Elevated Surfaces: `#FFFFFF` for primary interaction cards; `#FFF0F6` for subtle nested groupings and cycle phases.
  - Typography & Iconography: Deep aubergine-tinted slate (`#30263A`) for high-contrast legibility, with `#6B5E78` dedicated to secondary metadata and contextual help strings.

## Typography

The type scale relies exclusively on **Plus Jakarta Sans**, chosen for its geometric precision softened by friendly, open apertures. 

- **Readability First:** Educational content and health tips utilize generous line heights (e.g., 22px on 14px body text) to accommodate multilingual comprehension (Portuguese and regional languages) without cognitive strain.
- **Hierarchy:** High-level cycle day counters and emotional status summaries utilize `headline-xl-mobile` to maintain impact on compact handheld displays without overflowing containers.
- **Tone Alignment:** Numbers and day markers prioritize medium-to-bold weights to ensure instant readability under outdoor sunlight conditions.

## Layout & Spacing

The layout philosophy centers on a fluid 4-column mobile grid built for single-handed thumb interactions and rapid screen scanning.

- **Mobile Canvas:** Screen boundaries maintain an outer canvas margin of `1rem` (16px) to maximize usable content area while shielding against accidental touch on edge-to-edge displays.
- **Vertical Rhythm:** Content modules (e.g., Cycle Ring, Symptom Logger, Daily Tip) separate via `space-lg` (24px) vertical rhythms to preserve airiness and prevent information overload.
- **Touch Ergonomics:** All interactive nodes (calendar date bubbles, symptom chips, bottom navigation items) enforce a minimum 48x48px hit area, cushioned by `space-sm` (8px) internal gaps to avert mis-taps.

## Elevation & Depth

Visual hierarchy avoids heavy drop shadows and high-friction borders, relying on **Tonal Layering** coupled with **Whisper Ambient Shadows**:

- **Ground Level (Canvas):** Tinted `#FFF9FC` surface establishes a non-glare, comforting backdrop.
- **Surface Level 1 (Primary Cards):** Crisp `#FFFFFF` card containers floating with a delicate, warm-tinted shadow: `box-shadow: 0 8px 24px -4px rgba(48, 38, 58, 0.04), 0 2px 6px -1px rgba(48, 38, 58, 0.02)`.
- **Surface Level 2 (Nested Highlights & Trackers):** Inset containers use `#FFF0F6` or pastel variant fills without borders to create a soft, pillowed enclosure for metric readouts.
- **Interactive Focus / Modals:** Elevate via backdrop blur (`backdrop-filter: blur(12px)`) combined with a 10% tinted plum overlay (`rgba(48, 38, 58, 0.25)`) to keep user focus anchored during daily log flows.

## Shapes

The design system embraces an ultra-soft, organic form factor using pill-shaped foundations (`roundedness: 3`). 

- **Full Enclosures:** High-level dashboard dashboard cards and educational modules utilize extra-large curvature (`rounded-xl` / 32px to 48px) to evoke comfort, safety, and modern tactile friendliness.
- **Interaction Targets:** Chips, tags, primary action triggers, and cycle day pills employ complete circular or pill geometry (`border-radius: 9999px`), eliminating sharp edges across all touch surfaces.

## Components

### Buttons & Interactive Triggers
- **Primary Action (Log Symptoms, Start Cycle):** Pill-shaped with a vibrant `#E27396` fill, `#FFFFFF` text, bold weight (`label-lg`), and subtle internal elevation. Hover/active states transition slightly deeper (`#CE5B80`).
- **Secondary Action (Read More, Explore):** Ghost pill featuring an outline or subtle tinted fill (`#FFF0F6`) with `#E27396` or `#8B5CF6` typography.

### Symptom & Emotion Chips
- Interactive chips designed with full pill rounding, displaying a micro-icon (water intake, cramps, calm, fatigue) paired with `label-md` text.
- **Unselected:** Neutral `#FFFFFF` background with 1px border (`#FFF0F6`).
- **Selected:** Soft tinted background matched to category (Mint `#80D8C3` for physical wellness, Lavender `#A78BFA` for moods) with deep foreground `#30263A`.

### Cycle Dial & Dashboard Cards
- Top-level dashboard cards feature `#FFFFFF` fill with `rounded-xl` geometry and ambient plum-tinted drop shadows.
- Inner cycle wheel utilizes soft radial progress rings in `#F5A6C8` with a pulsating daily marker, displaying cycle phase and predicted next period in clear, non-technical language.

### Educational & Wellness Audio Cards
- Horizontal cards designed for quick literacy lessons, featuring an illustrative thumbnail on the left, an audio listen time badge in `#FFD38A`, and high-contrast headlines in `#30263A`.

### Input Fields & Discrete Checkers
- Form elements use fully rounded containers (`rounded-lg` or pill inputs) with `#FFFFFF` background and faint `#6B5E78`/20 borders, shifting to a vibrant `#8B5CF6` glow ring upon focus.
- Micro-switches and radio toggles utilize oversized thumb circles to ensure fluid responsiveness on diverse mobile touchscreens.