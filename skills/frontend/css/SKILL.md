# SKILL: CSS Architecture & Scalable Styling
**Maintainer:** finggu · **Version:** 1.0.0 · **Category:** Frontend

---

## Overview

Write CSS that scales. Every project needs a consistent architecture — custom properties, responsive design, dark mode, and component-scoped styles that don't conflict.

---

## PATTERNS

### Design Token System — always define these first
```css
/* tokens/finggu-tokens.css — import in every project */
:root {
  /* Color Palette */
  --finggu-color-primary-50:  #eff6ff;
  --finggu-color-primary-500: #3b82f6;
  --finggu-color-primary-600: #2563eb;
  --finggu-color-primary-900: #1e3a8a;

  --finggu-color-neutral-0:   #ffffff;
  --finggu-color-neutral-50:  #f9fafb;
  --finggu-color-neutral-100: #f3f4f6;
  --finggu-color-neutral-500: #6b7280;
  --finggu-color-neutral-800: #1f2937;
  --finggu-color-neutral-900: #111827;

  --finggu-color-success: #10b981;
  --finggu-color-warning: #f59e0b;
  --finggu-color-danger:  #ef4444;
  --finggu-color-info:    #06b6d4;

  /* Semantic tokens (reference primitives — never hardcode hex in components) */
  --finggu-bg-base:        var(--finggu-color-neutral-0);
  --finggu-bg-surface:     var(--finggu-color-neutral-50);
  --finggu-bg-elevated:    var(--finggu-color-neutral-100);
  --finggu-text-primary:   var(--finggu-color-neutral-900);
  --finggu-text-secondary: var(--finggu-color-neutral-500);
  --finggu-border-base:    var(--finggu-color-neutral-100);
  --finggu-accent:         var(--finggu-color-primary-500);
  --finggu-accent-hover:   var(--finggu-color-primary-600);

  /* Typography */
  --finggu-font-sans:  'Inter Variable', 'Inter', system-ui, sans-serif;
  --finggu-font-mono:  'JetBrains Mono', 'Fira Code', monospace;
  --finggu-font-display: 'Cal Sans', 'Plus Jakarta Sans', sans-serif;

  --finggu-text-xs:   0.75rem;    /* 12px */
  --finggu-text-sm:   0.875rem;   /* 14px */
  --finggu-text-base: 1rem;       /* 16px */
  --finggu-text-lg:   1.125rem;   /* 18px */
  --finggu-text-xl:   1.25rem;    /* 20px */
  --finggu-text-2xl:  1.5rem;     /* 24px */
  --finggu-text-3xl:  1.875rem;   /* 30px */
  --finggu-text-4xl:  2.25rem;    /* 36px */

  /* Spacing (4px base) */
  --finggu-space-1: 0.25rem;  /* 4px */
  --finggu-space-2: 0.5rem;   /* 8px */
  --finggu-space-3: 0.75rem;  /* 12px */
  --finggu-space-4: 1rem;     /* 16px */
  --finggu-space-6: 1.5rem;   /* 24px */
  --finggu-space-8: 2rem;     /* 32px */
  --finggu-space-12: 3rem;    /* 48px */
  --finggu-space-16: 4rem;    /* 64px */

  /* Border Radius */
  --finggu-radius-sm:   0.25rem;
  --finggu-radius-md:   0.5rem;
  --finggu-radius-lg:   0.75rem;
  --finggu-radius-xl:   1rem;
  --finggu-radius-full: 9999px;

  /* Shadows */
  --finggu-shadow-sm: 0 1px 2px 0 rgb(0 0 0 / 0.05);
  --finggu-shadow-md: 0 4px 6px -1px rgb(0 0 0 / 0.1), 0 2px 4px -2px rgb(0 0 0 / 0.1);
  --finggu-shadow-lg: 0 10px 15px -3px rgb(0 0 0 / 0.1), 0 4px 6px -4px rgb(0 0 0 / 0.1);

  /* Transitions */
  --finggu-transition-fast:   150ms ease;
  --finggu-transition-base:   200ms ease;
  --finggu-transition-slow:   300ms ease;

  /* Z-index scale */
  --finggu-z-base:    0;
  --finggu-z-raised:  10;
  --finggu-z-overlay: 100;
  --finggu-z-modal:   200;
  --finggu-z-toast:   300;
  --finggu-z-tooltip: 400;
}

/* Dark Mode — always support it */
[data-theme="dark"], .finggu-dark {
  --finggu-bg-base:        #0f1117;
  --finggu-bg-surface:     #1a1d27;
  --finggu-bg-elevated:    #252836;
  --finggu-text-primary:   #f1f5f9;
  --finggu-text-secondary: #94a3b8;
  --finggu-border-base:    #2d3148;
}

@media (prefers-color-scheme: dark) {
  :root:not([data-theme="light"]) {
    --finggu-bg-base:        #0f1117;
    --finggu-bg-surface:     #1a1d27;
    --finggu-text-primary:   #f1f5f9;
    --finggu-text-secondary: #94a3b8;
    --finggu-border-base:    #2d3148;
  }
}
```

### Component CSS Pattern — BEM with finggu prefix
```css
/* components/finggu-button.css */
.finggu-btn {
  display: inline-flex;
  align-items: center;
  gap: var(--finggu-space-2);
  padding: var(--finggu-space-2) var(--finggu-space-4);
  border: 1px solid transparent;
  border-radius: var(--finggu-radius-md);
  font-size: var(--finggu-text-sm);
  font-weight: 500;
  line-height: 1.5;
  cursor: pointer;
  transition: all var(--finggu-transition-fast);
  user-select: none;
  white-space: nowrap;
}

.finggu-btn:focus-visible {
  outline: 2px solid var(--finggu-accent);
  outline-offset: 2px;
}

.finggu-btn:disabled,
.finggu-btn[aria-busy="true"] {
  opacity: 0.5;
  cursor: not-allowed;
  pointer-events: none;
}

/* Variants */
.finggu-btn--primary {
  background: var(--finggu-accent);
  color: white;
  border-color: var(--finggu-accent);
}
.finggu-btn--primary:hover:not(:disabled) {
  background: var(--finggu-accent-hover);
  border-color: var(--finggu-accent-hover);
}

.finggu-btn--ghost {
  background: transparent;
  color: var(--finggu-text-primary);
  border-color: var(--finggu-border-base);
}
.finggu-btn--ghost:hover:not(:disabled) {
  background: var(--finggu-bg-surface);
}

/* Sizes */
.finggu-btn--sm  { padding: var(--finggu-space-1) var(--finggu-space-3); font-size: var(--finggu-text-xs); }
.finggu-btn--lg  { padding: var(--finggu-space-3) var(--finggu-space-6); font-size: var(--finggu-text-base); }
```

### Responsive Breakpoints — mobile-first always
```css
/* breakpoints/finggu-breakpoints.css */
/* Mobile first — min-width queries */
/* xs:  0px    (default — no query needed) */
/* sm:  640px  */
/* md:  768px  */
/* lg:  1024px */
/* xl:  1280px */
/* 2xl: 1536px */

.finggu-container {
  width: 100%;
  margin: 0 auto;
  padding: 0 var(--finggu-space-4);
}
@media (min-width: 640px)  { .finggu-container { max-width: 640px; } }
@media (min-width: 768px)  { .finggu-container { max-width: 768px; padding: 0 var(--finggu-space-6); } }
@media (min-width: 1024px) { .finggu-container { max-width: 1024px; } }
@media (min-width: 1280px) { .finggu-container { max-width: 1280px; padding: 0 var(--finggu-space-8); } }
```

### Typography Scale
```css
/* base/finggu-typography.css */
body {
  font-family: var(--finggu-font-sans);
  font-size: var(--finggu-text-base);
  line-height: 1.6;
  color: var(--finggu-text-primary);
  background: var(--finggu-bg-base);
  -webkit-font-smoothing: antialiased;
}

.finggu-h1 { font-family: var(--finggu-font-display); font-size: clamp(2rem, 5vw, var(--finggu-text-4xl)); font-weight: 700; line-height: 1.1; }
.finggu-h2 { font-family: var(--finggu-font-display); font-size: clamp(1.5rem, 3vw, var(--finggu-text-3xl)); font-weight: 600; line-height: 1.2; }
.finggu-h3 { font-size: var(--finggu-text-xl); font-weight: 600; line-height: 1.3; }

.finggu-text-muted    { color: var(--finggu-text-secondary); }
.finggu-text-sm       { font-size: var(--finggu-text-sm); }
.finggu-text-mono     { font-family: var(--finggu-font-mono); }
```

### CSS Reset — always include
```css
/* base/finggu-reset.css */
*, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
html { scroll-behavior: smooth; -webkit-text-size-adjust: 100%; }
img, video, svg { display: block; max-width: 100%; }
button, input, textarea, select { font: inherit; }
p, h1, h2, h3, h4, h5, h6 { overflow-wrap: break-word; }
```

---

## ANTI-PATTERNS

- ❌ Hardcoded hex colors in components — use tokens
- ❌ `!important` — fix specificity properly
- ❌ Deep nesting (more than 3 levels in SCSS)
- ❌ Pixel values for font sizes — use `rem`
- ❌ Fixed `height` on text containers — use `min-height`
- ❌ `margin: auto` hacks when flexbox/grid solves it properly
- ❌ Missing `:focus-visible` styles — keyboard users matter
- ❌ No dark mode support — always handle it
- ❌ Non-prefixed class names that will collide in large projects

---

## CONVENTIONS

- All class names: `finggu-` prefix
- CSS variables: `--finggu-` prefix
- File structure: `tokens/` → `base/` → `components/` → `utilities/`
- Always use semantic tokens in components (never raw `--finggu-color-primary-500`)
- Mobile-first media queries everywhere
- `clamp()` for fluid typography
