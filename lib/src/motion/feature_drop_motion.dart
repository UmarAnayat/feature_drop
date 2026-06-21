import 'package:flutter/physics.dart';

class FeatureDropMotion {
  const FeatureDropMotion({
    required this.backdropDuration,
    required this.cardDuration,
    required this.headerDuration,
    required this.rowEnterDuration,
    required this.rowExitDuration,
    required this.ctaDuration,
    required this.staggerInterval,
    required this.initialRowDelay,
    required this.backdropBlur,
    required this.backdropDimOpacity,
    required this.cardStartScale,
    required this.pressScale,
    required this.rowTranslateY,
    required this.rowStartRotation,
    required this.spring,
  });

  final Duration backdropDuration;
  final Duration cardDuration;
  final Duration headerDuration;
  final Duration rowEnterDuration;
  final Duration rowExitDuration;
  final Duration ctaDuration;
  final Duration staggerInterval;
  final Duration initialRowDelay;

  final double backdropBlur;
  final double backdropDimOpacity;
  final double cardStartScale;
  final double pressScale;
  final double rowTranslateY;
  final double rowStartRotation;
  final SpringDescription spring;

  static const cinematic = FeatureDropMotion(
    backdropDuration: Duration(milliseconds: 260),
    cardDuration: Duration(milliseconds: 420),
    headerDuration: Duration(milliseconds: 360),
    rowEnterDuration: Duration(milliseconds: 450),
    rowExitDuration: Duration(milliseconds: 260),
    ctaDuration: Duration(milliseconds: 260),
    staggerInterval: Duration(milliseconds: 70),
    initialRowDelay: Duration(milliseconds: 220),
    backdropBlur: 16,
    backdropDimOpacity: 0.55,
    cardStartScale: 0.88,
    pressScale: 0.985,
    rowTranslateY: 16,
    rowStartRotation: -0.01745,
    spring: SpringDescription(mass: 1, stiffness: 240, damping: 22),
  );

  Duration rowTimelineDuration(int itemCount) {
    if (itemCount <= 0) return rowEnterDuration;
    final delayMs = initialRowDelay.inMilliseconds +
        (itemCount - 1) * staggerInterval.inMilliseconds;
    return Duration(milliseconds: delayMs + rowEnterDuration.inMilliseconds);
  }

  ({double start, double end}) rowInterval(int index, int itemCount) {
    if (itemCount <= 1) return (start: 0, end: 1);
    final total = rowTimelineDuration(itemCount).inMilliseconds;
    final startMs =
        initialRowDelay.inMilliseconds + index * staggerInterval.inMilliseconds;
    final endMs = startMs + rowEnterDuration.inMilliseconds;
    return (
      start: (startMs / total).clamp(0.0, 1.0),
      end: (endMs / total).clamp(0.0, 1.0),
    );
  }

  ({double start, double end}) rowExitInterval(int index, int itemCount) {
    if (itemCount <= 1) return (start: 0, end: 1);
    final reverse = itemCount - 1 - index;
    final offset = reverse * 0.08;
    return (
      start: offset.clamp(0.0, 0.7),
      end: (offset + 0.55).clamp(0.0, 1.0),
    );
  }
}
