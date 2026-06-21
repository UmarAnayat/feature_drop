/// Premium immersive feature drops for Flutter.
///
/// Cinematic overlay cards with glass UI and spring motion.
library;

import 'package:flutter/material.dart';

export 'src/models/feature_drop_config.dart';
export 'src/motion/feature_drop_motion.dart';
export 'src/overlay/feature_drop_overlay.dart';
export 'src/theme/feature_drop_theme.dart';
export 'src/widgets/feature_drop_feature_list.dart';
export 'src/widgets/feature_drop_feature_row.dart';
export 'src/widgets/feature_drop_stagger_controller.dart';

import 'src/models/feature_drop_config.dart';
import 'src/motion/feature_drop_motion.dart';
import 'src/overlay/feature_drop_overlay.dart';
import 'src/theme/feature_drop_theme.dart';

class FeatureDrop {
  FeatureDrop._();

  static Future<void> show(
    BuildContext context, {
    required FeatureDropConfig config,
    FeatureDropPresentation presentation = FeatureDropPresentation.cardStack,
    FeatureDropTheme? theme,
    FeatureDropMotion motion = FeatureDropMotion.cinematic,
    void Function(int index, FeatureDropFeatureItem feature)? onFeatureTap,
  }) {
    final resolvedTheme = theme ??
        FeatureDropTheme.material3(
          brightness: Theme.of(context).brightness,
        );

    return Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierColor: Colors.transparent,
        pageBuilder: (context, animation, secondaryAnimation) {
          return FeatureDropOverlay(
            config: config,
            theme: resolvedTheme,
            presentation: presentation,
            motion: motion,
            onFeatureTap: onFeatureTap,
          );
        },
        transitionDuration: const Duration(milliseconds: 1),
        reverseTransitionDuration: const Duration(milliseconds: 1),
      ),
    );
  }
}

class FeatureDropDemoData {
  FeatureDropDemoData._();

  static List<FeatureDropFeatureItem> get features => const [
        FeatureDropFeatureItem(
          icon: Icons.flash_on_rounded,
          title: 'Instant Checkout',
          description: 'Pay in 2 taps with saved methods.',
          accentColor: FeatureDropTheme.accentIndigo,
          badge: 'NEW',
        ),
        FeatureDropFeatureItem(
          icon: Icons.manage_search_rounded,
          title: 'Smart Search',
          description: 'Find anything instantly with fuzzy matching.',
          accentColor: FeatureDropTheme.accentBlue,
        ),
        FeatureDropFeatureItem(
          icon: Icons.cloud_off_rounded,
          title: 'Offline Mode',
          description: 'Keep working without a connection.',
          accentColor: FeatureDropTheme.accentTeal,
        ),
        FeatureDropFeatureItem(
          icon: Icons.verified_user_rounded,
          title: 'Security Shield',
          description: 'Biometric lock and end-to-end encryption.',
          accentColor: FeatureDropTheme.accentEmerald,
          badge: 'PRO',
        ),
        FeatureDropFeatureItem(
          icon: Icons.dark_mode_rounded,
          title: 'Dark Theme 2.0',
          description: 'Richer contrast with true OLED blacks.',
          accentColor: FeatureDropTheme.accentViolet,
        ),
      ];

  static FeatureDropConfig get config => FeatureDropConfig(
        version: '2.0.0',
        title: 'Feature Drop',
        subtitle: 'Your app just got smarter.',
        features: features,
        animation: FeatureDropListAnimation.staggeredReveal,
      );
}
