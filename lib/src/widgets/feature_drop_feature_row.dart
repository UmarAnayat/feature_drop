import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/feature_drop_config.dart';
import '../motion/feature_drop_motion.dart';
import '../theme/feature_drop_theme.dart';
import 'feature_drop_stagger_controller.dart';

class FeatureDropFeatureRow extends StatefulWidget {
  const FeatureDropFeatureRow({
    super.key,
    required this.item,
    required this.index,
    required this.theme,
    required this.controller,
    required this.motion,
    required this.isExiting,
    this.onTap,
  });

  final FeatureDropFeatureItem item;
  final int index;
  final FeatureDropTheme theme;
  final FeatureDropStaggerController controller;
  final FeatureDropMotion motion;
  final bool isExiting;
  final VoidCallback? onTap;

  @override
  State<FeatureDropFeatureRow> createState() => _FeatureDropFeatureRowState();
}

class _FeatureDropFeatureRowState extends State<FeatureDropFeatureRow> {
  bool _pressed = false;

  Color get _accent =>
      widget.item.accentColor ?? widget.theme.accentForIndex(widget.index);

  @override
  Widget build(BuildContext context) {
    final row = widget.controller.rowAnimation(widget.index);
    final text = widget.controller.textAnimation(widget.index);
    final icon = widget.controller.iconAnimation(widget.index);
    final glow = widget.controller.glowAnimation(widget.index);

    return AnimatedBuilder(
      animation: Listenable.merge([row, text, icon, glow]),
      builder: (context, _) {
        final p = row.value.clamp(0.0, 1.0);
        final opacity = widget.isExiting ? 1 - p : p;
        final y = widget.isExiting
            ? lerpDouble(0, 8, p)!
            : lerpDouble(widget.motion.rowTranslateY, 0, p)!;
        final rotate = widget.isExiting
            ? 0.0
            : lerpDouble(widget.motion.rowStartRotation, 0, p)!;
        final pressScale = _pressed ? widget.motion.pressScale : 1.0;

        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0, y),
            child: Transform.rotate(
              angle: rotate,
              child: Transform.scale(
                scale: pressScale,
                alignment: Alignment.centerLeft,
                child: Semantics(
                  container: true,
                  label: widget.item.semanticsLabel,
                  button: widget.onTap != null,
                  child: ExcludeSemantics(
                    child: GestureDetector(
                      onTapDown: widget.onTap != null
                          ? (_) => setState(() => _pressed = true)
                          : null,
                      onTapUp: widget.onTap != null
                          ? (_) => setState(() => _pressed = false)
                          : null,
                      onTapCancel: widget.onTap != null
                          ? () => setState(() => _pressed = false)
                          : null,
                      onTap: widget.onTap == null
                          ? null
                          : () {
                              HapticFeedback.selectionClick();
                              widget.onTap!();
                            },
                      child: _RowSurface(
                        item: widget.item,
                        theme: widget.theme,
                        accent: _accent,
                        textOpacity: text.value,
                        iconScale: lerpDouble(0.86, 1, icon.value)!,
                        glowOpacity: glow.value,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RowSurface extends StatelessWidget {
  const _RowSurface({
    required this.item,
    required this.theme,
    required this.accent,
    required this.textOpacity,
    required this.iconScale,
    required this.glowOpacity,
  });

  final FeatureDropFeatureItem item;
  final FeatureDropTheme theme;
  final Color accent;
  final double textOpacity;
  final double iconScale;
  final double glowOpacity;

  @override
  Widget build(BuildContext context) {
    final isDark = theme.isDark;
    final surface = isDark
        ? const Color(0xFF1A1A1E)
        : Color.alphaBlend(
            Colors.white.withValues(alpha: 0.84),
            Theme.of(context).colorScheme.surfaceContainerLow,
          );

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      constraints: const BoxConstraints(minHeight: 80),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: surface,
        border: Border.all(
          color: isDark ? const Color(0x1FFFFFFF) : theme.border.withValues(alpha: 0.8),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Transform.scale(
            scale: iconScale,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    accent.withValues(alpha: 0.24),
                    accent.withValues(alpha: 0.10),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: glowOpacity),
                    blurRadius: 14,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Icon(item.icon, size: 22, color: accent),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Opacity(
              opacity: textOpacity.clamp(0.0, 1.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.2,
                            color: theme.textPrimary,
                          ),
                        ),
                      ),
                      if (item.badge != null)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.20),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            item.badge!,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: accent,
                              height: 1,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.45,
                      color: theme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
