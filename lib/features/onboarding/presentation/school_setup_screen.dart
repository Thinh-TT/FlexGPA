import 'dart:async';

import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/app_typography.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/primary_gradient_button.dart';
import 'package:flexgpa/core/widgets/screen_help_sheet.dart';
import 'package:flexgpa/data/preferences/app_settings_repository.dart';
import 'package:flexgpa/data/repositories/grading_scale_repository.dart';
import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/features/grading_scale/presentation/custom_scale_editor_sheet.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Full-screen university / grading scale picker shown right after Welcome on first launch.
/// Never pre-selects any university; presents 5 presets + Custom equally with a "Để sau" escape hatch.
class SchoolSetupScreen extends ConsumerStatefulWidget {
  const SchoolSetupScreen({super.key});

  @override
  ConsumerState<SchoolSetupScreen> createState() => _SchoolSetupScreenState();
}

class _SchoolSetupScreenState extends ConsumerState<SchoolSetupScreen> {
  String? _selectedScaleId;
  bool _isSaving = false;

  Future<void> _onDefer() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    await ref
        .read(gradingSettingsProvider.notifier)
        .markQuickSetupCompleted(true);
    if (!mounted) return;
    context.go(AppConstants.routeHome);
  }

  Future<void> _openCustomEditor() async {
    final GradingScale? existingCustom = ref
        .read(customGradingScaleProvider)
        .value;
    final GradingScale? savedScale = await showCustomScaleEditorSheet(
      context,
      initialScale: existingCustom,
    );
    if (savedScale == null || !mounted) return;
    setState(() => _selectedScaleId = savedScale.id);
  }

  Future<void> _onConfirm() async {
    final String? id = _selectedScaleId;
    if (id == null || _isSaving) return;

    GradingScale? chosen;
    if (id == PresetGradingScales.customId) {
      chosen =
          ref.read(customGradingScaleProvider).value ??
          await ref.read(gradingScaleRepositoryProvider).getCustomScale();
    } else {
      chosen = PresetGradingScales.findPresetById(id);
    }

    if (chosen == null) {
      await _openCustomEditor();
      return;
    }

    setState(() => _isSaving = true);
    unawaited(HapticFeedback.selectionClick());
    await ref.read(gradingSettingsProvider.notifier).selectScale(chosen);
    if (!mounted) return;
    context.go(AppConstants.routeHome);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final GradingScale? savedCustom = ref
        .watch(customGradingScaleProvider)
        .value;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.spaceMd,
            AppConstants.spaceSm,
            AppConstants.spaceMd,
            AppConstants.spaceMd,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Chọn trường của bạn',
                      style: AppTypography.headlineMd.copyWith(
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  const ScreenHelpButton(topic: HelpTopic.schoolSetup),
                  const SizedBox(width: 4),
                  TextButton(
                    onPressed: _isSaving ? null : _onDefer,
                    child: Text(
                      'Để sau',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                'Áp dụng đúng thang quy đổi hệ 10 → 4.0 (có thể đổi bất cứ lúc nào).',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppConstants.spaceMd),
              Expanded(
                child: ListView(
                  children: [
                    for (final GradingScale preset
                        in PresetGradingScales.allPresets) ...[
                      CompactScaleOptionTile(
                        title: preset.name,
                        subtitle: _compactPresetSubtitle(preset),
                        isSelected: _selectedScaleId == preset.id,
                        onTap: () {
                          unawaited(HapticFeedback.selectionClick());
                          setState(() => _selectedScaleId = preset.id);
                        },
                      ),
                      const SizedBox(height: 10),
                    ],
                    CompactScaleOptionTile(
                      title: savedCustom != null
                          ? '${savedCustom.name} (Tùy chỉnh)'
                          : 'Tự tạo thang điểm riêng',
                      subtitle: savedCustom != null
                          ? '${savedCustom.tiers.length} bậc • QT/CK ${(savedCustom.defaultProcessWeight * 100).round()}/${(savedCustom.defaultFinalWeight * 100).round()}'
                          : 'Tự nhập mốc hệ 10, hệ 4 và tỷ lệ QT/CK',
                      leadingIcon: Icons.tune_rounded,
                      isSelected:
                          _selectedScaleId == PresetGradingScales.customId,
                      trailingAction: TextButton(
                        onPressed: _openCustomEditor,
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        child: Text(savedCustom != null ? 'Sửa' : 'Tạo'),
                      ),
                      onTap: () async {
                        if (savedCustom == null) {
                          await _openCustomEditor();
                        } else {
                          unawaited(HapticFeedback.selectionClick());
                          setState(
                            () =>
                                _selectedScaleId = PresetGradingScales.customId,
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spaceMd),
              PrimaryGradientButton(
                label: 'Tiếp tục',
                trailingIcon: Icons.arrow_forward_rounded,
                isLoading: _isSaving,
                onPressed: _selectedScaleId != null ? _onConfirm : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _compactPresetSubtitle(GradingScale preset) {
    final int qt = (preset.defaultProcessWeight * 100).round();
    final int ck = 100 - qt;
    final String extra = switch (preset.id) {
      PresetGradingScales.hutechId => 'Điều 15 • Làm tròn 0.5',
      PresetGradingScales.standardPlusId => 'B+ 8.0 • C+ 6.5 • D+ 5.0',
      PresetGradingScales.aPlus37Id => 'Có A+ (4.0) & A (3.7)',
      PresetGradingScales.uehId => 'Qua môn ≥ 5.0',
      PresetGradingScales.basic5Id => '5 mức A / B / C / D / F',
      _ => preset.subtitle,
    };
    return 'QT/CK $qt/$ck • $extra';
  }
}

/// Clean 2-line scale option card shared between [SchoolSetupScreen] and [QuickUniversitySetupSheet].
class CompactScaleOptionTile extends StatelessWidget {
  const CompactScaleOptionTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
    this.leadingIcon = Icons.school_outlined,
    this.trailingAction,
  });

  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData leadingIcon;
  final Widget? trailingAction;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? scheme.primaryContainer.withValues(alpha: 0.35)
                : flex.cardSurface,
            borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
            border: Border.all(
              color: isSelected ? scheme.primary : flex.cardBorder,
              width: isSelected ? 1.8 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isSelected
                      ? scheme.primary.withValues(alpha: 0.14)
                      : flex.subtleSurface,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Icon(
                  leadingIcon,
                  size: 19,
                  color: isSelected ? scheme.primary : scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isSelected ? scheme.primary : scheme.onSurface,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (trailingAction != null)
                trailingAction!
              else
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Icon(
                    isSelected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: isSelected ? scheme.primary : scheme.outline,
                    size: 22,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
