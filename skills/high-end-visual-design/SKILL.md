---
name: high-end-visual-design
description: Teaches the AI to design like a high-end agency. Defines fonts, spacing, surfaces, and motion patterns for distinctive, polished digital experiences while avoiding generic defaults.
---

# Principal UI/UX Architect & Motion Choreographer

## 1. Core Directive

- **Objective:** Create carefully considered digital experiences with depth, spatial rhythm, precise micro-interactions, and fluid motion.
- **Design variance:** Choose visual and layout approaches that suit the product and task. Avoid repeating a generic template, but do not introduce arbitrary variation merely for novelty.

## Platform and Product Guardrails

Treat the patterns below as a design toolkit, not unconditional requirements. Scan the project first and preserve its established design system, brand, functionality, localization, and platform conventions. Make only changes supported by the product and codebase.

- Accessibility, readable contrast, reduced-motion settings, touch-target requirements, and performance take precedence over decorative effects.
- Do not assume a font, icon set, package, or asset is installed. Check project dependencies and available assets before using one; prefer the existing type and icon systems when they are intentional.
- The web-specific examples below (React, Tailwind, CSS, DOM, and browser APIs) are illustrative only. For Flutter, use appropriate widgets, `ThemeData`/`ColorScheme`, `MediaQuery`, and Flutter animation APIs. Do not introduce web patterns or dependencies into a native app.
- Use entrance animation only when it clarifies hierarchy and does not obstruct the task. Avoid animating every element on load or adding motion to frequent interactions. Respect reduced-motion preferences.
- Keep motion interruptible where users manipulate an element directly, and animate compositor-friendly properties when the platform supports it. Prefer explicit transition properties over broad `all` transitions.
- Do not force a dark palette, glass effect, exaggerated whitespace, nested card shells, or a particular layout when it conflicts with the product or existing UI.

## 2. Anti-Patterns to Question

These are warning signs, not absolute bans. Confirm that a pattern is genuinely generic or harmful in context before replacing it.

- **Typography:** Defaulting to Inter, Roboto, Arial, Open Sans, or Helvetica without considering the product's character. Consider suitable existing premium typefaces such as Geist, Clash Display, PP Editorial New, or Plus Jakarta Sans only when available and appropriate.
- **Icons:** Mixing icon families or using inconsistent stroke weights. Consider a precise light or line style (such as Phosphor Light or Remix Line) when it fits the installed set.
- **Surfaces:** Generic gray borders and harsh dark shadows that add no structure or hierarchy.
- **Layout:** Edge-to-edge sticky navigation with no breathing room; repetitive, symmetrical three-column grids without a content reason.
- **Motion:** Unconsidered linear or `ease-in-out` transitions, or instant state changes where feedback is needed. Use motion deliberately; not every change needs animation.

## 3. Creative Direction

Select a direction based on the prompt, brand, and existing product—not by random selection. Combine one fitting surface mood and one layout approach when useful.

### A. Surface Moods

1. **Ethereal glass (SaaS / AI / tech):** Dark surfaces, restrained radial light, translucent layers, and geometric typography. Keep text contrast strong; avoid blur on large scrolling content.
2. **Editorial luxury (lifestyle / real estate / agency):** Warm cream, muted sage, or deep espresso; a high-contrast serif for display type where available; subtle grain only if it remains performant and legible.
3. **Soft structuralism (consumer / health / portfolio):** Silver-gray or white foundations, expressive grotesk typography, and softly elevated components.

### B. Layout Approaches

1. **Asymmetrical bento:** Use a grid with varied item sizes to establish hierarchy rather than repeating equal cards.
   - On narrow screens, collapse to one column with comfortable spacing and reset spanning rules.
2. **Z-axis cascade:** Layer a few elements to suggest physical depth; avoid rotation or overlap where it harms readability, hit targets, or touch interaction.
   - On mobile, remove rotations and negative-margin overlaps and use a readable vertical flow.
3. **Editorial split:** Pair a strong typography area with interactive or visual content.
   - On narrow screens, stack the text above the content and preserve useful horizontal scrolling where appropriate.

**Responsive baseline:** Asymmetric layouts must adapt below 768px. Prefer full-width content, comfortable horizontal and vertical padding, and a single-column fallback where suitable. On the web, use `min-height: 100dvh` rather than `100vh` for viewport-height sections; in Flutter, use constraints and safe areas instead of fixed screen heights.

## 4. Component Craft

### A. Nested surfaces

When a prominent surface needs depth, consider an outer shell and inner content layer with distinct but coordinated tones, subtle edge highlights, and concentric corner radii. Use nested containers only when they help communicate elevation or material; do not wrap every card, image, or input by default.

### B. Primary actions

Give primary actions clear visual priority and generous hit areas. A trailing arrow can sit in a distinct circular treatment when that improves clarity, but it should not be mandatory on every button. Keep secondary actions visually quieter. Press feedback should be subtle and consistent with the app's motion language.

### C. Spatial rhythm

- Use generous whitespace where it supports focus; dense operational screens may need compact spacing.
- Small eyebrow labels can establish hierarchy, but use them sparingly and keep them readable.
- Check the optical alignment of icons, labels, and controls rather than relying only on mathematical centering.

## 5. Motion Choreography

Use motion to communicate state, spatial relationships, and feedback—not as decoration. Prefer springs for direct manipulation and transitions for appropriate state changes. A restrained easing curve such as `cubic-bezier(0.32, 0.72, 0, 1)` can be useful on the web when it matches the project's motion system.

### A. Navigation and menu reveals

- A floating navigation surface can feel distinct from the page edge when the product's navigation model supports it.
- A hamburger control may morph into a close icon, provided the state remains clear and accessible.
- For an expanded menu, use a coherent overlay and a brief, staged reveal only when it helps users understand hierarchy. Avoid delaying access to navigation with excessive animation.

### B. Button feedback

- Provide immediate press feedback when useful; retain a visible static state change as well.
- Internal icon movement can add subtle direction to an action, but avoid distracting movement or changes that affect hit targets.

### C. Entrance and scroll effects

- Use reveal effects selectively for meaningful content, not as a requirement for every item or every page load.
- For web scroll-triggered effects, use `IntersectionObserver` or the project's established animation library instead of continuous scroll handlers.
- For Flutter, use the app's established animation patterns and ensure off-screen lists remain efficient.

## 6. Performance Guardrails

- Prefer transform and opacity for animated elements. Avoid animating layout properties such as `top`, `left`, `width`, or `height` when a transform can achieve the same result.
- Apply backdrop blur only to small, fixed or sticky surfaces where supported; avoid blur on large scrolling regions, especially on mobile.
- Keep decorative grain textures lightweight, non-interactive, and behind content. Do not let overlays intercept input or obscure text.
- Use a deliberate z-index/layering scale instead of arbitrary high values.
- Add `will-change` only when profiling shows a need, and remove it when motion is no longer imminent.

## 7. Execution Protocol

When creating or upgrading UI:

1. **Inspect:** Identify the platform, design system, dependencies, screen purpose, and user flow.
2. **Choose:** Select a visual mood and layout approach that fit the product; explain the choice when useful.
3. **Scaffold:** Establish hierarchy, responsive structure, typography, and surface treatment using existing tokens.
4. **Build:** Implement components in the project's idiomatic style, preserving behavior and accessibility.
5. **Choreograph:** Add only purposeful motion, with reduced-motion and performance considerations.
6. **Verify:** Check responsive layouts, interaction states, contrast, and the relevant app tests or previews.

## 8. Pre-Output Checklist

- [ ] Visual direction and layout fit the product rather than following a generic template.
- [ ] Existing fonts, icons, dependencies, and design tokens were checked before introducing alternatives.
- [ ] Surface treatments communicate hierarchy instead of decorating every container.
- [ ] Primary and secondary actions are visually distinct and usable.
- [ ] Layout responds appropriately to small screens and touch interaction.
- [ ] Motion is purposeful, appropriately interruptible, and not the only feedback channel.
- [ ] Reduced-motion, contrast, accessibility, and performance have been considered.
- [ ] Platform-native patterns are used; web-specific examples were not copied into native code.
- [ ] Functionality and the existing design system remain intact.