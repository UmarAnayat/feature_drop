import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/feature_drop_config.dart';
import '../motion/feature_drop_motion.dart';
import '../theme/feature_drop_theme.dart';
import '../widgets/feature_drop_feature_list.dart';
import '../widgets/feature_drop_stagger_controller.dart';

double _entranceT(
  double progress,
  double start,
  double end, {
  Curve curve = Curves.easeOutCubic,
}) {
  if (end <= start) return progress >= end ? 1.0 : 0.0;
  return curve.transform(((progress - start) / (end - start)).clamp(0.0, 1.0));
}

Widget _entranceSlideFade({
  required double t,
  required Widget child,
  Offset from = const Offset(0, 28),
  double scaleFrom = 1,
}) {
  final eased = Curves.easeOutBack.transform(t.clamp(0.0, 1.0));
  return Transform.translate(
    offset: Offset(
      lerpDouble(from.dx, 0, eased)!,
      lerpDouble(from.dy, 0, eased)!,
    ),
    child: Transform.scale(
      scale: lerpDouble(scaleFrom, 1, eased)!,
      child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
    ),
  );
}

Widget _storyIconEnter({required double t, required Widget child}) {
  final spin = Curves.easeOutCubic.transform(t.clamp(0.0, 1.0));
  final pop = Curves.easeOutBack.transform(t.clamp(0.0, 1.0));
  return Transform.rotate(
    angle: lerpDouble(-0.65, 0, spin)!,
    child: Transform.scale(
      scale: lerpDouble(0.2, 1, pop)!,
      child: Opacity(
        opacity: Curves.easeOut.transform(t.clamp(0.0, 1.0)),
        child: child,
      ),
    ),
  );
}

Widget _storyTitleEnter({required double t, required Widget child}) {
  final slide = Curves.easeOutCubic.transform(t.clamp(0.0, 1.0));
  return Transform.translate(
    offset: Offset(lerpDouble(-56, 0, slide)!, 0),
    child: Opacity(
      opacity: Curves.easeIn.transform(t.clamp(0.0, 1.0)),
      child: child,
    ),
  );
}

Widget _storyBadgeEnter({required double t, required Widget child}) {
  final pop = Curves.easeOutBack.transform(t.clamp(0.0, 1.0));
  return Transform.translate(
    offset: Offset(lerpDouble(40, 0, pop)!, lerpDouble(-20, 0, pop)!),
    child: Transform.scale(
      scale: lerpDouble(0.45, 1, pop)!,
      child: Opacity(
        opacity: Curves.easeOutQuart.transform(t.clamp(0.0, 1.0)),
        child: child,
      ),
    ),
  );
}

Widget _storyDescriptionEnter({required double t, required Widget child}) {
  final rise = Curves.easeOutQuart.transform(t.clamp(0.0, 1.0));
  return Transform.translate(
    offset: Offset(0, lerpDouble(38, 0, rise)!),
    child: Opacity(
      opacity: Curves.easeInOut.transform(t.clamp(0.0, 1.0)),
      child: Transform.scale(
        scale: lerpDouble(0.96, 1, rise)!,
        alignment: Alignment.topCenter,
        child: child,
      ),
    ),
  );
}

class FeatureDropOverlay extends StatefulWidget {
  const FeatureDropOverlay({
    super.key,
    required this.config,
    required this.theme,
    required this.presentation,
    required this.motion,
    this.onFeatureTap,
  });

  final FeatureDropConfig config;
  final FeatureDropTheme theme;
  final FeatureDropPresentation presentation;
  final FeatureDropMotion motion;
  final void Function(int index, FeatureDropFeatureItem feature)? onFeatureTap;

  @override
  State<FeatureDropOverlay> createState() => _FeatureDropOverlayState();
}

class _FeatureDropOverlayState extends State<FeatureDropOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _overlayController;
  late final AnimationController _contentController;
  late FeatureDropStaggerController _rowController;
  bool _closing = false;
  bool _entranceStarted = false;

  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
    _overlayController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _rowController = FeatureDropStaggerController(
      vsync: this,
      itemCount: widget.config.features.length,
      reduceMotion: true,
      motion: widget.motion,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_entranceStarted) return;
    _entranceStarted = true;

    final reduced = _reduceMotion;
    _overlayController.value = reduced ? 1 : 0;
    _contentController.value = reduced ? 1 : 0;

    _rowController.dispose();
    _rowController = FeatureDropStaggerController(
      vsync: this,
      itemCount: widget.config.features.length,
      reduceMotion: reduced ||
          widget.config.animation == FeatureDropListAnimation.none,
      motion: widget.motion,
    );

    if (reduced) {
      _rowController.init();
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _overlayController.forward(from: 0);
      _contentController.forward(from: 0);
      _rowController.init();
    });
  }

  @override
  void dispose() {
    _overlayController.dispose();
    _contentController.dispose();
    _rowController.dispose();
    super.dispose();
  }

  Future<void> _close() async {
    if (_closing) return;
    _closing = true;
    if (!_reduceMotion && widget.presentation == FeatureDropPresentation.cardStack) {
      await _rowController.playExit();
    }
    if (!_reduceMotion) {
      await Future.wait([
        _contentController.reverse(),
        _overlayController.reverse(),
      ]);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _close,
      child: Material(
        color: Colors.transparent,
        child: AnimatedBuilder(
          animation: Listenable.merge([_overlayController, _contentController]),
          builder: (context, _) {
            final t = _overlayController.value;
            final contentT = _contentController.value;
            final backdropT = Curves.easeOut.transform(t);
            final cardT = Curves.easeOutBack.transform(t.clamp(0, 1));
            final slideY = lerpDouble(40, 0, cardT)!;

            return Stack(
              children: [
                Positioned.fill(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: widget.motion.backdropBlur * backdropT,
                      sigmaY: widget.motion.backdropBlur * backdropT,
                    ),
                    child: Container(
                      color: Colors.black.withValues(
                        alpha: widget.motion.backdropDimOpacity * backdropT,
                      ),
                    ),
                  ),
                ),
                Center(
                  child: SafeArea(
                    minimum: const EdgeInsets.all(8),
                    child: GestureDetector(
                      onTap: () {},
                      child: Transform.translate(
                        offset: Offset(0, slideY),
                        child: Transform.scale(
                          scale: lerpDouble(widget.motion.cardStartScale, 1, cardT)!,
                          child: Opacity(
                            opacity: t,
                            child: _OverlayCard(
                              overlayProgress: t,
                              contentProgress: contentT,
                              config: widget.config,
                              theme: widget.theme,
                              presentation: widget.presentation,
                              motion: widget.motion,
                              rowController: _rowController,
                              onFeatureTap: widget.onFeatureTap,
                              onClose: _close,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _OverlayCard extends StatelessWidget {
  const _OverlayCard({
    required this.overlayProgress,
    required this.contentProgress,
    required this.config,
    required this.theme,
    required this.presentation,
    required this.motion,
    required this.rowController,
    required this.onFeatureTap,
    required this.onClose,
  });

  final double overlayProgress;
  final double contentProgress;
  final FeatureDropConfig config;
  final FeatureDropTheme theme;
  final FeatureDropPresentation presentation;
  final FeatureDropMotion motion;
  final FeatureDropStaggerController rowController;
  final void Function(int index, FeatureDropFeatureItem feature)? onFeatureTap;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final isDark = theme.isDark;
    final safePadding = MediaQuery.viewPaddingOf(context);
    final topMargin = safePadding.top + 12;
    final bottomMargin = safePadding.bottom + 12;
    return Container(
      margin: EdgeInsets.fromLTRB(24, topMargin, 24, bottomMargin),
      constraints: const BoxConstraints(maxWidth: 560, maxHeight: 820),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        color: isDark
            ? const Color(0xFF141418).withValues(alpha: 0.92)
            : Colors.white.withValues(alpha: 0.90),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.18),
            blurRadius: 48,
            offset: const Offset(0, 24),
          ),
          BoxShadow(
            color: theme.primary.withValues(alpha: 0.14),
            blurRadius: 24,
            spreadRadius: -2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: switch (presentation) {
              FeatureDropPresentation.cardStack => _CardStackBody(
                  contentProgress: contentProgress,
                  config: config,
                  theme: theme,
                  motion: motion,
                  rowController: rowController,
                  onFeatureTap: onFeatureTap,
                  onClose: onClose,
                ),
              FeatureDropPresentation.storyPager => _StoryPagerBody(
                  contentProgress: contentProgress,
                  config: config,
                  theme: theme,
                  motion: motion,
                  onClose: onClose,
                ),
              FeatureDropPresentation.editorial => _EditorialBody(
                  contentProgress: contentProgress,
                  config: config,
                  theme: theme,
                  onClose: onClose,
                ),
            },
          ),
        ),
      ),
    );
  }
}

class _CardStackBody extends StatelessWidget {
  const _CardStackBody({
    required this.contentProgress,
    required this.config,
    required this.theme,
    required this.motion,
    required this.rowController,
    required this.onFeatureTap,
    required this.onClose,
  });

  final double contentProgress;
  final FeatureDropConfig config;
  final FeatureDropTheme theme;
  final FeatureDropMotion motion;
  final FeatureDropStaggerController rowController;
  final void Function(int index, FeatureDropFeatureItem feature)? onFeatureTap;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final topT = _entranceT(contentProgress, 0, 0.14);
    final headerT = _entranceT(contentProgress, 0.10, 0.32);
    final ctaT = _entranceT(contentProgress, 0.78, 1.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _entranceSlideFade(
          t: topT,
          from: const Offset(-24, -14),
          child: Row(
            children: [
              _VersionPill(version: config.version, theme: theme),
              const Spacer(),
              IconButton(
                onPressed: onClose,
                tooltip: config.dismissLabel,
                icon: Icon(Icons.close_rounded, color: theme.textSecondary),
              ),
            ],
          ),
        ),
        _entranceSlideFade(
          t: headerT,
          from: const Offset(0, 32),
          scaleFrom: 0.96,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                config.title,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.4,
                  color: theme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                config.subtitle,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: theme.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        FeatureDropFeatureList(
          features: config.features,
          theme: theme,
          controller: rowController,
          motion: motion,
          isExiting: rowController.isExiting,
          onFeatureTap: onFeatureTap,
        ),
        const SizedBox(height: 16),
        _entranceSlideFade(
          t: ctaT,
          from: const Offset(0, 36),
          scaleFrom: 0.94,
          child: SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: onClose,
              style: FilledButton.styleFrom(
                backgroundColor: theme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: Text(
                config.continueLabel,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StoryPagerBody extends StatefulWidget {
  const _StoryPagerBody({
    required this.contentProgress,
    required this.config,
    required this.theme,
    required this.motion,
    required this.onClose,
  });

  final double contentProgress;
  final FeatureDropConfig config;
  final FeatureDropTheme theme;
  final FeatureDropMotion motion;
  final VoidCallback onClose;

  @override
  State<_StoryPagerBody> createState() => _StoryPagerBodyState();
}

class _StoryPagerBodyState extends State<_StoryPagerBody>
    with SingleTickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _pageEnterController;
  int _currentPage = 0;
  int _enterForPage = 0;

  List<FeatureDropFeatureItem> get _features => widget.config.features;

  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _pageEnterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _pageController.addListener(_handlePageScroll);
  }

  @override
  void dispose() {
    _pageController.removeListener(_handlePageScroll);
    _pageController.dispose();
    _pageEnterController.dispose();
    super.dispose();
  }

  double _pageFraction() {
    if (!_pageController.hasClients) return _currentPage.toDouble();
    final page = _pageController.page;
    if (page != null) return page;
    final position = _pageController.position;
    if (position.hasPixels && position.hasContentDimensions) {
      return position.pixels / position.viewportDimension;
    }
    return _currentPage.toDouble();
  }

  void _startEnterForPage(int index) {
    if (index < 0 || index >= _features.length) return;
    if (_reduceMotion) {
      _enterForPage = index;
      _pageEnterController.value = 1;
      return;
    }
    if (_enterForPage == index &&
        (_pageEnterController.isAnimating || _pageEnterController.value >= 1)) {
      return;
    }
    _enterForPage = index;
    _pageEnterController.forward(from: 0);
  }

  void _handlePageScroll() {
    if (!mounted || _reduceMotion) return;

    final page = _pageFraction();
    final floor = page.floor();
    final ceil = page.ceil();
    if (floor == ceil) return;

    final toward = page - floor >= 0.5 ? ceil : floor;
    if ((page - floor).abs() > 0.06) {
      _startEnterForPage(toward);
    }
  }

  void _onPageChanged(int index) {
    if (index != _currentPage) {
      HapticFeedback.selectionClick();
      _startEnterForPage(index);
    }
    setState(() => _currentPage = index);
  }

  Future<void> _next() async {
    if (_currentPage >= _features.length - 1) {
      widget.onClose();
      return;
    }

    final next = _currentPage + 1;

    if (_reduceMotion) {
      _pageController.jumpToPage(next);
      return;
    }

    _startEnterForPage(next);
    HapticFeedback.lightImpact();
    await _pageController.nextPage(
      duration: const Duration(milliseconds: 480),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cp = widget.contentProgress;
    final topT = _entranceT(cp, 0, 0.12);
    final dotsT = _entranceT(cp, 0.56, 0.74);
    final ctaT = _entranceT(cp, 0.78, 1.0);
    final isLastPage = _currentPage == _features.length - 1;

    return Column(
      children: [
        _entranceSlideFade(
          t: topT,
          from: const Offset(0, -16),
          child: Row(
            children: [
              _VersionPill(version: widget.config.version, theme: widget.theme),
              const Spacer(),
              IconButton(
                onPressed: widget.onClose,
                icon: Icon(Icons.close_rounded, color: widget.theme.textSecondary),
              ),
            ],
          ),
        ),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            physics: const BouncingScrollPhysics(),
            itemCount: _features.length,
            onPageChanged: _onPageChanged,
            itemBuilder: (context, index) {
              final item = _features[index];
              final accent = item.accentColor ?? widget.theme.accentForIndex(index);

              return AnimatedBuilder(
                animation: Listenable.merge([
                  _pageController,
                  _pageEnterController,
                ]),
                builder: (context, _) {
                  final page = _pageFraction();
                  final pageDelta = index - page;

                  return _StoryPageContent(
                    pageIndex: index,
                    enterForPage: _enterForPage,
                    pageEnterProgress: _pageEnterController.value,
                    pageDelta: pageDelta,
                    openProgress: cp,
                    item: item,
                    accent: accent,
                    theme: widget.theme,
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        _entranceSlideFade(
          t: dotsT,
          from: const Offset(0, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_features.length, (index) {
              final active = index == _currentPage;
              final dotStart = 0.56 + index * 0.04;
              final dotT = _entranceT(cp, dotStart, dotStart + 0.12);
              return _entranceSlideFade(
                t: dotT,
                from: Offset(lerpDouble(18, 0, dotT)!, 0),
                scaleFrom: 0.6,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: active ? 22 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: active
                        ? widget.theme.primary
                        : widget.theme.textSecondary.withValues(alpha: 0.35),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 16),
        _entranceSlideFade(
          t: ctaT,
          from: const Offset(0, 36),
          scaleFrom: 0.94,
          child: SizedBox(
            height: 54,
            width: double.infinity,
            child: FilledButton(
              onPressed: _next,
              style: FilledButton.styleFrom(
                backgroundColor: widget.theme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutBack,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.35),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: Text(
                  isLastPage ? 'Done' : 'Next',
                  key: ValueKey(isLastPage),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StoryPageContent extends StatelessWidget {
  const _StoryPageContent({
    required this.pageIndex,
    required this.enterForPage,
    required this.pageEnterProgress,
    required this.pageDelta,
    required this.openProgress,
    required this.item,
    required this.accent,
    required this.theme,
  });

  final int pageIndex;
  final int enterForPage;
  final double pageEnterProgress;
  final double pageDelta;
  final double openProgress;
  final FeatureDropFeatureItem item;
  final Color accent;
  final FeatureDropTheme theme;

  double get _enterBase {
    if (pageIndex == 0 && openProgress < 1.0) {
      return openProgress;
    }
    if (pageDelta.abs() < 0.01) {
      return 1.0;
    }
    if (pageIndex == enterForPage) {
      return pageEnterProgress.clamp(0.0, 1.0);
    }
    return 0.0;
  }

  double _layerT(double delay, {Curve stagedCurve = Curves.linear}) {
    final base = _enterBase;
    if (base <= 0) return 0;

    final staged = delay >= 0.95
        ? base
        : ((base - delay) / (1 - delay)).clamp(0.0, 1.0);
    return stagedCurve.transform(staged).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final parallaxX = pageDelta * 56;
    final parallaxY = pageDelta.abs() * 18;
    final pageFade = (1 - pageDelta.abs() * 0.4).clamp(0.0, 1.0);
    final tilt = pageDelta * 0.05;

    final iconT = _layerT(0, stagedCurve: Curves.easeOutBack);
    final titleT = _layerT(0.14, stagedCurve: Curves.easeOutCubic);
    final badgeT = _layerT(0.24, stagedCurve: Curves.elasticOut);
    final descT = _layerT(0.34, stagedCurve: Curves.easeOutQuart);

    return Transform.translate(
      offset: Offset(parallaxX, parallaxY),
      child: Transform.rotate(
        angle: tilt,
        child: Opacity(
          opacity: pageFade,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _storyIconEnter(
                t: iconT,
                child: Container(
                  width: 86,
                  height: 86,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: LinearGradient(
                      colors: [
                        accent.withValues(alpha: 0.35),
                        accent.withValues(alpha: 0.12),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.26),
                        blurRadius: 24,
                        spreadRadius: -2,
                      ),
                    ],
                  ),
                  child: Icon(item.icon, size: 34, color: accent),
                ),
              ),
              const SizedBox(height: 24),
              _storyTitleEnter(
                t: titleT,
                child: Text(
                  item.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: theme.textPrimary,
                  ),
                ),
              ),
              if (item.badge != null) ...[
                const SizedBox(height: 10),
                _storyBadgeEnter(
                  t: badgeT,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.20),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      item.badge!,
                      style: TextStyle(
                        color: accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              _storyDescriptionEnter(
                t: descT,
                child: Text(
                  item.description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.55,
                    color: theme.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditorialBody extends StatelessWidget {
  const _EditorialBody({
    required this.contentProgress,
    required this.config,
    required this.theme,
    required this.onClose,
  });

  final double contentProgress;
  final FeatureDropConfig config;
  final FeatureDropTheme theme;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final topT = _entranceT(contentProgress, 0, 0.12);
    final headerT = _entranceT(contentProgress, 0.08, 0.26);
    final ctaT = _entranceT(contentProgress, 0.82, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _entranceSlideFade(
          t: topT,
          from: const Offset(-20, -12),
          child: Row(
            children: [
              _VersionPill(version: config.version, theme: theme),
              const Spacer(),
              IconButton(
                onPressed: onClose,
                icon: Icon(Icons.close_rounded, color: theme.textSecondary),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            physics: const BouncingScrollPhysics(),
            itemCount: config.features.length + 1,
            separatorBuilder: (context, index) => Divider(
              color: theme.textSecondary.withValues(alpha: 0.18),
              height: 28,
            ),
            itemBuilder: (context, index) {
              if (index == 0) {
                return _entranceSlideFade(
                  t: headerT,
                  from: const Offset(0, 32),
                  scaleFrom: 0.96,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "What's new in ${config.version}",
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.6,
                          color: theme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        config.subtitle,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.55,
                          color: theme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                  ),
                );
              }

              final feature = config.features[index - 1];
              final accent = feature.accentColor ?? theme.accentForIndex(index - 1);
              final rowIndex = index - 1;
              final start = 0.18 + rowIndex * 0.07;
              final rowT = _entranceT(contentProgress, start, start + 0.14);

              return _entranceSlideFade(
                t: rowT,
                from: Offset(36, lerpDouble(24, 8, rowT)!),
                scaleFrom: 0.90,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          colors: [
                            accent.withValues(alpha: 0.30),
                            accent.withValues(alpha: 0.12),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Icon(feature.icon, color: accent, size: 26),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  feature.title,
                                  style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w600,
                                    color: theme.textPrimary,
                                  ),
                                ),
                              ),
                              if (feature.badge != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.20),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    feature.badge!,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: accent,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            feature.description,
                            style: TextStyle(
                              fontSize: 15,
                              height: 1.5,
                              color: theme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        _entranceSlideFade(
          t: ctaT,
          from: const Offset(0, 36),
          scaleFrom: 0.94,
          child: SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: onClose,
              style: FilledButton.styleFrom(
                backgroundColor: theme.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
              ),
              child: Text(
                config.continueLabel,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _VersionPill extends StatelessWidget {
  const _VersionPill({required this.version, required this.theme});

  final String version;
  final FeatureDropTheme theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: theme.primary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        'v$version Feature Drop',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: theme.primary,
        ),
      ),
    );
  }
}
