import 'package:flutter/material.dart';

enum FeatureDropListAnimation {
  none,
  staggeredReveal,
}

enum FeatureDropPresentation {
  cardStack,
  storyPager,
  editorial,
}

class FeatureDropFeatureItem {
  const FeatureDropFeatureItem({
    required this.icon,
    required this.title,
    required this.description,
    this.accentColor,
    this.badge,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color? accentColor;
  final String? badge;

  String get semanticsLabel => 'Feature: $title. $description';
}

class FeatureDropConfig {
  const FeatureDropConfig({
    required this.version,
    required this.title,
    required this.subtitle,
    required this.features,
    this.animation = FeatureDropListAnimation.staggeredReveal,
    this.continueLabel = 'Continue',
    this.dismissLabel = 'Close feature drop',
  });

  final String version;
  final String title;
  final String subtitle;
  final List<FeatureDropFeatureItem> features;
  final FeatureDropListAnimation animation;
  final String continueLabel;
  final String dismissLabel;
}
