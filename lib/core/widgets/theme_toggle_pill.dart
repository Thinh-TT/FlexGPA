import 'dart:async';

import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/theme/theme_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// One-tap Light/Dark switcher placed in screen headers.
/// Defaults to [compact] circular icon button (`36x36`) to keep headers uncluttered,
/// while still supporting the expanded pill mode when [compact] is `false`.
class ThemeTogglePill extends ConsumerWidget {
  const ThemeTogglePill({super.key, this.compact = true});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(themeModeProvider);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;
    final Brightness brightness = theme.brightness;
    final bool isDark = brightness == Brightness.dark;

    final String semanticsLabel = isDark
        ? 'Đang bật chế độ tối. Chạm để chuyển sang chế độ sáng'
        : 'Đang bật chế độ sáng. Chạm để chuyển sang chế độ tối';

    void handleTap() {
      HapticFeedback.selectionClick();
      unawaited(
        ref.read(themeModeProvider.notifier).toggleLightDark(brightness),
      );
    }

    if (compact) {
      return Semantics(
        button: true,
        label: semanticsLabel,
        child: Tooltip(
          message: isDark ? 'Chuyển sang giao diện Sáng' : 'Chuyển sang giao diện Tối',
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: handleTap,
              borderRadius: BorderRadius.circular(AppConstants.radiusFull),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: flex.subtleSurface,
                  shape: BoxShape.circle,
                  border: Border.all(color: flex.cardBorder, width: 1),
                ),
                alignment: Alignment.center,
                child: Icon(
                  isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  size: 18,
                  color: isDark ? const Color(0xFFFBBF24) : scheme.primary,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Semantics(
      button: true,
      label: semanticsLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: handleTap,
          borderRadius: BorderRadius.circular(AppConstants.radiusFull),
          child: Container(
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: flex.subtleSurface,
              borderRadius: BorderRadius.circular(AppConstants.radiusFull),
              border: Border.all(color: flex.cardBorder, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SegmentChip(
                  isActive: !isDark,
                  emoji: '☀️',
                  label: !isDark ? 'Sáng' : null,
                  activeBg: flex.cardSurface,
                  activeTextColor: scheme.primary,
                  inactiveTextColor: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 2),
                _SegmentChip(
                  isActive: isDark,
                  emoji: '🌙',
                  label: isDark ? 'Tối' : null,
                  activeBg: scheme.surfaceContainerHigh,
                  activeTextColor: scheme.primary,
                  inactiveTextColor: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SegmentChip extends StatelessWidget {
  const _SegmentChip({
    required this.isActive,
    required this.emoji,
    required this.label,
    required this.activeBg,
    required this.activeTextColor,
    required this.inactiveTextColor,
  });

  final bool isActive;
  final String emoji;
  final String? label;
  final Color activeBg;
  final Color activeTextColor;
  final Color inactiveTextColor;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.symmetric(horizontal: isActive ? 10 : 8, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? activeBg : Colors.transparent,
        borderRadius: BorderRadius.circular(AppConstants.radiusFull),
        boxShadow: isActive
            ? const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 4,
                  offset: Offset(0, 1),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 12)),
          if (label != null) ...[
            const SizedBox(width: 4),
            Text(
              label!,
              style: TextStyle(
                fontFamily: AppConstants.fontFamily,
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? activeTextColor : inactiveTextColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
