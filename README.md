# Feature Drop

Premium in-app feature drops for Flutter — cinematic floating overlay cards with glass UI, blur backdrop, and Keynote-style staggered reveals.

![Feature Drop demo](assets/demo/feature_drop_demo.gif)

## Why Feature Drop?

Most Flutter apps still ship "What's New" as a plain bottom sheet. **Feature Drop** is built for product teams who want release notes to feel like part of the app — not an afterthought.

- Detached floating card (centered, radius 32) — no handle bar
- Cinematic blur backdrop with spring stagger animations
- Custom overlay route — intentionally **not** `showModalBottomSheet`
- Light & dark mode ready

## Presentation Modes

| Mode | Best for |
|------|----------|
| `FeatureDropPresentation.cardStack` | Premium floating card with staggered mini-cards |
| `FeatureDropPresentation.storyPager` | Swipeable story flow with dots + Next/Done |
| `FeatureDropPresentation.editorial` | Magazine-style release notes with sticky CTA |

## Quick start

```dart
import 'package:feature_drop/feature_drop.dart';

FeatureDrop.show(
  context,
  presentation: FeatureDropPresentation.cardStack,
  config: FeatureDropConfig(
    version: '2.0.0',
    title: 'Feature Drop',
    subtitle: 'Your app just got smarter.',
    features: FeatureDropDemoData.features,
  ),
  motion: FeatureDropMotion.cinematic,
);
```

## Motion defaults (cinematic)

| Property | Value |
|----------|-------|
| Backdrop blur | `16` |
| Backdrop dim | `0.55` |
| Card scale-in | `0.88 → 1.0` |
| Row stagger | `70ms` |
| Row duration | `450ms` |
| Spring | stiffness `240`, damping `22` |

## Run the demo

```bash
flutter run
```

The demo dashboard includes chips to switch modes: **CardStack / StoryPager / Editorial**.

## Tests

```bash
flutter analyze
flutter test
```

## License

MIT © [Umar Anayat](https://github.com/UmarAnayat)
