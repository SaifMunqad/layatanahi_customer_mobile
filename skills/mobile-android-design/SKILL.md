---
name: mobile-android-design
description: Master Material Design 3 and Jetpack Compose patterns for building native Android apps. Use when designing Android interfaces, implementing Compose UI, or following Google's Material Design guidelines.
---

# Android Mobile Design

Use Material Design 3 (Material You) and Jetpack Compose to build modern, adaptive Android applications that integrate with the Android ecosystem. Preserve the app's established architecture, design system, and interaction patterns; prefer Material components and theme tokens over one-off styling.

This skill is for native Android UI. In a Flutter project, use Flutter's Material 3 equivalents and existing widgets rather than introducing Jetpack Compose.

## When to Use This Skill

- Designing Android app interfaces following Material Design 3
- Building Jetpack Compose UI and layouts
- Implementing Android navigation patterns with Navigation Compose
- Creating adaptive layouts for phones, tablets, and foldables
- Using Material 3 theming with dynamic colors
- Building accessible Android interfaces
- Implementing Android-specific gestures and interactions
- Designing for different screen configurations

## Core Concepts

See [Core Concepts](references/details.md) for detailed guidance on theming, Compose layout and state, adaptive design, navigation, accessibility, and performance.

## Quick Start Component

```kotlin
@Composable
fun ItemListCard(
    item: Item,
    onItemClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    Card(
        onClick = onItemClick,
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(12.dp)
    ) {
        Row(
            modifier = Modifier
                .padding(16.dp)
                .fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Box(
                modifier = Modifier
                    .size(48.dp)
                    .clip(CircleShape)
                    .background(MaterialTheme.colorScheme.primaryContainer),
                contentAlignment = Alignment.Center
            ) {
                Icon(
                    imageVector = Icons.Default.Star,
                    contentDescription = null,
                    tint = MaterialTheme.colorScheme.onPrimaryContainer
                )
            }

            Spacer(modifier = Modifier.width(16.dp))

            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = item.title,
                    style = MaterialTheme.typography.titleMedium
                )
                Text(
                    text = item.subtitle,
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }

            Icon(
                imageVector = Icons.Default.ChevronRight,
                contentDescription = null,
                tint = MaterialTheme.colorScheme.onSurfaceVariant
            )
        }
    }
}
```

## Best Practices

1. **Use Material Theme**: Read colors, typography, and shapes from `MaterialTheme` so components adapt to light and dark themes.
2. **Support Dynamic Color**: Offer Android 12+ dynamic color where appropriate, with a deliberate branded fallback on earlier versions.
3. **Build Adaptive Layouts**: Use window size information to adapt navigation and content for phones, tablets, and foldables.
4. **Describe Meaningful Icons**: Provide content descriptions for informative images and icons; use `null` for purely decorative graphics.
5. **Meet Touch Target Guidance**: Keep interactive targets at least `48.dp` and leave enough separation to avoid accidental activation.
6. **Hoist State**: Keep reusable UI stateless where practical, and pass state plus event callbacks from its owner.
7. **Choose State APIs Deliberately**: Use `remember` for composition-scoped state and `rememberSaveable` for small UI state that should survive recreation.
8. **Add Previews**: Use `@Preview` for meaningful theme, device, and state variations.

## Common Issues

- **Unnecessary recomposition**: Keep frequently changing state narrow; use stable inputs and only add `remember` or `derivedStateOf` when it improves measured behavior.
- **State loss**: Persist restorable UI state with `rememberSaveable` or a state holder appropriate to its lifetime.
- **Slow long lists**: Use `LazyColumn` or `LazyRow`, provide stable item keys, and avoid eagerly composing large collections.
- **Missing theme context**: Ensure app surfaces and previews are wrapped in the app's `MaterialTheme`.
- **Navigation failures**: Model destinations and back-stack behavior explicitly; handle deep links and system back consistently.
- **Leaked work**: Tie coroutine work to an appropriate lifecycle and use `DisposableEffect` to release resources that require cleanup.