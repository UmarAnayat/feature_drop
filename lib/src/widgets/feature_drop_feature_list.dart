import 'package:flutter/material.dart';

import '../models/feature_drop_config.dart';
import '../motion/feature_drop_motion.dart';
import '../theme/feature_drop_theme.dart';
import 'feature_drop_feature_row.dart';
import 'feature_drop_stagger_controller.dart';

class FeatureDropFeatureList extends StatelessWidget {
  const FeatureDropFeatureList({
    super.key,
    required this.features,
    required this.theme,
    required this.controller,
    required this.motion,
    required this.isExiting,
    this.onFeatureTap,
  });

  final List<FeatureDropFeatureItem> features;
  final FeatureDropTheme theme;
  final FeatureDropStaggerController controller;
  final FeatureDropMotion motion;
  final bool isExiting;
  final void Function(int index, FeatureDropFeatureItem feature)? onFeatureTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 390,
      child: _ScrollFadeMask(
        child: ListView.builder(
          physics: const BouncingScrollPhysics(),
          itemCount: features.length,
          itemBuilder: (context, index) {
            final feature = features[index];
            return FeatureDropFeatureRow(
              key: ValueKey('feature_$index'),
              item: feature,
              index: index,
              theme: theme,
              controller: controller,
              motion: motion,
              isExiting: isExiting,
              onTap: onFeatureTap == null
                  ? null
                  : () => onFeatureTap!(index, feature),
            );
          },
        ),
      ),
    );
  }
}

class _ScrollFadeMask extends StatelessWidget {
  const _ScrollFadeMask({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          Colors.white,
          Colors.white,
          Colors.transparent,
        ],
        stops: [0, 0.04, 0.96, 1],
      ).createShader(bounds),
      blendMode: BlendMode.dstIn,
      child: child,
    );
  }
}
