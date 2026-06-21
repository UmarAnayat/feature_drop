import 'package:feature_drop/feature_drop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('storyPager shows Next then Done', (tester) async {
    await tester.pumpWidget(_OverlayHarness(
      presentation: FeatureDropPresentation.storyPager,
    ));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    for (var i = 0; i < FeatureDropDemoData.features.length - 1; i++) {
      expect(find.text('Next'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }

    expect(find.text('Done'), findsOneWidget);
  });

  testWidgets('editorial mode renders headline and feature blocks', (tester) async {
    await tester.pumpWidget(_OverlayHarness(
      presentation: FeatureDropPresentation.editorial,
    ));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text("What's new in 2.0.0"), findsOneWidget);
    expect(find.text('Instant Checkout'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(find.text('Security Shield'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });
}

class _OverlayHarness extends StatelessWidget {
  const _OverlayHarness({required this.presentation});

  final FeatureDropPresentation presentation;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Builder(
        builder: (context) {
          return Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  FeatureDrop.show(
                    context,
                    presentation: presentation,
                    config: FeatureDropDemoData.config,
                    theme: FeatureDropTheme.material3(
                      brightness: Brightness.dark,
                    ),
                  );
                },
                child: const Text('open'),
              ),
            ),
          );
        },
      ),
    );
  }
}
