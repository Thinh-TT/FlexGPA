import 'dart:async';

import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/theme/theme_provider.dart';
import 'package:flexgpa/core/widgets/flex_card.dart';
import 'package:flexgpa/core/widgets/grade_badge.dart';
import 'package:flexgpa/data/preferences/app_settings_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Card managing App UI Theme Mode (Light / Cyber Neon Dark / System)
/// and default component grading weight ratio (e.g., 50/50, 40/60).
class ThemeAndWeightCard extends ConsumerWidget {
  const ThemeAndWeightCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;
    final ThemeMode currentThemeMode = ref.watch(themeModeProvider);
    final GradingSettings settings = ref.watch(gradingSettingsProvider);

    return FlexCard(
      padding: const EdgeInsets.all(AppConstants.spaceMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Theme Mode Header & Segmented Switcher
          Row(
            children: [
              Icon(Icons.palette_outlined, size: 20, color: scheme.primary),
              const SizedBox(width: AppConstants.spaceSm),
              Expanded(
                child: Text(
                  'GIAO DIỆN ỨNG DỤNG',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spaceSm),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: flex.subtleSurface,
              borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
              border: Border.all(color: flex.cardBorder),
            ),
            child: Row(
              children: [
                _ThemeSegmentButton(
                  label: 'Sáng',
                  emoji: '☀️',
                  isSelected: currentThemeMode == ThemeMode.light,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    ref
                        .read(themeModeProvider.notifier)
                        .setThemeMode(ThemeMode.light);
                  },
                ),
                _ThemeSegmentButton(
                  label: 'Tối',
                  emoji: '🌙',
                  isSelected: currentThemeMode == ThemeMode.dark,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    ref
                        .read(themeModeProvider.notifier)
                        .setThemeMode(ThemeMode.dark);
                  },
                ),
                _ThemeSegmentButton(
                  label: 'Hệ thống',
                  emoji: '📱',
                  isSelected: currentThemeMode == ThemeMode.system,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    ref
                        .read(themeModeProvider.notifier)
                        .setThemeMode(ThemeMode.system);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spaceMd),

          // 2. Component Weight Ratio Callout
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: flex.subtleSurface,
              borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
              border: Border.all(color: flex.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text('⚖️', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        settings.defaultProcessWeight != null
                            ? 'Tỷ lệ điểm thành phần mặc định'
                            : 'Tỷ lệ điểm thành phần',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (settings.defaultProcessWeight != null)
                      GradeBadge(
                        label:
                            '${(settings.defaultProcessWeight! * 100).round()}/${((1 - settings.defaultProcessWeight!) * 100).round()}',
                        tone: GradeBadgeTone.safe,
                        compact: true,
                      )
                    else
                      const GradeBadge(
                        label: 'Chưa chọn',
                        tone: GradeBadgeTone.neutral,
                        compact: true,
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  settings.defaultProcessWeight != null
                      ? '${(settings.defaultProcessWeight! * 100).round()}% Quá trình - ${((1 - settings.defaultProcessWeight!) * 100).round()}% Cuối kỳ. Tự động áp dụng cho môn học mới ở Tab 2.'
                      : 'Chưa chọn tỷ lệ thành phần mặc định — Hãy chọn nhanh bên dưới hoặc chọn trường ở phần Thang điểm.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),

                // Quick Ratio Chips & Custom Button
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _RatioChip(
                      label: '50/50',
                      isSelected: settings.defaultProcessWeight != null &&
                          (settings.defaultProcessWeight! - 0.5).abs() < 0.01,
                      onTap: () => _updateRatio(ref, 0.50),
                    ),
                    _RatioChip(
                      label: '40/60',
                      isSelected: settings.defaultProcessWeight != null &&
                          (settings.defaultProcessWeight! - 0.4).abs() < 0.01,
                      onTap: () => _updateRatio(ref, 0.40),
                    ),
                    _RatioChip(
                      label: '30/70',
                      isSelected: settings.defaultProcessWeight != null &&
                          (settings.defaultProcessWeight! - 0.3).abs() < 0.01,
                      onTap: () => _updateRatio(ref, 0.30),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.tune_rounded, size: 14),
                      label: const Text('Tùy chỉnh %'),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _showCustomWeightDialog(
                        context,
                        ref,
                        settings.defaultProcessWeight ?? 0.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _updateRatio(WidgetRef ref, double processWeight) {
    HapticFeedback.selectionClick();
    ref
        .read(gradingSettingsProvider.notifier)
        .setDefaultProcessWeight(processWeight);
  }

  Future<void> _showCustomWeightDialog(
    BuildContext context,
    WidgetRef ref,
    double currentWeight,
  ) async {
    final TextEditingController controller = TextEditingController(
      text: (currentWeight * 100).round().toString(),
    );

    final double? chosen = await showDialog<double>(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: const Text('Tùy chỉnh tỷ lệ quá trình'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Nhập % điểm quá trình (từ 10% đến 90%):'),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: '% Quá trình',
                  suffixText: '%',
                  hintText: '50',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () {
                final int? val = int.tryParse(controller.text.trim());
                if (val != null && val >= 5 && val <= 95) {
                  Navigator.of(ctx).pop(val / 100.0);
                }
              },
              child: const Text('Áp dụng'),
            ),
          ],
        );
      },
    );

    if (chosen != null) {
      await ref
          .read(gradingSettingsProvider.notifier)
          .setDefaultProcessWeight(chosen);
    }
  }
}

class _ThemeSegmentButton extends StatelessWidget {
  const _ThemeSegmentButton({
    required this.label,
    required this.emoji,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final String emoji;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? flex.cardSurface : Colors.transparent,
            borderRadius: BorderRadius.circular(AppConstants.radiusDefault - 4),
            border: isSelected ? Border.all(color: flex.cardBorder) : null,
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 13)),
              const SizedBox(width: 4),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? scheme.primary : scheme.onSurface,
                    ),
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

class _RatioChip extends StatelessWidget {
  const _RatioChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      visualDensity: VisualDensity.compact,
    );
  }
}
