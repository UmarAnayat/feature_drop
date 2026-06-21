import 'package:feature_drop/feature_drop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FeatureDropFeatureList', () {
    testWidgets('renders 5 rows with correct titles', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: _FeatureListHarness(
            reduceMotion: true,
            features: FeatureDropDemoData.features,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Instant Checkout'), findsOneWidget);
      expect(find.text('Smart Search'), findsOneWidget);
      expect(find.text('Offline Mode'), findsOneWidget);
      expect(find.text('Security Shield'), findsOneWidget);
      expect(find.text('Dark Theme 2.0'), findsOneWidget);
    });

    testWidgets('semantics labels are present', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: _FeatureListHarness(
            reduceMotion: true,
            features: FeatureDropDemoData.features,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final handle = tester.ensureSemantics();
      expect(
        find.bySemanticsLabel(
          'Feature: Instant Checkout. Pay in 2 taps with saved methods.',
        ),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('stagger starts hidden then reveals', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: _FeatureListHarness(
            reduceMotion: false,
            features: FeatureDropDemoData.features.take(1).toList(),
          ),
        ),
      );
      await tester.pump();

      expect(_rowOpacity(tester, 0), lessThan(1));
      await tester.pump(FeatureDropMotion.cinematic.rowTimelineDuration(1));
      await tester.pump();
      expect(_rowOpacity(tester, 0), 1);
    });
  });
}

double _rowOpacity(WidgetTester tester, int rowIndex) {
  final row = find.byType(FeatureDropFeatureRow).at(rowIndex);
  final opacityFinder = find.descendant(of: row, matching: find.byType(Opacity));
  return tester.widget<Opacity>(opacityFinder.first).opacity;
}

class _FeatureListHarness extends StatefulWidget {
  const _FeatureListHarness({
    required this.features,
    required this.reduceMotion,
  });

  final List<FeatureDropFeatureItem> features;
  final bool reduceMotion;

  @override
  State<_FeatureListHarness> createState() => _FeatureListHarnessState();
}

class _FeatureListHarnessState extends State<_FeatureListHarness>
    with TickerProviderStateMixin {
  late FeatureDropStaggerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = FeatureDropStaggerController(
      vsync: this,
      itemCount: widget.features.length,
      reduceMotion: widget.reduceMotion,
      motion: FeatureDropMotion.cinematic,
    );
    _controller.init();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: FeatureDropFeatureList(
          features: widget.features,
          theme: FeatureDropTheme.material3(),
          controller: _controller,
          motion: FeatureDropMotion.cinematic,
          isExiting: false,
        ),
      ),
    );
  }
}
