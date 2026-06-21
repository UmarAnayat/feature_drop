import 'package:feature_drop/feature_drop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const size = Size(430, 932);

  Future<void> pumpOverlayGolden(
    WidgetTester tester, {
    required FeatureDropPresentation presentation,
    required Brightness brightness,
    required String goldenName,
  }) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final theme = FeatureDropTheme.material3(brightness: brightness);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          brightness: brightness,
          useMaterial3: true,
        ),
        home: MediaQuery(
          data: const MediaQueryData(
            size: size,
            disableAnimations: true,
          ),
          child: Scaffold(
            backgroundColor:
                brightness == Brightness.dark ? const Color(0xFF070708) : const Color(0xFFF8FAFC),
            body: FeatureDropOverlay(
              config: FeatureDropDemoData.config,
              theme: theme,
              presentation: presentation,
              motion: FeatureDropMotion.cinematic,
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    await expectLater(
      find.byType(FeatureDropOverlay),
      matchesGoldenFile('goldens/$goldenName.png'),
    );
  }

  testWidgets('cardStack light golden', (tester) async {
    await pumpOverlayGolden(
      tester,
      presentation: FeatureDropPresentation.cardStack,
      brightness: Brightness.light,
      goldenName: 'cardstack_light',
    );
  });

  testWidgets('cardStack dark golden', (tester) async {
    await pumpOverlayGolden(
      tester,
      presentation: FeatureDropPresentation.cardStack,
      brightness: Brightness.dark,
      goldenName: 'cardstack_dark',
    );
  });

  testWidgets('storyPager light golden', (tester) async {
    await pumpOverlayGolden(
      tester,
      presentation: FeatureDropPresentation.storyPager,
      brightness: Brightness.light,
      goldenName: 'storypager_light',
    );
  });

  testWidgets('storyPager dark golden', (tester) async {
    await pumpOverlayGolden(
      tester,
      presentation: FeatureDropPresentation.storyPager,
      brightness: Brightness.dark,
      goldenName: 'storypager_dark',
    );
  });

  testWidgets('editorial light golden', (tester) async {
    await pumpOverlayGolden(
      tester,
      presentation: FeatureDropPresentation.editorial,
      brightness: Brightness.light,
      goldenName: 'editorial_light',
    );
  });

  testWidgets('editorial dark golden', (tester) async {
    await pumpOverlayGolden(
      tester,
      presentation: FeatureDropPresentation.editorial,
      brightness: Brightness.dark,
      goldenName: 'editorial_dark',
    );
  });
}
