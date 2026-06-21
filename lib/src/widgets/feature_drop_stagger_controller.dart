import 'package:flutter/material.dart';

import '../motion/feature_drop_motion.dart';

class FeatureDropStaggerController {
  FeatureDropStaggerController({
    required TickerProvider vsync,
    required this.itemCount,
    required this.reduceMotion,
    required this.motion,
  }) : _vsync = vsync;

  final TickerProvider _vsync;
  final int itemCount;
  final bool reduceMotion;
  final FeatureDropMotion motion;

  AnimationController? _enterController;
  AnimationController? _exitController;
  bool _isExiting = false;

  bool get isExiting => _isExiting;

  AnimationController get activeController =>
      _isExiting ? _exitController! : _enterController!;

  void init() {
    if (reduceMotion || itemCount == 0) return;
    _enterController?.dispose();
    _exitController?.dispose();

    _enterController = AnimationController(
      vsync: _vsync,
      duration: motion.rowTimelineDuration(itemCount),
    )..forward(from: 0);

    _exitController = AnimationController(
      vsync: _vsync,
      duration: motion.rowExitDuration,
    );

    _isExiting = false;
  }

  Animation<double> rowAnimation(int index) {
    if (reduceMotion || itemCount == 0) {
      return const AlwaysStoppedAnimation<double>(1);
    }

    final interval = _isExiting
        ? motion.rowExitInterval(index, itemCount)
        : motion.rowInterval(index, itemCount);

    return CurvedAnimation(
      parent: activeController,
      curve: Interval(
        interval.start,
        interval.end,
        curve: _isExiting ? Curves.easeInCubic : Curves.easeOutCubic,
      ),
    );
  }

  Animation<double> textAnimation(int index) {
    final row = rowAnimation(index);
    return CurvedAnimation(
      parent: row,
      curve: const Interval(0, 0.85, curve: Curves.easeOut),
    );
  }

  Animation<double> iconAnimation(int index) {
    final row = rowAnimation(index);
    return CurvedAnimation(
      parent: row,
      curve: const Interval(0.14, 1, curve: Curves.easeOutBack),
    );
  }

  Animation<double> glowAnimation(int index) {
    final row = rowAnimation(index);
    return TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 0.30), weight: 45),
      TweenSequenceItem(tween: Tween(begin: 0.30, end: 0.12), weight: 55),
    ]).animate(
      CurvedAnimation(parent: row, curve: const Interval(0.2, 1)),
    );
  }

  Future<void> playExit() async {
    if (reduceMotion || itemCount == 0) return;
    _isExiting = true;
    await _exitController!.forward(from: 0);
  }

  void reset() {
    _isExiting = false;
    _exitController?.reset();
    _enterController?.forward(from: 0);
  }

  void dispose() {
    _enterController?.dispose();
    _exitController?.dispose();
    _enterController = null;
    _exitController = null;
  }
}
