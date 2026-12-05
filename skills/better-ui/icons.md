# Icons

Use the project's existing icon set and maintain one stroke weight per icon set; do not mix libraries on a single surface.

## Stroke and visual weight

Match icon stroke to nearby text: use `1.5px` beside regular (`400`) text and `2px` beside semibold (`600`) text. Optically adjust asymmetric icons when geometric alignment looks wrong.

## State and variants

Use one SVG with `currentColor`; express hover, selected, and disabled states through CSS color and opacity rather than separate assets. Prefer outline icons by default and use the fill variant for the active state.

## Sizing and direction

Follow the project's existing icon size tokens and keep sizes consistent within similar controls. In RTL layouts, flip only icons that communicate direction or navigation; keep non-directional symbols unchanged.

## Icon transitions

For contextual icon changes, animate opacity, scale, and blur rather than toggling visibility. Use scale `0.25` to `1`, opacity `0` to `1`, blur `4px` to `0px`, and the project's motion library with a spring duration of `0.3` and `bounce: 0`, if installed. Without one, keep both icons in the DOM and cross-fade with `cubic-bezier(0.2, 0, 0, 1)`.