# Performance

Keep transitions specific and use `will-change` only when it addresses observed stutter.

## Transition properties

Never use `transition: all`. Specify only the properties that change, for example `transition-property: scale, opacity`. Tailwind's `transition-transform` covers `transform`, `translate`, `scale`, and `rotate`.

## `will-change`

Use `will-change` sparingly and only for compositable properties such as `transform`, `opacity`, or `filter`. Do not use `will-change: all`; add a hint only after noticing first-frame stutter.