import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

import '../../core/responsive/breakpoints.dart';
import '../../core/widgets/pressable.dart';
import '../../repositories/onboarding_repository.dart';
import '../../routing/app_routes.dart';

/// A guided, swipeable onboarding experience with 3D highlights.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _index = 0;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await context.read<OnboardingRepository>().markSeen();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isTablet = Breakpoints.isTablet(context);
    final horizontal = isTablet ? 36.0 : 16.0;

    final pages = [
      _OnboardingPageData(
        title: 'Track daily habits',
        subtitle:
            'Log income and expenses in seconds. Keep it lightweight and consistent.',
        callout: 'Tip: swipe a transaction to delete. Tap to edit.',
        heroTag: 'onb_track',
        child: _Mock3DCard(
          accent: theme.colorScheme.primary,
          icon: Icons.receipt_long,
          title: 'Smart entries',
          description: 'Amount • Category • Note',
        ),
      ),
      _OnboardingPageData(
        title: 'See patterns clearly',
        subtitle:
            'Weekly trends and category breakdowns—designed for small screens.',
        callout: 'Insights update instantly as you add entries.',
        heroTag: 'onb_insights',
        child: _Mock3DCard(
          accent: const Color(0xFF10B981),
          icon: Icons.insights,
          title: 'Insights',
          description: 'Trend • Categories • Deltas',
        ),
      ),
      _OnboardingPageData(
        title: 'A guide that feels native',
        subtitle:
            'A short walkthrough with a preview video. Tap play to see the flow.',
        callout: 'Next → Next → Done. Your data stays on this device.',
        heroTag: 'onb_video',
        child: const _Video3DCard(),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(horizontal, 10, horizontal, 8),
              child: Row(
                children: [
                  Hero(
                    tag: 'minto_logo',
                    child: Container(
                      height: 44,
                      width: 44,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(
                          alpha: 0.12,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.savings,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Minto',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Spacer(),
                  TextButton(onPressed: _finish, child: const Text('Skip')),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) {
                  return AnimatedBuilder(
                    animation: _pageController,
                    builder: (context, child) {
                      var delta = 0.0;
                      if (_pageController.position.hasContentDimensions) {
                        delta = (_pageController.page ?? _index.toDouble()) - i;
                      }
                      delta = delta.clamp(-1.0, 1.0);
                      final rotation = -delta * 0.35;
                      final tilt = -delta * 0.12;
                      return Transform(
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.0015)
                          ..rotateY(rotation)
                          ..rotateX(tilt),
                        alignment: Alignment.center,
                        child: child,
                      );
                    },
                    child: _OnboardingPage(
                      data: pages[i],
                      padding: EdgeInsets.fromLTRB(
                        horizontal,
                        10,
                        horizontal,
                        20,
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(horizontal, 8, horizontal, 18),
              child: Row(
                children: [
                  _Dots(count: pages.length, index: _index),
                  const Spacer(),
                  Pressable(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () async {
                      if (_index < pages.length - 1) {
                        await _pageController.nextPage(
                          duration: const Duration(milliseconds: 320),
                          curve: Curves.easeOutCubic,
                        );
                      } else {
                        await _finish();
                      }
                    },
                    child: FilledButton.icon(
                      onPressed: null,
                      icon: Icon(
                        _index < pages.length - 1
                            ? Icons.arrow_forward
                            : Icons.check,
                      ),
                      label: Text(_index < pages.length - 1 ? 'Next' : 'Done'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.title,
    required this.subtitle,
    required this.callout,
    required this.child,
    required this.heroTag,
  });

  final String title;
  final String subtitle;
  final String callout;
  final Widget child;
  final String heroTag;
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.data, required this.padding});

  final _OnboardingPageData data;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          Text(
            data.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            data.subtitle,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 22),
          Expanded(
            child: Center(
              child: Hero(tag: data.heroTag, child: data.child),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: theme.colorScheme.primary.withValues(alpha: 0.20),
              ),
            ),
            child: Text(
              data.callout,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: List.generate(count, (i) {
        final selected = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.only(right: 8),
          height: 8,
          width: selected ? 22 : 8,
          decoration: BoxDecoration(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.primary.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(999),
          ),
        );
      }),
    );
  }
}

class _Mock3DCard extends StatelessWidget {
  const _Mock3DCard({
    required this.accent,
    required this.icon,
    required this.title,
    required this.description,
  });

  final Color accent;
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: AspectRatio(
        aspectRatio: 1.05,
        child: LayoutBuilder(
          builder: (context, c) {
            final w = c.maxWidth;
            final h = c.maxHeight;
            return Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      gradient: LinearGradient(
                        colors: [
                          accent.withValues(alpha: 0.80),
                          const Color(0xFF0B1020),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.18),
                          blurRadius: 26,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 18,
                  left: 18,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, color: Colors.white),
                        const SizedBox(width: 10),
                        Text(
                          title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 18,
                  right: 18,
                  bottom: 18,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                    ),
                    child: Text(
                      description,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: Colors.white70,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 10,
                  top: 10,
                  child: Transform(
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.002)
                      ..rotateZ(0.12)
                      ..rotateX(-0.08),
                    alignment: Alignment.center,
                    child: Container(
                      width: math.min(220, w * 0.44),
                      height: math.min(140, h * 0.30),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.16),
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

class _Video3DCard extends StatefulWidget {
  const _Video3DCard();

  @override
  State<_Video3DCard> createState() => _Video3DCardState();
}

class _Video3DCardState extends State<_Video3DCard> {
  bool _showOverlay = true;
  VideoPlayerController? _controller;
  bool _initializing = false;
  String? _error;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = _controller;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: AspectRatio(
        aspectRatio: 1.05,
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primary.withValues(alpha: 0.75),
                      const Color(0xFF0B1020),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: 26,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  color: Colors.black.withValues(alpha: 0.25),
                  child: _error != null
                      ? _VideoPlaceholder(
                          accent: theme.colorScheme.primary,
                          label: _error!,
                        )
                      : c == null
                      ? _VideoPlaceholder(
                          accent: theme.colorScheme.primary,
                          loading: _initializing,
                          onPlay: _initializing
                              ? null
                              : () async {
                                  setState(() {
                                    _initializing = true;
                                    _error = null;
                                  });
                                  try {
                                    final controller =
                                        VideoPlayerController.networkUrl(
                                          Uri.parse(
                                            'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
                                          ),
                                        );
                                    await controller.initialize();
                                    await controller.setLooping(true);
                                    setState(() {
                                      _controller = controller;
                                      _initializing = false;
                                      _showOverlay = false;
                                    });
                                    await controller.play();
                                  } catch (_) {
                                    setState(() {
                                      _error =
                                          'Video preview unavailable in this environment';
                                      _initializing = false;
                                    });
                                  }
                                },
                        )
                      : c.value.isInitialized
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            VideoPlayer(c),
                            Positioned.fill(
                              child: AnimatedOpacity(
                                opacity: _showOverlay ? 1 : 0,
                                duration: const Duration(milliseconds: 160),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.25),
                                  ),
                                ),
                              ),
                            ),
                            Center(
                              child: Pressable(
                                borderRadius: BorderRadius.circular(999),
                                onTap: () {
                                  setState(() => _showOverlay = false);
                                  if (c.value.isPlaying) {
                                    c.pause();
                                    setState(() => _showOverlay = true);
                                  } else {
                                    c.play();
                                  }
                                },
                                child: Container(
                                  height: 72,
                                  width: 72,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: Colors.white.withValues(
                                        alpha: 0.22,
                                      ),
                                    ),
                                  ),
                                  child: Icon(
                                    c.value.isPlaying
                                        ? Icons.pause
                                        : Icons.play_arrow,
                                    color: Colors.white,
                                    size: 36,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      : const Center(child: CircularProgressIndicator()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VideoPlaceholder extends StatelessWidget {
  const _VideoPlaceholder({
    required this.accent,
    this.onPlay,
    this.loading = false,
    this.label,
  });

  final Color accent;
  final VoidCallback? onPlay;
  final bool loading;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                accent.withValues(alpha: 0.40),
                Colors.black.withValues(alpha: 0.45),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        Center(
          child: Pressable(
            borderRadius: BorderRadius.circular(999),
            onTap: onPlay,
            child: Container(
              height: 72,
              width: 72,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
              ),
              child: loading
                  ? const Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.play_arrow, color: Colors.white, size: 36),
            ),
          ),
        ),
        if (label != null)
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.40),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                ),
                child: Text(
                  label!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white70,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
