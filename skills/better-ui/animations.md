# Animations

Match the project's motion language and use animation only when it improves feedback or hierarchy. Motion should never be the only indication of state; pair it with a static cue such as color, an icon, or a label.

## Interactive transitions

Use CSS transitions for interactive state changes because they can be interrupted. Reserve keyframes for staged sequences that run once. Do not use `transition: all`; name the properties that change.

## Enter and exit

For an infrequent entrance that communicates hierarchy, split content into semantic chunks and stagger them by about `100ms`. Do not stagger routine, high-frequency interactions. Keep exits softer than entrances: use a small fixed `translateY` rather than collapsing full height, with `ease-out` for both.

## Contextual icons

Animate icon changes using `opacity`, `scale`, and `blur`: scale `0.25` to `1`, opacity `0` to `1`, and blur `4px` to `0px`. With `motion` or `framer-motion`, use `transition: { type: "spring", duration: 0.3, bounce: 0 }`. Without a motion library, keep both icons in the DOM (one absolutely positioned) and cross-fade using `cubic-bezier(0.2, 0, 0, 1)`.

## Load and press states

Use `initial={false}` on `AnimatePresence` to skip default state animations on the initial render, while preserving intentional page entrances. For press feedback, use `scale(0.96)` and allow it to be disabled with a `static` prop when motion would distract.

## Restraint and review

Avoid custom animations on high-frequency interactions; use instant feedback or an opacity/color transition of at most `150ms`. When reviewing, inspect relevant hover, focus, active, loading, and empty states, and replay motion at 10% speed.