---
name: Swaad
colors:
  surface: '#fff9ec'
  surface-dim: '#e0dac9'
  surface-bright: '#fff9ec'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#faf3e2'
  surface-container: '#f4eddd'
  surface-container-high: '#eee8d7'
  surface-container-highest: '#e9e2d2'
  on-surface: '#1e1c12'
  on-surface-variant: '#554336'
  inverse-surface: '#333025'
  inverse-on-surface: '#f7f0df'
  outline: '#887364'
  outline-variant: '#dbc2b0'
  surface-tint: '#8f4e00'
  primary: '#8f4e00'
  on-primary: '#ffffff'
  primary-container: '#ff9933'
  on-primary-container: '#693800'
  inverse-primary: '#ffb77a'
  secondary: '#056e00'
  on-secondary: '#ffffff'
  secondary-container: '#8dfc75'
  on-secondary-container: '#067500'
  tertiary: '#3f6377'
  on-tertiary: '#ffffff'
  tertiary-container: '#93b7ce'
  on-tertiary-container: '#24485c'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#ffdcc2'
  primary-fixed-dim: '#ffb77a'
  on-primary-fixed: '#2e1500'
  on-primary-fixed-variant: '#6d3a00'
  secondary-fixed: '#8dfc75'
  secondary-fixed-dim: '#72de5c'
  on-secondary-fixed: '#012200'
  on-secondary-fixed-variant: '#035300'
  tertiary-fixed: '#c4e7ff'
  tertiary-fixed-dim: '#a7cbe3'
  on-tertiary-fixed: '#001e2c'
  on-tertiary-fixed-variant: '#264b5f'
  background: '#fff9ec'
  on-background: '#1e1c12'
  surface-variant: '#e9e2d2'
typography:
  headline-xl:
    fontFamily: Be Vietnam Pro
    fontSize: 40px
    fontWeight: '600'
    lineHeight: 48px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Be Vietnam Pro
    fontSize: 28px
    fontWeight: '600'
    lineHeight: 36px
  headline-lg-mobile:
    fontFamily: Be Vietnam Pro
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
  headline-md:
    fontFamily: Be Vietnam Pro
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
  body-lg:
    fontFamily: Open Sans
    fontSize: 18px
    fontWeight: '400'
    lineHeight: 28px
  body-md:
    fontFamily: Open Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-sm:
    fontFamily: Open Sans
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-md:
    fontFamily: Open Sans
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.05em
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
  sm: 12px
  md: 16px
  lg: 24px
  xl: 32px
  container-margin: 20px
  gutter: 16px
---

## Brand & Style
The design system for this product centers on the concept of "Digital Heritage"—merging the warmth of traditional Indian hospitality with the precision of AI-driven utility. The personality is handcrafted and culturally rich, yet feels effortless and modern. It avoids the clinical feel of typical health apps in favor of a vibrant, sensory-driven experience.

The visual style is **Modern Corporate with Tactile accents**. It utilizes a structured card-based architecture to organize complex recipe data, softened by organic motifs and a warm color palette. The inclusion of the Devanagari script "स्वाद" serves as a primary brand mark, used as a subtle watermark in headers or as a decorative element on empty states to reinforce cultural identity.

## Colors
The palette is inspired by the vibrant landscape of Indian spices and textiles. 
- **Primary Saffron Orange**: Used for primary actions, active states, and brand-heavy moments. It represents energy and the hearth.
- **Fresh Green**: Reserved for health indicators, vegetarian labels, and "success" states.
- **Trust Blue**: Used for administrative tasks, meal planning grids, and secondary text to provide a professional grounding.
- **Warm Cream**: The foundational background color. It reduces eye strain and provides a "paper-like" quality compared to stark white.
- **Deep Red & Mustard**: Used sparingly for high-attention accents like "Spicy" levels or seasonal highlights.

## Typography
The typography system balances the contemporary, geometric nature of **Be Vietnam Pro** (selected as a high-quality alternative for headlines) with the extreme readability of **Open Sans**. 

- **Headlines**: Set in SemiBold. Large displays should use tighter letter spacing to maintain a modern look.
- **Body Text**: Optimized for long-form recipe reading. Line heights are generous to ensure legibility in a kitchen environment.
- **Devanagari Integration**: When "स्वाद" is used, it should match the weight of the surrounding English headers to maintain visual equilibrium.

## Layout & Spacing
The layout uses a **12-column fluid grid** for desktop and a **4-column grid** for mobile. 

- **Margins**: Mobile views maintain a 20px side margin to give content breathing room against the warm cream background.
- **Recipe Cards**: These are the primary layout unit. On mobile, they span the full width of the content area; on tablet/desktop, they utilize a masonry-style grid to accommodate varying ingredient list lengths.
- **AI Planning View**: A specialized "Calendar" layout uses Trust Blue borders to define a strict 7-day grid, contrasting with the more fluid, organic recipe feed.

## Elevation & Depth
This design system uses **Tonal Layers** combined with **Ambient Shadows**. 

- **Surface Level 0**: Warm Cream background.
- **Surface Level 1 (Cards)**: White (#FFFFFF) with a very soft, diffused shadow (Offset: 0, 4px; Blur: 12px; Color: rgba(46, 82, 102, 0.08)).
- **Surface Level 2 (Active/Modals)**: White with a more pronounced shadow to indicate interactivity.

A subtle, low-opacity (5%) Indian "Mandala" or "Paisley" pattern is occasionally used as a background texture on Level 0 to add depth without distracting from the content.

## Shapes
The shape language is consistently rounded to reflect an approachable and friendly personality. 

- **Primary Radius**: 12px for all standard cards, input fields, and containers.
- **Buttons**: 48px height with fully rounded (pill-shaped) ends to maximize tap targets.
- **Icons**: 2px stroke weight with rounded caps and joins. Icons should feel "open" and airy, never blocky or sharp.

## Components
- **Buttons**: Primary buttons use Saffron Orange with white text. Height is fixed at 48px. Secondary buttons use a Trust Blue outline (2px) or a text-only style with a trailing icon.
- **Recipe Cards**: Must include a high-quality food image with a 12px top-radius, a "Fresh Green" badge for dietary labels, and a subtle "Trust Blue" label for cook time.
- **Bottom Navigation**: A fixed bar with a translucent Warm Cream background (backdrop-blur: 10px). Active states are indicated by Saffron Orange icons.
- **Chips**: Used for filtering cuisines (e.g., Punjabi, South Indian). These use Mustard backgrounds with dark text when active.
- **Input Fields**: 12px rounded borders with a 1px Trust Blue stroke on focus. Use Open Sans for placeholder text.
- **Motifs**: A 2px line-art "Saffron" petal used as a loading spinner or a bullet point in ingredient lists.