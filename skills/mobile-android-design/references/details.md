# Core Concepts

Use these principles when building native Android interfaces with Material 3 and Jetpack Compose. Follow the versions and APIs already adopted by the project; do not introduce a new UI architecture or dependency just to apply a guideline.

## Material 3 foundations

Material 3 provides a coordinated system for color, typography, shapes, components, and interaction states. Start with the project's `MaterialTheme` and standard Material components, then customize the theme centrally when the product needs a distinct identity. Avoid hard-coded colors and ad hoc component styling that drift between screens.

### Theming and color

- Use semantic roles from `MaterialTheme.colorScheme`, such as `surface`, `onSurface`, `primary`, and `error`, rather than using palette positions or literal colors in screens.
- Define light and dark schemes together. Check text, icons, controls, and disabled states for adequate contrast in both.
- On Android 12 and later, dynamic color can personalize the app from the user's wallpaper. Make it an intentional product choice, and keep a branded fallback for earlier versions or when dynamic color is not desired.
- Apply the same app theme to previews and all app destinations. Avoid nesting unrelated theme providers that make colors or typography change unexpectedly.
- Use `MaterialTheme.typography` and `MaterialTheme.shapes` as the source for component text and shape defaults. Introduce tokens centrally when the design requires extensions.

### Components and surfaces

- Prefer the component that matches the user's intent: a clickable `Card` for a selectable item, a `Button` for a primary action, and a `TextButton` for a lower-emphasis action.
- Communicate hierarchy with Material surface roles, shape, spacing, and elevation. Elevation should clarify layering, not decorate every container.
- Keep interactive states visible: pressed, focused, selected, disabled, and loading states should have clear visual feedback.
- Respect component semantics. A decorative icon inside a labelled button usually has `contentDescription = null`; an icon that communicates unique information needs a description.
- Keep related design choices in shared components and theme tokens so screens remain consistent and can evolve together.

## Compose layout

Compose UI is a tree of composables. Build that tree from small composables with clear responsibilities, and use the standard layout primitives before custom measurement or drawing.

### Layout primitives and modifiers

- Use `Row` for horizontal arrangements, `Column` for vertical arrangements, and `Box` for layering or alignment. Use `weight` to allocate remaining space rather than hard-coding widths.
- Apply `Modifier` parameters to reusable composables so callers can control placement and sizing. Follow the surrounding code's modifier ordering; modifier order affects layout, drawing, and input behavior.
- Use `Arrangement` and `Alignment` to express layout intent. Avoid spacer chains or arbitrary offsets when padding, arrangement, or alignment can describe the same design more clearly.
- Account for system bars, display cutouts, and the on-screen keyboard with the app's established window-insets approach. Do not rely on device-specific fixed top or bottom padding.
- Use `LazyColumn` / `LazyRow` for collections that can grow or scroll. Provide stable keys when item identity matters, and avoid placing a large eager `Column` inside another scrolling container.
- Keep layouts flexible across font scaling, translations, and width changes. Avoid fixed dimensions for content that should wrap or expand.

### Adaptive screens

An Android screen can run in split-screen, on a tablet, or on a foldable; it is not safe to infer available space solely from a device label. Base layout decisions on the current window size and the adaptive APIs available in the project.

- Use window size classes or the project's window-adaptive library to select a suitable arrangement for compact, medium, and expanded windows.
- Adapt navigation to available space: a bottom navigation bar may suit compact layouts, while a navigation rail or drawer may fit wider windows.
- On wider screens, use additional space for meaningful structure such as a list-detail layout or supporting pane rather than stretching phone content edge-to-edge.
- Re-evaluate the layout as the window changes. Do not assume the initial orientation, size, posture, or a permanent hinge position.
- Keep important content usable when a fold or hinge separates the display; use window/layout information instead of placing controls under an occlusion.

## State and recomposition

Compose renders from state. A clear ownership model makes UI predictable, testable, and resilient to configuration changes.

### State hoisting and flow

- Keep state at the lowest common owner that needs to read or update it. Reusable UI should commonly receive values and callbacks instead of owning business state itself.
- Prefer a unidirectional flow: state flows down to composables and user events flow back to the owner.
- Use `remember` for state that belongs only to the current composition. Use `rememberSaveable` for small UI state that should survive activity recreation and process restoration where supported.
- Put screen or business state in the app's established state holder or `ViewModel`; do not store long-lived business data solely in a composable.
- Collect `Flow` using lifecycle-aware collection APIs when available in the project, so collection follows the visible UI lifecycle.
- Use effect APIs according to their lifecycle: `LaunchedEffect` for composition-scoped suspend work, `DisposableEffect` for resources that require cleanup, and `SideEffect` to publish successful composition results. Keep side effects out of the composable body.

### Recomposition and performance

- Recomposition is normal. First keep composables pure and state reads appropriately scoped; optimize only after identifying an actual performance issue.
- Avoid expensive calculations and object creation directly in frequently recomposed code when they can be safely remembered or moved to a state holder.
- Use `derivedStateOf` when it meaningfully reduces updates observed by a UI, not as a default wrapper around every calculation.
- Keep lazy-list item identity stable with keys. Avoid unstable or changing keys that cause remembered item state to move or reset unexpectedly.
- For image-heavy lists, use the app's established image-loading and caching solution and size images appropriately for their rendered bounds.
- Avoid unnecessary nested scrolling containers, deep layout wrappers, and custom layout code when standard components can meet the requirement.

## Navigation and interactions

Use the navigation approach already present in the app, including its route model and dependency versions. Navigation is part of app state and should remain predictable under system back, deep links, and recreation.

- Model destinations and arguments explicitly. Keep navigation actions at an appropriate screen or app-level boundary rather than embedding route manipulation in low-level reusable components.
- Define the expected back-stack behavior for each flow, including returning from details, dialogs, and nested destinations.
- Handle deep links and invalid or missing arguments safely. Do not assume navigation always starts at the same screen.
- Use Material navigation components when they fit the destination structure and available window size.
- Use platform-standard gestures and components. Ensure swipe or drag gestures do not conflict with system navigation, scrolling, or accessibility actions.
- Prefer built-in component interaction behavior and semantics over custom clickable surfaces. If custom input is necessary, provide the corresponding semantics and interaction feedback.

## Accessibility and localization

Accessible behavior should be part of the component design, not an afterthought.

- Keep interactive targets at least `48.dp` in each dimension where practical, and provide adequate spacing between adjacent controls.
- Give informative images and standalone icon actions meaningful labels. Use `contentDescription = null` for decorative imagery so assistive technology can skip it.
- Preserve semantic roles and state for custom controls. Use the appropriate clickable, toggleable, or selectable APIs instead of raw pointer input when possible.
- Check text and control contrast in light, dark, and dynamic color schemes. Do not use color as the only way to distinguish status or selection.
- Support system font scaling and long translated strings. Prefer flexible layouts over clipping or fixed-height text containers.
- Let locale-aware layout direction work naturally. Avoid hard-coded left/right alignment when start/end semantics are appropriate.
- Respect system settings and app conventions for animation and input. Motion must not be the only feedback for a state change.

## Previewing and testing

Previews speed up design iteration, but do not replace device and accessibility verification.

- Add `@Preview` variants for light and dark themes and for important states such as loading, empty, error, and populated content.
- Preview compact and wider widths when layout adaptation is relevant. Use realistic text lengths and right-to-left locales for screens that support them.
- Keep previews self-contained with representative sample data; avoid requiring a live network or mutable production state.
- Test important interactions and state transitions with Compose UI tests where practical, including semantics and navigation outcomes.
- Validate on representative emulator/device sizes and with accessibility tools when the change affects layout, controls, or semantics.

## Common failure patterns

| Problem | Better approach |
| --- | --- |
| Hard-coded colors break in dark mode | Use semantic `MaterialTheme.colorScheme` roles and verify both schemes |
| Large lists compose slowly | Use lazy layouts with stable keys and appropriately sized content |
| UI state resets after recreation | Select a state owner and use saveable UI state where restoration is required |
| Adaptive UI only works at one width | Derive layout from current window size and re-evaluate when it changes |
| Icon-only actions are unclear to screen readers | Provide a meaningful label on the interactive element |
| Coroutines or listeners outlive a screen | Tie work to lifecycle-aware scopes and clean up resources in effects |
| Previews differ from the actual app theme | Wrap previews in the same app theme and include relevant theme variants |