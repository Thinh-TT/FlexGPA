import 'dart:async';

import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/widgets/primary_gradient_button.dart';
import 'package:flexgpa/core/widgets/screen_help_sheet.dart';
import 'package:flexgpa/data/preferences/app_settings_repository.dart';
import 'package:flexgpa/data/repositories/grading_scale_repository.dart';
import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/features/grading_scale/presentation/custom_scale_editor_sheet.dart';
import 'package:flexgpa/features/onboarding/presentation/school_setup_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the 1-tap University / Grading Scale switcher bottom sheet from any tab.
Future<void> showQuickUniversitySetupSheet(
  BuildContext context, {
  bool isOnboarding = false,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    isDismissible: true,
    enableDrag: true,
    builder: (BuildContext sheetContext) {
      return QuickUniversitySetupSheet(isOnboarding: isOnboarding);
    },
  );
}

/// Concise 1-tap University / Grading Scale selection sheet (no pre-selected default).
class QuickUniversitySetupSheet extends ConsumerStatefulWidget {
  const QuickUniversitySetupSheet({super.key, this.isOnboarding = false});

  final bool isOnboarding;

  @override
  ConsumerState<QuickUniversitySetupSheet> createState() =>
      _QuickUniversitySetupSheetState();
}

class _QuickUniversitySetupSheetState
    extends ConsumerState<QuickUniversitySetupSheet> {
  String? _selectedScaleId;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final String? currentId = ref.read(activeScaleIdProvider);
    _selectedScaleId = widget.isOnboarding ? null : currentId;
  }

  Future<void> _onDeferOnboarding() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    await ref
        .read(gradingSettingsProvider.notifier)
        .markQuickSetupCompleted(true);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _applyScaleAndClose(GradingScale scale) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    unawaited(HapticFeedback.selectionClick());

    await ref.read(gradingSettingsProvider.notifier).selectScale(scale);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _openCustomScaleEditor() async {
    final GradingScale? existingCustom = ref
        .read(customGradingScaleProvider)
        .value;
    final GradingScale? savedScale = await showCustomScaleEditorSheet(
      context,
      initialScale: existingCustom,
    );

    if (savedScale == null || !mounted) return;
    if (widget.isOnboarding) {
      setState(() => _selectedScaleId = savedScale.id);
    } else {
      await _applyScaleAndClose(savedScale);
    }
  }

  Future<void> _onTapPreset(GradingScale preset) async {
    unawaited(HapticFeedback.selectionClick());
    if (widget.isOnboarding) {
      setState(() => _selectedScaleId = preset.id);
      return;
    }
    await _applyScaleAndClose(preset);
  }

  Future<void> _onConfirmOnboarding() async {
    final String? id = _selectedScaleId;
    if (id == null) return;

    GradingScale? chosen;
    if (id == PresetGradingScales.customId) {
      chosen =
          ref.read(customGradingScaleProvider).value ??
          await ref.read(gradingScaleRepositoryProvider).getCustomScale();
    } else {
      chosen = PresetGradingScales.findPresetById(id);
    }

    if (chosen == null) {
      await _openCustomScaleEditor();
      return;
    }
    await _applyScaleAndClose(chosen);
  }

  static String _compactSubtitle(GradingScale preset) {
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

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final GradingScale? savedCustom = ref
        .watch(customGradingScaleProvider)
        .value;

    final double viewportHeight = MediaQuery.sizeOf(context).height;
    final double maxSheetHeight =
        viewportHeight > 0 ? viewportHeight * 0.85 : 540.0;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxSheetHeight),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.spaceMd,
          AppConstants.spaceSm,
          AppConstants.spaceMd,
          AppConstants.spaceMd,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Chọn trường / Thang điểm',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                const ScreenHelpButton(topic: HelpTopic.schoolSetup),
                if (!widget.isOnboarding)
                  IconButton(
                    tooltip: 'Đóng',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final GradingScale preset
                        in PresetGradingScales.allPresets) ...[
                      CompactScaleOptionTile(
                        title: preset.name,
                        subtitle: _compactSubtitle(preset),
                        isSelected: _selectedScaleId == preset.id,
                        onTap: () => _onTapPreset(preset),
                      ),
                      const SizedBox(height: 8),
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
                        onPressed: _openCustomScaleEditor,
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        child: Text(savedCustom != null ? 'Sửa' : 'Tạo'),
                      ),
                      onTap: () async {
                        if (savedCustom == null) {
                          await _openCustomScaleEditor();
                        } else if (widget.isOnboarding) {
                          unawaited(HapticFeedback.selectionClick());
                          setState(
                            () =>
                                _selectedScaleId = PresetGradingScales.customId,
                          );
                        } else {
                          await _applyScaleAndClose(savedCustom);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            if (widget.isOnboarding) ...[
              const SizedBox(height: AppConstants.spaceMd),
              PrimaryGradientButton(
                label: 'Tiếp tục',
                isLoading: _isSaving,
                onPressed: _selectedScaleId != null
                    ? _onConfirmOnboarding
                    : null,
              ),
              const SizedBox(height: 4),
              Center(
                child: TextButton(
                  onPressed: _isSaving ? null : _onDeferOnboarding,
                  child: Text(
                    'Để sau',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
