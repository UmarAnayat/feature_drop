import 'dart:math' as math;
import 'dart:ui';

import 'package:feature_drop/feature_drop.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const FeatureDropDemoApp());
}

class FeatureDropDemoApp extends StatefulWidget {
  const FeatureDropDemoApp({super.key});

  @override
  State<FeatureDropDemoApp> createState() => _FeatureDropDemoAppState();
}

class _FeatureDropDemoAppState extends State<FeatureDropDemoApp>
    with TickerProviderStateMixin {
  ThemeMode _themeMode = ThemeMode.dark;
  final GlobalKey _themeToggleKey = GlobalKey();
  late AnimationController _revealController;
  Offset? _revealOrigin;
  bool _isRevealing = false;

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 720),
    );
  }

  @override
  void dispose() {
    _revealController.dispose();
    super.dispose();
  }

  Future<void> _handleThemeToggle() async {
    if (_isRevealing) return;

    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ??
        View.of(context).platformDispatcher.accessibilityFeatures
            .disableAnimations;

    if (reduceMotion) {
      setState(() {
        _themeMode =
            _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
      });
      return;
    }

    final box = _themeToggleKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) {
      setState(() {
        _themeMode =
            _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
      });
      return;
    }

    HapticFeedback.mediumImpact();
    final origin = box.localToGlobal(box.size.center(Offset.zero));

    setState(() {
      _revealOrigin = origin;
      _isRevealing = true;
    });

    await _revealController.forward(from: 0);

    if (!mounted) return;
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
      _isRevealing = false;
      _revealOrigin = null;
    });
    _revealController.reset();
  }

  @override
  Widget build(BuildContext context) {
    final nextIsDark = _themeMode == ThemeMode.light;

    return MaterialApp(
      title: 'Feature Drop',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      themeAnimationDuration: const Duration(milliseconds: 480),
      themeAnimationCurve: Curves.easeInOutCubic,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4F46E5)),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF070708),
        colorScheme: ColorScheme.fromSeed(
          brightness: Brightness.dark,
          seedColor: const Color(0xFF4F46E5),
        ),
      ),
      builder: (context, child) {
        return Stack(
          children: [
            ?child,
            if (_isRevealing && _revealOrigin != null)
              AnimatedBuilder(
                animation: _revealController,
                builder: (context, _) {
                  return _ThemeCircularReveal(
                    origin: _revealOrigin!,
                    progress: Curves.easeInOutCubic.transform(
                      _revealController.value,
                    ),
                    color: nextIsDark
                        ? const Color(0xFF070708)
                        : const Color(0xFFF8FAFC),
                  );
                },
              ),
          ],
        );
      },
      home: DemoDashboardPage(
        themeMode: _themeMode,
        themeToggleKey: _themeToggleKey,
        onToggleTheme: _handleThemeToggle,
      ),
    );
  }
}

class DemoDashboardPage extends StatefulWidget {
  const DemoDashboardPage({
    super.key,
    required this.themeMode,
    required this.themeToggleKey,
    required this.onToggleTheme,
  });

  final ThemeMode themeMode;
  final GlobalKey themeToggleKey;
  final Future<void> Function() onToggleTheme;

  @override
  State<DemoDashboardPage> createState() => _DemoDashboardPageState();
}

class _DemoDashboardPageState extends State<DemoDashboardPage>
    with SingleTickerProviderStateMixin {
  FeatureDropPresentation _presentation = FeatureDropPresentation.cardStack;
  late AnimationController _entrance;
  bool _entranceStarted = false;

  bool get _isDark => widget.themeMode == ThemeMode.dark;

  static const _modes = [
    (FeatureDropPresentation.cardStack, 'CardStack', Icons.layers_rounded),
    (FeatureDropPresentation.storyPager, 'Story', Icons.auto_stories_rounded),
    (FeatureDropPresentation.editorial, 'Editorial', Icons.menu_book_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_entranceStarted) {
      _entranceStarted = true;
      _playEntrance();
    }
  }

  @override
  void didUpdateWidget(covariant DemoDashboardPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.themeMode != widget.themeMode) {
      _playEntrance();
    }
  }

  void _playEntrance() {
    if (!mounted) return;

    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _entrance.value = 1;
      return;
    }

    _entrance.stop();
    _entrance.value = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _entrance.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  void _setPresentation(FeatureDropPresentation p) {
    setState(() => _presentation = p);
  }

  Future<void> _showOverlay() {
    final brightness = _isDark ? Brightness.dark : Brightness.light;
    return FeatureDrop.show(
      context,
      presentation: _presentation,
      config: FeatureDropDemoData.config,
      theme: FeatureDropTheme.material3(brightness: brightness),
      motion: FeatureDropMotion.cinematic,
      onFeatureTap: (index, feature) {
        debugPrint('Tapped feature $index: ${feature.title}');
      },
    );
  }

  Animation<double> _interval(double start, double end) {
    return CurvedAnimation(
      parent: _entrance,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
  }

  String get _ctaLabel => switch (_presentation) {
        FeatureDropPresentation.cardStack => 'See Feature Drop',
        FeatureDropPresentation.storyPager => 'See Story Pager',
        FeatureDropPresentation.editorial => 'See Editorial Mode',
      };

  @override
  Widget build(BuildContext context) {
    final theme = FeatureDropTheme.material3(
      brightness: _isDark ? Brightness.dark : Brightness.light,
    );

    return Scaffold(
      body: Stack(
        children: [
          _DashboardBackground(isDark: _isDark),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _AnimatedHeader(
                  anim: _interval(0, 0.28),
                  themeAnim: _interval(0.06, 0.32),
                  isDark: _isDark,
                  toggleKey: widget.themeToggleKey,
                  onToggleTheme: widget.onToggleTheme,
                ),
                const SizedBox(height: 8),
                _AnimatedModeRail(
                  animBase: _interval(0.18, 0.55),
                  modes: _modes,
                  selected: _presentation,
                  isDark: _isDark,
                  onSelect: _setPresentation,
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _SectionLabel(
                    anim: _interval(0.32, 0.48),
                    label: 'Latest updates',
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: _AnimatedFeatureGrid(
                    animBase: _interval(0.38, 0.92),
                    isDark: _isDark,
                    theme: theme,
                  ),
                ),
                _AnimatedCta(
                  anim: _interval(0.78, 1),
                  label: _ctaLabel,
                  onPressed: _showOverlay,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardBackground extends StatelessWidget {
  const _DashboardBackground({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  const Color(0xFF070708),
                  const Color(0xFF0F0F14),
                  const Color(0xFF12121A),
                ]
              : [
                  const Color(0xFFF8FAFC),
                  const Color(0xFFEEF2FF),
                  const Color(0xFFF8FAFC),
                ],
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 40,
            right: -40,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF6366F1)
                        .withValues(alpha: isDark ? 0.18 : 0.12),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedHeader extends StatelessWidget {
  const _AnimatedHeader({
    required this.anim,
    required this.themeAnim,
    required this.isDark,
    required this.toggleKey,
    required this.onToggleTheme,
  });

  final Animation<double> anim;
  final Animation<double> themeAnim;
  final bool isDark;
  final GlobalKey toggleKey;
  final Future<void> Function() onToggleTheme;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([anim, themeAnim]),
      builder: (context, _) {
        final t = anim.value;
        final iconT = themeAnim.value;

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
          child: Row(
            children: [
              Expanded(
                child: Transform.translate(
                  offset: Offset(lerpDouble(-36, 0, t)!, lerpDouble(14, 0, t)!),
                  child: Opacity(
                    opacity: t,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dashboard',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.6,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Premium feature drops, 2026 style',
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.55)
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Opacity(
                opacity: iconT,
                child: Transform.scale(
                  scale: lerpDouble(0.6, 1, iconT)!,
                  child: Transform.rotate(
                    angle: lerpDouble(-0.35, 0, iconT)!,
                    child: _PremiumThemeToggle(
                      key: toggleKey,
                      isDark: isDark,
                      onToggle: onToggleTheme,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AnimatedModeRail extends StatelessWidget {
  const _AnimatedModeRail({
    required this.animBase,
    required this.modes,
    required this.selected,
    required this.isDark,
    required this.onSelect,
  });

  final Animation<double> animBase;
  final List<(FeatureDropPresentation, String, IconData)> modes;
  final FeatureDropPresentation selected;
  final bool isDark;
  final ValueChanged<FeatureDropPresentation> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: AnimatedBuilder(
        animation: animBase,
        builder: (context, _) {
          return ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: modes.length,
            separatorBuilder: (context, index) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final (mode, label, icon) = modes[index];
              final isSelected = mode == selected;
              final start = index * 0.10;
              final chipT = Curves.easeOutCubic
                  .transform(((animBase.value - start) / 0.50).clamp(0.0, 1.0));
              final slideX = lerpDouble(56, 0, chipT)!;

              return Transform.translate(
                offset: Offset(slideX, 0),
                child: Opacity(
                  opacity: chipT,
                  child: GestureDetector(
                    onTap: () => onSelect(mode),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        gradient: isSelected
                            ? const LinearGradient(
                                colors: [
                                  Color(0xFF6366F1),
                                  Color(0xFF4F46E5),
                                ],
                              )
                            : null,
                        color: isSelected
                            ? null
                            : (isDark
                                ? Colors.white.withValues(alpha: 0.06)
                                : Colors.white.withValues(alpha: 0.75)),
                        border: Border.all(
                          color: isSelected
                              ? Colors.transparent
                              : Colors.white.withValues(
                                  alpha: isDark ? 0.10 : 0.55,
                                ),
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: const Color(0xFF4F46E5)
                                      .withValues(alpha: 0.35),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            icon,
                            size: 18,
                            color: isSelected
                                ? Colors.white
                                : (isDark
                                    ? Colors.white70
                                    : const Color(0xFF64748B)),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : (isDark
                                      ? Colors.white70
                                      : const Color(0xFF334155)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.anim, required this.label});

  final Animation<double> anim;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: anim,
      builder: (context, _) {
        return Opacity(
          opacity: anim.value,
          child: Transform.translate(
            offset: Offset(0, lerpDouble(10, 0, anim.value)!),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.55),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AnimatedFeatureGrid extends StatelessWidget {
  const _AnimatedFeatureGrid({
    required this.animBase,
    required this.isDark,
    required this.theme,
  });

  final Animation<double> animBase;
  final bool isDark;
  final FeatureDropTheme theme;

  @override
  Widget build(BuildContext context) {
    final features = FeatureDropDemoData.features;

    return AnimatedBuilder(
      animation: animBase,
      builder: (context, _) {
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.92,
          ),
          itemCount: features.length,
          itemBuilder: (context, index) {
            final feature = features[index];
            final accent = feature.accentColor ?? theme.accentForIndex(index);
            final start = index * 0.07;
            final cardT = ((animBase.value - start) / 0.60).clamp(0.0, 1.0);
            final eased = Curves.easeOutBack.transform(cardT);

            return Transform.translate(
              offset: Offset(0, lerpDouble(36, 0, eased)!),
              child: Transform.scale(
                scale: lerpDouble(0.82, 1, eased)!,
                child: Opacity(
                  opacity: cardT,
                  child: _FeatureGridCard(
                    feature: feature,
                    accent: accent,
                    isDark: isDark,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _FeatureGridCard extends StatelessWidget {
  const _FeatureGridCard({
    required this.feature,
    required this.accent,
    required this.isDark,
  });

  final FeatureDropFeatureItem feature;
  final Color accent;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: isDark
                ? const Color(0xFF141418).withValues(alpha: 0.72)
                : Colors.white.withValues(alpha: 0.82),
            border: Border.all(
              color: Colors.white.withValues(alpha: isDark ? 0.10 : 0.55),
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: isDark ? 0.08 : 0.06),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          accent.withValues(alpha: 0.30),
                          accent.withValues(alpha: 0.10),
                        ],
                      ),
                    ),
                    child: Icon(feature.icon, color: accent, size: 22),
                  ),
                  const Spacer(),
                  if (feature.badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        feature.badge!,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                    ),
                ],
              ),
              const Spacer(),
              Text(
                feature.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                feature.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.62)
                      : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedCta extends StatelessWidget {
  const _AnimatedCta({
    required this.anim,
    required this.label,
    required this.onPressed,
  });

  final Animation<double> anim;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: anim,
      builder: (context, _) {
        final t = Curves.easeOutCubic.transform(anim.value);
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + MediaQuery.paddingOf(context).bottom * 0.2),
          child: Transform.translate(
            offset: Offset(0, lerpDouble(32, 0, t)!),
            child: Opacity(
              opacity: t,
              child: SizedBox(
                height: 54,
                child: FilledButton(
                  onPressed: onPressed,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF4F46E5),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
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

class _PremiumThemeToggle extends StatefulWidget {
  const _PremiumThemeToggle({
    super.key,
    required this.isDark,
    required this.onToggle,
  });

  final bool isDark;
  final Future<void> Function() onToggle;

  @override
  State<_PremiumThemeToggle> createState() => _PremiumThemeToggleState();
}

class _PremiumThemeToggleState extends State<_PremiumThemeToggle>
    with SingleTickerProviderStateMixin {
  late AnimationController _tapController;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _tapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
  }

  @override
  void dispose() {
    _tapController.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    if (_tapController.isAnimating) return;
    _tapController.forward(from: 0);
    await widget.onToggle();
    if (mounted) _tapController.reset();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _tapController,
      builder: (context, child) {
        final spin = Curves.easeOutBack.transform(_tapController.value);
        final scale = (_pressed ? 0.90 : 1.0) * lerpDouble(1, 1.12, spin)!;

        return Transform.scale(
          scale: scale,
          child: Transform.rotate(
            angle: spin * math.pi * 0.85,
            child: child,
          ),
        );
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _handleTap,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutCubic,
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: widget.isDark
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF1E1B4B).withValues(alpha: 0.9),
                        const Color(0xFF312E81).withValues(alpha: 0.55),
                      ],
                    )
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withValues(alpha: 0.95),
                        const Color(0xFFEEF2FF).withValues(alpha: 0.9),
                      ],
                    ),
              border: Border.all(
                color: widget.isDark
                    ? const Color(0xFFFBBF24).withValues(alpha: 0.35)
                    : const Color(0xFF4F46E5).withValues(alpha: 0.25),
              ),
              boxShadow: [
                BoxShadow(
                  color: (widget.isDark
                          ? const Color(0xFFFBBF24)
                          : const Color(0xFF4F46E5))
                      .withValues(alpha: widget.isDark ? 0.28 : 0.22),
                  blurRadius: 18,
                  spreadRadius: -2,
                ),
              ],
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 420),
              switchInCurve: Curves.easeOutBack,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                return RotationTransition(
                  turns: Tween<double>(begin: 0.35, end: 1).animate(animation),
                  child: ScaleTransition(scale: animation, child: child),
                );
              },
              child: Icon(
                widget.isDark
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
                key: ValueKey(widget.isDark),
                color: widget.isDark
                    ? const Color(0xFFFBBF24)
                    : const Color(0xFF4F46E5),
                size: 22,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ThemeCircularReveal extends StatelessWidget {
  const _ThemeCircularReveal({
    required this.origin,
    required this.progress,
    required this.color,
  });

  final Offset origin;
  final double progress;
  final Color color;

  double _maxRadius(Size size) {
    final corners = [
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ];
    return corners.map((c) => (c - origin).distance).reduce(math.max);
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final radius = _maxRadius(size) * progress;

          return CustomPaint(
            size: size,
            painter: _CircleRevealPainter(
              center: origin,
              radius: radius,
              color: color,
            ),
          );
        },
      ),
    );
  }
}

class _CircleRevealPainter extends CustomPainter {
  _CircleRevealPainter({
    required this.center,
    required this.radius,
    required this.color,
  });

  final Offset center;
  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = color.withValues(alpha: 0.08 * (radius / size.shortestSide).clamp(0, 1)),
    );
    canvas.drawCircle(center, radius, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _CircleRevealPainter oldDelegate) {
    return oldDelegate.radius != radius || oldDelegate.color != color;
  }
}
