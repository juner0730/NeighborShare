---
name: Kinship & Commons
colors:
  surface: '#f8f9fa'
  surface-dim: '#d9dadb'
  surface-bright: '#f8f9fa'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f3f4f5'
  surface-container: '#edeeef'
  surface-container-high: '#e7e8e9'
  surface-container-highest: '#e1e3e4'
  on-surface: '#191c1d'
  on-surface-variant: '#3d4947'
  inverse-surface: '#2e3132'
  inverse-on-surface: '#f0f1f2'
  outline: '#6d7a77'
  outline-variant: '#bcc9c6'
  surface-tint: '#006a61'
  primary: '#00685f'
  on-primary: '#ffffff'
  primary-container: '#008378'
  on-primary-container: '#f4fffc'
  inverse-primary: '#6bd8cb'
  secondary: '#904d00'
  on-secondary: '#ffffff'
  secondary-container: '#fe932c'
  on-secondary-container: '#663500'
  tertiary: '#b80938'
  on-tertiary: '#ffffff'
  tertiary-container: '#db2e4e'
  on-tertiary-container: '#fffbff'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#89f5e7'
  primary-fixed-dim: '#6bd8cb'
  on-primary-fixed: '#00201d'
  on-primary-fixed-variant: '#005049'
  secondary-fixed: '#ffdcc3'
  secondary-fixed-dim: '#ffb77d'
  on-secondary-fixed: '#2f1500'
  on-secondary-fixed-variant: '#6e3900'
  tertiary-fixed: '#ffdadb'
  tertiary-fixed-dim: '#ffb2b7'
  on-tertiary-fixed: '#40000d'
  on-tertiary-fixed-variant: '#920029'
  background: '#f8f9fa'
  on-background: '#191c1d'
  surface-variant: '#e1e3e4'
typography:
  headline-xl:
    fontFamily: Inter
    fontSize: 48px
    fontWeight: '700'
    lineHeight: 56px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Inter
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
    letterSpacing: -0.02em
  headline-lg-mobile:
    fontFamily: Inter
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 36px
    letterSpacing: -0.01em
  headline-md:
    fontFamily: Inter
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
  body-lg:
    fontFamily: Inter
    fontSize: 18px
    fontWeight: '400'
    lineHeight: 28px
  body-md:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  label-md:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
    letterSpacing: 0.05em
  caption:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 16px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  base: 4px
  xs: 8px
  sm: 16px
  md: 24px
  lg: 48px
  xl: 80px
  container-max: 1280px
  gutter: 24px
---

## Brand & Style

The design system is anchored in the concept of "Community Warmth" and "Radical Trust." It targets local neighborhoods and collective interest groups where the sharing of resources—be it tools, time, or knowledge—requires a foundation of reliability and openness.

The aesthetic follows a **Warm Minimalist** approach. It avoids the coldness of traditional tech platforms by pairing high-functioning layouts with organic textures and a soft color palette. The UI should evoke an emotional response of safety and belonging. High-quality, candid photography of real people and community interactions is prioritized over abstract illustrations to reinforce authenticity.

## Colors

The color strategy uses a primary "Teal 600" to symbolize growth, sustainability, and calm authority. This is the dominant color for navigational elements and primary brand touchpoints.

- **Primary (Teal):** Used for active states, primary brand actions, and success indicators.
- **Secondary (Amber):** A warm, inviting accent used for highlight actions, community alerts, and "New" badges. It creates a sense of urgency without the hostility of pure red.
- **Neutral (Slate/Gray):** A range of soft grays is used for typography and structural borders. The background is a crisp White (#FFFFFF) with subtle off-white (#F9FAFB) sections to differentiate content blocks.
- **Semantic:** Error states utilize a muted Terracotta rather than a bright crimson to maintain the system's "warm" profile.

## Typography

This design system utilizes **Inter** exclusively for its exceptional legibility and systematic feel. The type hierarchy is designed to be "invisible"—supporting the content without distracting from it.

Headlines use a bold weight with slightly tighter letter spacing to create a sense of modern authority. Body text is set with generous line-height to ensure accessibility and a relaxed reading pace. Labels and metadata use a medium weight to provide clear distinction from body prose.

## Layout & Spacing

The layout is built on a **12-column fluid grid** for desktop and a **4-column grid** for mobile. Spacing follows an 8pt linear scale to ensure mathematical harmony across all components.

- **Desktop:** 24px gutters with 48px page margins.
- **Mobile:** 16px gutters with 16px page margins.
- **Whitespace:** Use "LG" (48px) and "XL" (80px) spacing to separate major content sections, reinforcing the minimalist and uncluttered brand promise.

The system prioritizes a **Card-Based Architecture**, where related information is grouped into contained modules with consistent padding (24px) to make the interface digestible and organized.

## Elevation & Depth

To maintain a "trustworthy" and "tactile" feel, this design system uses **Ambient Shadows** and **Tonal Layering**. 

- **Level 0 (Flat):** Used for the main background.
- **Level 1 (Low):** A very soft, diffused shadow (0px 2px 8px rgba(0,0,0,0.05)) used for secondary cards and input fields.
- **Level 2 (Active/Floating):** A more pronounced shadow (0px 10px 20px rgba(0,0,0,0.08)) used for primary content cards, hover states, and navigation bars.
- **Surface Tinting:** Use subtle variations of the neutral color (e.g., a slightly cooler gray background behind a white card) to create depth without relying solely on shadows. This reinforces the "clean and professional" look.

## Shapes

The shape language is defined by significant **Roundedness** to appear friendly and safe. 

- **Standard Components:** Buttons, inputs, and small widgets use a **0.5rem (8px)** radius.
- **Primary Containers:** Content cards, modals, and image containers use a **1rem (16px)** radius to create a soft, approachable frame for the community content.
- **Full Rounding:** Interaction elements like "Trust Badges" or profile avatars should use 100% rounding (circles) to emphasize the human element of the app.

## Components

### Buttons
- **Primary:** Solid Teal background with White text. 16px vertical padding, 24px horizontal. Bold weight.
- **Secondary:** Transparent background with Teal border and text. Used for less critical actions.
- **Action (Amber):** Solid Amber background for high-energy community actions (e.g., "Post Request", "Lend Item").

### Cards
Cards are the primary vehicle for trust. Every card must include:
- A 16px corner radius.
- Level 2 ambient shadow.
- A "Trust Label" area: A dedicated slot for verified badges or community ratings, using a soft teal background and white text.

### Inputs
Input fields use a Level 1 low-contrast outline (Gray 200) that shifts to a Primary Teal border on focus. Labels sit clearly above the field in the `label-md` style.

### Lists & Navigation
Lists should have generous vertical padding (16px) between items with a light divider line (1px, Gray 100). The navigation bar is white with a Level 2 shadow to stay fixed at the top or bottom of the viewport, serving as a persistent "anchor" for the user.

### Trust Indicators
A specific component set for "Verified Member" badges and "Community Score" chips. These use subtle green tints and iconography (Checkmarks, Hearts) to visually validate users to one another.