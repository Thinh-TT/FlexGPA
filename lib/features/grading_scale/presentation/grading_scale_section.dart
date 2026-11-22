import 'dart:async';

import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/flex_card.dart';
import 'package:flexgpa/core/widgets/grade_badge.dart';
import 'package:flexgpa/data/preferences/app_settings_repository.dart';
import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/domain/models/grade_tier.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/features/grading_scale/presentation/custom_scale_editor_sheet.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Section on Tab 4 presenting 5 built-in Vietnamese university grading scale presets,
/// Preset 6 Custom Scale, a 3x3 conversion matrix grid, and a 0.5 rounding toggle.
class GradingScaleSection extends ConsumerWidget {
  const GradingScaleSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    final GradingSettings settings = ref.watch(gradingSettingsProvider);
    final GradingScale? activeScale = ref.watch(activeGradingScaleProvider);
    final GradingScale? customScale =
        ref.watch(customGradingScaleProvider).value;

    final List<({String id, String label, GradingScale? preset})> chips = [
      (
        id: PresetGradingScales.hutechId,
        label: 'HUTECH (Điều 15)',
        preset: PresetGradingScales.hutech,
      ),
      (
        id: PresetGradingScales.standardPlusId,
        label: 'IUH / HUIT / VLU',
        preset: PresetGradingScales.standardPlus,
      ),
      (
        id: PresetGradingScales.aPlus37Id,
        label: 'HCMUTE / VNU (Có A+)',
        preset: PresetGradingScales.aPlus37,
      ),
      (
        id: PresetGradingScales.uehId,
        label: 'UEH (Qua môn ≥ 5.0)',
        preset: PresetGradingScales.ueh,
      ),
      (
        id: PresetGradingScales.basic5Id,
        label: 'ĐHQG-HCM / TDTU',
        preset: PresetGradingScales.basic5,
      ),
      (
        id: PresetGradingScales.customId,
        label: '⚙️ Tùy chỉnh',
        preset: customScale,
      ),
    ];

    return FlexCard(
      padding: const EdgeInsets.all(AppConstants.spaceMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header with University Badge
          Row(
            children: [
              const Text('🎓', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Thang Điểm Quy Đổi Theo Trường',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (activeScale != null)
                Flexible(
                  child: GradeBadge(
                    label: activeScale.shortLabel,
                    tone: GradeBadgeTone.safe,
                    compact: true,
                  ),
                )
              else
                const GradeBadge(
                  label: 'Chưa chọn',
                  tone: GradeBadgeTone.neutral,
                  compact: true,
                ),
            ],
          ),
          const SizedBox(height: 10),

          // Horizontal Scrolling Preset Chips (No default highlighted if activeScaleId == null)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final chip in chips) ...[
                  _PresetChip(
                    label: chip.label,
                    isSelected: settings.activeScaleId == chip.id,
                    onTap: () async {
                      unawaited(HapticFeedback.selectionClick());
                      if (chip.id == PresetGradingScales.customId) {
                        if (customScale != null) {
                          await ref
                              .read(gradingSettingsProvider.notifier)
                              .selectScale(customScale);
                        } else {
                          await showCustomScaleEditorSheet(context);
                        }
                      } else if (chip.preset != null) {
                        await ref
                            .read(gradingSettingsProvider.notifier)
                            .selectScale(chip.preset!);
                      }
                    },
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          if (settings.activeScaleId == PresetGradingScales.customId) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Chỉnh sửa thang tùy chỉnh'),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: () => showCustomScaleEditorSheet(
                  context,
                  initialScale: customScale,
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),

          // 3x3 Conversion Grid or Empty State
          if (activeScale != null)
            _buildTierGrid(context, theme, scheme, flex, activeScale)
          else
            _buildEmptyScalePrompt(context, theme, scheme, flex),

          const SizedBox(height: 12),

          // Rounding 0.5 Toggle
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: flex.subtleSurface,
              borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
              border: Border.all(color: flex.cardBorder),
            ),
            child: Row(
              children: [
                Icon(Icons.rule_rounded, size: 20, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Làm tròn điểm thành phần đến 0.5',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Áp dụng cho trường có quy chế làm tròn 0.5 (như Điều 15 HUTECH)',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: settings.roundComponentToHalf,
                  onChanged: (bool value) {
                    HapticFeedback.selectionClick();
                    ref
                        .read(gradingSettingsProvider.notifier)
                        .setRoundComponentToHalf(value);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTierGrid(
    BuildContext context,
    ThemeData theme,
    ColorScheme scheme,
    FlexThemeExtension flex,
    GradingScale scale,
  ) {
    final List<GradeTier> tiers = scale.sortedDescendingTiers;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1.45,
      ),
      itemCount: tiers.length,
      itemBuilder: (BuildContext ctx, int index) {
        final GradeTier tier = tiers[index];
        Color letterColor;
        String statusSuffix = '';

        if (tier.status == GradePassStatus.pass) {
          letterColor = const Color(0xFF10B981);
        } else if (tier.status == GradePassStatus.conditionalPass) {
          letterColor = Colors.amber[800]!;
          statusSuffix = ' ⚠️';
        } else {
          letterColor = const Color(0xFFE11D48);
          statusSuffix = ' ❌';
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            color: flex.subtleSurface,
            borderRadius: BorderRadius.circular(AppConstants.radiusSm + 2),
            border: Border.all(color: flex.cardBorder),
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${tier.letter} (${tier.gpa4.toStringAsFixed(1)})$statusSuffix',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: letterColor,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${tier.minScore10.toStringAsFixed(1)} – ${tier.maxScore10.toStringAsFixed(1)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyScalePrompt(
    BuildContext context,
    ThemeData theme,
    ColorScheme scheme,
    FlexThemeExtension flex,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spaceMd),
      decoration: BoxDecoration(
        color: flex.subtleSurface,
        borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
        border: Border.all(color: flex.cardBorder),
      ),
      child: Column(
        children: [
          Icon(Icons.school_outlined, size: 28, color: scheme.primary),
          const SizedBox(height: 6),
          Text(
            'Chưa chọn thang điểm trường',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Hãy chạm vào một trong các Preset phía trên hoặc bấm ⚙️ Tùy chỉnh để xem ma trận quy đổi điểm.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppConstants.radiusFull),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? scheme.primary : flex.subtleSurface,
          borderRadius: BorderRadius.circular(AppConstants.radiusFull),
          border: Border.all(
            color: isSelected ? scheme.primary : flex.cardBorder,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: scheme.primary.withValues(alpha: 0.25),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected ? Colors.white : scheme.onSurface,
          ),
        ),
      ),
    );
  }
}
