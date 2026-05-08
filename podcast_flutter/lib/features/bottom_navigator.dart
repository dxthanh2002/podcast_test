import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:podcast_flutter/features/explore/explore_screen.dart';
import 'package:podcast_flutter/features/my_library/my_library_screen.dart';
import 'package:podcast_flutter/features/setting/setting_screen.dart';

import 'podcast_player/mini_player_bar.dart';
import 'search/search_screen.dart';
import '../widgets/floating_bubble.dart';

// ── Data ──────────────────────────────────────────────────────────────────────

class _NavItemData {
  final IconData icon;
  final IconData activeIcon;

  const _NavItemData({required this.icon, required this.activeIcon});
}

const _kItems = [
  _NavItemData(icon: Icons.explore_outlined, activeIcon: Icons.explore),
  _NavItemData(icon: Icons.search_outlined, activeIcon: Icons.search),
  _NavItemData(
    icon: Icons.library_music_outlined,
    activeIcon: Icons.library_music,
  ),
  _NavItemData(icon: Icons.settings_outlined, activeIcon: Icons.settings),
];

const _kTabCount = 4;

// ── Root Navigator ────────────────────────────────────────────────────────────

class BottomNavigator extends StatefulWidget {
  const BottomNavigator({super.key});

  @override
  State<BottomNavigator> createState() => _BottomNavigatorState();
}

class _BottomNavigatorState extends State<BottomNavigator>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;

  /// Fractional tab position driving the liquid pill.
  /// 0.0 / 1.0 / 2.0 = snapped; values in-between = mid-transition.
  double _liquidPos = 0.0;

  late AnimationController _snapController;
  late Animation<double> _snapAnim;

  static const _screens = [
    ExploreScreen(),
    SearchScreen(),
    MyLibraryScreen(),
    SettingScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
  }

  @override
  void dispose() {
    _snapController.dispose();
    super.dispose();
  }

  // ── Snap ───────────────────────────────────────────────────────────────────

  void _snapToIndex(int index) {
    _snapController.stop();
    final start = _liquidPos;
    final end = index.toDouble();
    _snapAnim = Tween<double>(begin: start, end: end).animate(
      CurvedAnimation(parent: _snapController, curve: Curves.elasticOut),
    )..addListener(() => setState(() => _liquidPos = _snapAnim.value));
    setState(() => _currentIndex = index);
    _snapController.forward(from: 0);
  }

  void _onNavDrag(double pos) =>
      setState(() => _liquidPos = pos.clamp(0.0, (_kTabCount - 1).toDouble()));

  void _onNavDragEnd(double velocityX) {
    int target;
    if (velocityX < -400 && _currentIndex < _kTabCount - 1) {
      target = _currentIndex + 1;
    } else if (velocityX > 400 && _currentIndex > 0) {
      target = _currentIndex - 1;
    } else {
      target = _liquidPos.round().clamp(0, _kTabCount - 1);
    }
    _snapToIndex(target);
  }

  // ── Body swipe ─────────────────────────────────────────────────────────────

  void _onBodyDragEnd(DragEndDetails d) {
    final v = d.primaryVelocity ?? 0;
    if (v < -600 && _currentIndex < _kTabCount - 1) {
      _snapToIndex(_currentIndex + 1);
    } else if (v > 600 && _currentIndex > 0) {
      _snapToIndex(_currentIndex - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final overlayStyle = isDark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        extendBody: true,
        body: Stack(
          children: [
            GestureDetector(
              onHorizontalDragEnd: _onBodyDragEnd,
              behavior: HitTestBehavior.translucent,
              child: IndexedStack(index: _currentIndex, children: _screens),
            ),
            const FloatingBubble(),
          ],
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MiniPlayerBar(),
            _LiquidNavBar(
              liquidPos: _liquidPos,
              onTap: _snapToIndex,
              onDrag: _onNavDrag,
              onDragEnd: _onNavDragEnd,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Liquid Nav Bar ────────────────────────────────────────────────────────────

class _LiquidNavBar extends StatelessWidget {
  final double liquidPos;
  final ValueChanged<int> onTap;
  final ValueChanged<double> onDrag;
  final ValueChanged<double> onDragEnd;

  const _LiquidNavBar({
    required this.liquidPos,
    required this.onTap,
    required this.onDrag,
    required this.onDragEnd,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, bottomPadding + 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final barWidth = constraints.maxWidth;
          final tabWidth = barWidth / _kTabCount;

          // Pill geometry
          final fromTab = liquidPos.floor().clamp(0, _kTabCount - 1);
          final toTab = liquidPos.ceil().clamp(0, _kTabCount - 1);
          final frac = liquidPos - liquidPos.floor();

          final fromCenter = tabWidth * fromTab + tabWidth / 2;
          final toCenter = tabWidth * toTab + tabWidth / 2;
          final pillCenter = lerpDouble(fromCenter, toCenter, frac)!;

          // Liquid stretch: pill widens mid-transition via sin-curve peak
          const minPill = 52.0;
          const maxPill = 84.0;
          final stretch = math.sin(frac * math.pi);
          final pillWidth = minPill + (maxPill - minPill) * stretch;

          return GestureDetector(
            onHorizontalDragUpdate: (d) {
              final pos = (d.localPosition.dx / barWidth * _kTabCount).clamp(
                0.0,
                (_kTabCount - 0.001).toDouble(),
              );
              onDrag(pos);
            },
            onHorizontalDragEnd: (d) => onDragEnd(d.primaryVelocity ?? 0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B).withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: const Color(0xFF334155).withValues(alpha: 0.6),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.35),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      // ── Liquid pill ─────────────────────────────────────
                      Positioned(
                        left: pillCenter - pillWidth / 2,
                        top: 8,
                        bottom: 8,
                        width: pillWidth,
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF3B82F6).withValues(alpha: 0.20),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFF3B82F6,
                                ).withValues(alpha: 0.22 * (1 - stretch)),
                                blurRadius: 12,
                                spreadRadius: -2,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // ── Icons ───────────────────────────────────────────
                      Row(
                        children: List.generate(_kTabCount, (i) {
                          final proximity =
                              1.0 - (liquidPos - i).abs().clamp(0.0, 1.0);
                          final color = Color.lerp(
                            const Color(0xFF64748B),
                            const Color(0xFF3B82F6),
                            proximity,
                          )!;

                          return Expanded(
                            child: GestureDetector(
                              onTap: () => onTap(i),
                              behavior: HitTestBehavior.opaque,
                              child: SizedBox(
                                height: 60,
                                child: Center(
                                  child: Icon(
                                    proximity > 0.5
                                        ? _kItems[i].activeIcon
                                        : _kItems[i].icon,
                                    color: color,
                                    size: 26,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
