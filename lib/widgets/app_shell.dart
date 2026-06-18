import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';

class AppShell extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  void _onTabTapped(final int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(final BuildContext context) {
    final int currentIndex = widget.navigationShell.currentIndex;
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      extendBody: true,
      body: widget.navigationShell,
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              height: 64,
              decoration: BoxDecoration(
                color: isDark
                    ? theme.colorScheme.surface.withOpacity(0.75)
                    : Colors.white.withOpacity(0.75),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withOpacity(0.1)
                      : theme.primaryColor.withOpacity(0.1),
                  width: 1,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withOpacity(isDark ? 0.4 : 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Stack(
                children: <Widget>[
                  // Sliding background bubble/indicator
                  AnimatedAlign(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOutCubic,
                    alignment: Alignment(
                      -1.0 + (currentIndex * (2.0 / 4.0)), // Maps 0..4 to -1.0..1.0
                      0.0,
                    ),
                    child: FractionallySizedBox(
                      widthFactor: 1 / 5,
                      child: Center(
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Navbar Items Row
                  Row(
                    children: List<Widget>.generate(5, (final int index) {
                      final bool isSelected = index == currentIndex;
                      IconData icon;
                      switch (index) {
                        case 0:
                          icon = isSelected ? FluentIcons.home_24_filled : FluentIcons.home_24_regular;
                          break;
                        case 1:
                          icon = isSelected ? FluentIcons.mic_24_filled : FluentIcons.mic_24_regular;
                          break;
                        case 2:
                          icon = isSelected ? FluentIcons.food_24_filled : FluentIcons.food_24_regular;
                          break;
                        case 3:
                          icon = isSelected ? FluentIcons.book_24_filled : FluentIcons.book_24_regular;
                          break;
                        case 4:
                          icon = isSelected ? FluentIcons.calendar_clock_24_filled : FluentIcons.calendar_clock_24_regular;
                          break;
                        default:
                          icon = isSelected ? FluentIcons.home_24_filled : FluentIcons.home_24_regular;
                      }

                      return Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _onTabTapped(index),
                          child: Center(
                            child: AnimatedScale(
                              duration: const Duration(milliseconds: 200),
                              scale: isSelected ? 1.15 : 1.0,
                              child: Icon(
                                icon,
                                size: 26,
                                color: isSelected
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurface.withOpacity(0.6),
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
      ),
    );
  }
}
