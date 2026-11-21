import 'dart:async';

import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/grade_badge.dart';
import 'package:flexgpa/core/widgets/primary_gradient_button.dart';
import 'package:flexgpa/data/preferences/app_settings_repository.dart';
import 'package:flexgpa/data/repositories/grading_scale_repository.dart';
import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/domain/models/grade_tier.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/domain/models/quick_profile.dart';
import 'package:flexgpa/features/grading_scale/presentation/custom_scale_editor_sheet.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the 1-tap University / Grading Scale picker (for onboarding or switching scale).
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

/// 1-tap University / Grading Scale selection sheet (no pre-selected default).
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
  bool _clearSampleMetrics = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final String? currentId = ref.read(activeScaleIdProvider);
    // Onboarding never pre-selects a school; picker highlights only if user already chose one.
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

    if (widget.isOnboarding && _clearSampleMetrics) {
      await ref
          .read(quickProfileProvider.notifier)
          .updateProfile(
            QuickProfile(
              totalProgramCredits: AppConstants.defaultTotalProgramCredits,
              accumulatedCredits: 0,
              currentGpa: 0.0,
              nextTermCredits: 15,
              targetGpa: 3.20,
              semesterLabel: AppConstants.defaultSemesterLabel,
              universityDisplayName: scale.displayUniversityName,
            ),
          );
    }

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

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;
    final GradingScale? savedCustom = ref
        .watch(customGradingScaleProvider)
        .value;

    final double viewportHeight = MediaQuery.sizeOf(context).height;
    final double maxSheetHeight =
        viewportHeight > 0 ? viewportHeight * 0.88 : 560.0;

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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.isOnboarding
                            ? 'Chọn quy chế trường của bạn để bắt đầu trong 10 giây'
                            : 'Chọn trường / Thang điểm quy đổi',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.isOnboarding
                            ? 'Không cần đăng nhập • 100% Offline • Tự đổi bất cứ lúc nào'
                            : 'Chạm 1 chạm để áp dụng thang điểm & tỷ lệ đề xuất',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (!widget.isOnboarding)
                  IconButton(
                    tooltip: 'Đóng',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
              ],
            ),
            const SizedBox(height: AppConstants.spaceMd),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final GradingScale preset
                        in PresetGradingScales.allPresets) ...[
                      _ScaleOptionTile(
                        title: preset.name,
                        subtitle: preset.subtitle,
                        weightLabel:
                            'QT/CK ${(preset.defaultProcessWeight * 100).round()}/${(preset.defaultFinalWeight * 100).round()}',
                        highlights: _presetHighlights(preset),
                        isSelected: _selectedScaleId == preset.id,
                        onTap: () => _onTapPreset(preset),
                      ),
                      const SizedBox(height: 10),
                    ],
                    _ScaleOptionTile(
                      title: savedCustom != null
                          ? '${savedCustom.name} (Custom)'
                          : 'Tự tạo thang điểm riêng (Custom Scale)',
                      subtitle: savedCustom != null
                          ? 'Đã lưu ${savedCustom.tiers.length} bậc điểm • Chạm để dùng hoặc sửa'
                          : 'Tùy chỉnh khoảng điểm 10, hệ 4 và tỷ lệ QT/CK cho mọi trường',
                      weightLabel: savedCustom != null
                          ? 'QT/CK ${(savedCustom.defaultProcessWeight * 100).round()}/${(savedCustom.defaultFinalWeight * 100).round()}'
                          : 'Linh hoạt',
                      highlights: 'Preset 6 • Tùy chỉnh tự do',
                      isSelected:
                          _selectedScaleId == PresetGradingScales.customId,
                      leadingEmoji: '⚙️',
                      trailingAction: TextButton(
                        onPressed: _openCustomScaleEditor,
                        child: Text(savedCustom != null ? 'Sửa' : 'Tạo mới'),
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
                    if (widget.isOnboarding) ...[
                      const SizedBox(height: AppConstants.spaceMd),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: flex.subtleSurface,
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusDefault,
                          ),
                          border: Border.all(color: flex.cardBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Dữ liệu khởi đầu khi vào trang chủ:',
                              style: theme.textTheme.labelLarge,
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                ChoiceChip(
                                  label: const Text(
                                    'Dùng 4 chỉ số mẫu (85 TC • 3.15)',
                                  ),
                                  selected: !_clearSampleMetrics,
                                  onSelected: (_) => setState(
                                    () => _clearSampleMetrics = false,
                                  ),
                                ),
                                ChoiceChip(
                                  label: const Text(
                                    'Nhập số của tôi (Bắt đầu từ 0 TC)',
                                  ),
                                  selected: _clearSampleMetrics,
                                  onSelected: (_) => setState(
                                    () => _clearSampleMetrics = true,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (widget.isOnboarding) ...[
              const SizedBox(height: AppConstants.spaceMd),
              PrimaryGradientButton(
                label: 'Bắt đầu ngay (Không cần đăng nhập)',
                isLoading: _isSaving,
                onPressed: _selectedScaleId != null
                    ? _onConfirmOnboarding
                    : null,
              ),
              const SizedBox(height: 6),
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

  static String _presetHighlights(GradingScale preset) {
    final List<String> picks = <String>[];
    for (final GradeTier tier in preset.tiers.take(3)) {
      picks.add('${tier.letter} ≥ ${tier.minScore10.toStringAsFixed(1)}');
    }
    return picks.join(' • ');
  }
}

class _ScaleOptionTile extends StatelessWidget {
  const _ScaleOptionTile({
    required this.title,
    required this.subtitle,
    required this.weightLabel,
    required this.highlights,
    required this.isSelected,
    required this.onTap,
    this.leadingEmoji = '🎓',
    this.trailingAction,
  });

  final String title;
  final String subtitle;
  final String weightLabel;
  final String highlights;
  final bool isSelected;
  final VoidCallback onTap;
  final String leadingEmoji;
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
          padding: const EdgeInsets.all(14),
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
            crossAxisAlignment: CrossAxisAlignment.start,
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
                child: Text(leadingEmoji, style: const TextStyle(fontSize: 18)),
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
                    ),
                    const SizedBox(height: 3),
                    Text(subtitle, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        GradeBadge(
                          label: weightLabel,
                          tone: isSelected
                              ? GradeBadgeTone.safe
                              : GradeBadgeTone.neutral,
                          compact: true,
                        ),
                        GradeBadge(
                          label: highlights,
                          tone: GradeBadgeTone.neutral,
                          compact: true,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (trailingAction != null)
                trailingAction!
              else
                Padding(
                  padding: const EdgeInsets.only(left: 8, top: 6),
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
