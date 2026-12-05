# Surfaces

Apply these surface principles while building or reviewing interface details. Preserve the project's established components, tokens, and density.

## Concentric border radius

For nested surfaces, calculate `outer radius = inner radius + padding`. Avoid giving a parent and its closely nested child the same radius; the inner corner can look pinched.

## Optical alignment

Prefer optical alignment over geometric centering when a shape looks visually off-center. Icon buttons, play triangles, and asymmetric icons may need a small manual adjustment.

## Shadows and borders

Use layered transparent shadows for elevation on buttons, cards, and containers when a border would only create depth. Keep borders that communicate structure or state, such as dividers, separators, selected states, and focus states.

## Image outlines

Use a subtle `1px` outline with low opacity for image depth. Use pure black in light mode (`oklch(0 0 0 / 0.1)`) and pure white in dark mode (`oklch(1 0 0 / 0.1)`); avoid tinted or near-black neutrals.

## Press feedback

Use `scale(0.96)` for button press feedback; do not go below `0.95`. Provide a `static` option to disable the effect where motion would distract.