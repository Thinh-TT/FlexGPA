import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/primary_gradient_button.dart';
import 'package:flexgpa/core/widgets/screen_help_sheet.dart';
import 'package:flexgpa/data/preferences/app_settings_repository.dart';
import 'package:flexgpa/data/repositories/grading_scale_repository.dart';
import 'package:flexgpa/domain/engines/grading_scale_engine.dart';
import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/domain/models/grade_tier.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the full Custom Scale Editor modal sheet.
Future<GradingScale?> showCustomScaleEditorSheet(
  BuildContext context, {
  GradingScale? initialScale,
}) {
  return showModalBottomSheet<GradingScale>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (BuildContext ctx) {
      return CustomScaleEditorSheet(initialScale: initialScale);
    },
  );
}

/// Standalone interactive editor for Preset 6 Custom Scale with real-time validation,
/// auto-chaining helper, and one-tap preset cloning.
class CustomScaleEditorSheet extends ConsumerStatefulWidget {
  const CustomScaleEditorSheet({super.key, this.initialScale});

  final GradingScale? initialScale;

  @override
  ConsumerState<CustomScaleEditorSheet> createState() =>
      _CustomScaleEditorSheetState();
}

class _CustomScaleEditorSheetState
    extends ConsumerState<CustomScaleEditorSheet> {
  late TextEditingController _nameController;
  late double _processWeight;
  late bool _roundToHalf;
  late List<GradeTier> _tiers;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final GradingScale base =
        widget.initialScale ?? PresetGradingScales.createCustomTemplate();
    _nameController = TextEditingController(text: base.name);
    _processWeight = base.defaultProcessWeight;
    _roundToHalf = base.roundToHalf;
    _tiers = List<GradeTier>.of(base.sortedDescendingTiers);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _loadFromPreset(GradingScale preset) {
    HapticFeedback.selectionClick();
    setState(() {
      _processWeight = preset.defaultProcessWeight;
      _roundToHalf = preset.roundToHalf;
      _tiers = List<GradeTier>.of(preset.sortedDescendingTiers);
    });
  }

  /// Automatically chains tier boundaries so tier[i+1].max = tier[i].min - 0.1
  /// with top at 10.0 and bottom at 0.0, resolving gap/overlap validation errors.
  void _autoChainTiers() {
    if (_tiers.length < 2) return;
    HapticFeedback.mediumImpact();

    // Sort descending by current gpa4 or minScore10.
    final List<GradeTier> sorted = List<GradeTier>.of(_tiers)
      ..sort((GradeTier a, GradeTier b) => b.gpa4.compareTo(a.gpa4));

    final List<GradeTier> chained = <GradeTier>[];
    double currentTop = 10.0;

    for (int i = 0; i < sorted.length; i++) {
      final GradeTier t = sorted[i];
      final bool isLast = i == sorted.length - 1;
      final double nextMin = isLast
          ? 0.0
          : (t.minScore10.clamp(0.0, currentTop - 0.1));

      chained.add(
        t.copyWith(
          maxScore10: currentTop,
          minScore10: nextMin,
        ),
      );

      currentTop = (nextMin - 0.1).clamp(0.0, 10.0);
    }

    setState(() => _tiers = chained);
  }

  void _addNewTier() {
    HapticFeedback.lightImpact();
    setState(() {
      _tiers.add(
        const GradeTier(
          letter: 'X',
          minScore10: 0.0,
          maxScore10: 1.0,
          gpa4: 0.0,
          status: GradePassStatus.fail,
          classificationLabel: 'Kém',
        ),
      );
    });
  }

  void _removeTier(int index) {
    if (_tiers.length <= 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Thang điểm cần tối thiểu 2 bậc.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _tiers.removeAt(index);
    });
  }

  Future<void> _saveAndApply() async {
    final ScaleValidationResult validation =
        GradingScaleEngine.validateCustomScale(_tiers);
    if (!validation.isValid || _isSaving) return;

    setState(() => _isSaving = true);
    final String name = _nameController.text.trim().isEmpty
        ? 'Thang điểm tùy chỉnh'
        : _nameController.text.trim();

    final GradingScale scale = GradingScale(
      id: PresetGradingScales.customId,
      name: name,
      shortLabel: name,
      subtitle: 'Thang điểm tùy chỉnh (${_tiers.length} bậc)',
      displayUniversityName: name,
      tiers: _tiers,
      defaultProcessWeight: _processWeight,
      roundToHalf: _roundToHalf,
      isCustom: true,
    );

    await ref.read(gradingScaleRepositoryProvider).saveCustomScale(scale);
    await ref.read(gradingSettingsProvider.notifier).selectScale(scale);

    if (!mounted) return;
    Navigator.of(context).pop(scale);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final ScaleValidationResult validation =
        GradingScaleEngine.validateCustomScale(_tiers);

    final double viewportHeight = MediaQuery.sizeOf(context).height;
    final double maxEditorHeight =
        viewportHeight > 0 ? viewportHeight * 0.90 : 600.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppConstants.spaceMd,
        AppConstants.spaceSm,
        AppConstants.spaceMd,
        AppConstants.spaceMd + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxEditorHeight),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                ),
              ),
            ),
            // Top Header
            Row(
              children: [
                Expanded(
                  child: Text(
                    '⚙️ Thiết Lập Thang Điểm Tùy Chỉnh',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                const ScreenHelpButton(topic: HelpTopic.customScaleEditor),
                IconButton(
                  tooltip: 'Đóng',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 6),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 8, bottom: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Name Field
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Tên thang điểm / Trường của bạn',
                        hintText: 'Ví dụ: ĐH Bách Khoa TP.HCM',
                        prefixIcon: Icon(Icons.school_outlined),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Quick Load From Presets
                    Text(
                      'Khởi tạo nhanh từ Preset có sẵn:',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final GradingScale preset
                              in PresetGradingScales.allPresets) ...[
                            ActionChip(
                              label: Text(preset.shortLabel),
                              visualDensity: VisualDensity.compact,
                              onPressed: () => _loadFromPreset(preset),
                            ),
                            const SizedBox(width: 6),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Process Weight Chips
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Text(
                          'Tỷ lệ QT/CK mặc định:',
                          style: theme.textTheme.bodyMedium,
                        ),
                        Wrap(
                          spacing: 6,
                          children: [
                            for (final double w in <double>[0.5, 0.4, 0.3])
                              ChoiceChip(
                                label: Text(
                                  '${(w * 100).round()}/${((1 - w) * 100).round()}',
                                ),
                                selected: (_processWeight - w).abs() < 0.01,
                                onSelected: (_) =>
                                    setState(() => _processWeight = w),
                                visualDensity: VisualDensity.compact,
                              ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // 0.5 Rounding Switch
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Làm tròn điểm thành phần đến 0.5',
                        style: theme.textTheme.bodyMedium,
                      ),
                      value: _roundToHalf,
                      onChanged: (bool val) =>
                          setState(() => _roundToHalf = val),
                    ),
                    const Divider(height: 20),

                    // Tiers Section Header & Action Buttons
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Text(
                          'Danh Sách Bậc Điểm (${_tiers.length} bậc)',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            OutlinedButton.icon(
                              onPressed: _autoChainTiers,
                              icon: const Icon(Icons.auto_fix_high, size: 14),
                              label: const Text('Tự nối khoảng'),
                              style: OutlinedButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                              ),
                            ),
                            FilledButton.tonalIcon(
                              onPressed: _addNewTier,
                              icon: const Icon(Icons.add, size: 14),
                              label: const Text('Thêm bậc'),
                              style: FilledButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Tiers List
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _tiers.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 6),
                      itemBuilder: (BuildContext ctx, int index) {
                        final GradeTier tier = _tiers[index];
                        return _EditableTierCard(
                          key: ValueKey<int>(index),
                          tier: tier,
                          index: index,
                          onEdit: () => _editSingleTier(index),
                          onDelete: () => _removeTier(index),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Validation Error Callout Box
            if (!validation.isValid) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius:
                      BorderRadius.circular(AppConstants.radiusDefault),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      color: scheme.onErrorContainer,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        validation.errors.first.message,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onErrorContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),

            // Save and Apply Button
            PrimaryGradientButton(
              label: 'Lưu & Áp Dụng Thang Điểm',
              isLoading: _isSaving,
              onPressed: validation.isValid ? _saveAndApply : null,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editSingleTier(int index) async {
    final GradeTier current = _tiers[index];
    final TextEditingController letterCtrl =
        TextEditingController(text: current.letter);
    final TextEditingController minCtrl = TextEditingController(
      text: current.minScore10.toStringAsFixed(1),
    );
    final TextEditingController maxCtrl = TextEditingController(
      text: current.maxScore10.toStringAsFixed(1),
    );
    final TextEditingController gpaCtrl = TextEditingController(
      text: current.gpa4.toStringAsFixed(1),
    );
    GradePassStatus status = current.status;

    final GradeTier? updated = await showDialog<GradeTier>(
      context: context,
      builder: (BuildContext dialogCtx) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            return AlertDialog(
              title: Text('Chỉnh bậc điểm ${current.letter}'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: letterCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Điểm chữ (A, B+...)'),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: minCtrl,
                            keyboardType:
                                const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration:
                                const InputDecoration(labelText: 'Từ (Hệ 10)'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: maxCtrl,
                            keyboardType:
                                const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration:
                                const InputDecoration(labelText: 'Đến (Hệ 10)'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: gpaCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration:
                          const InputDecoration(labelText: 'Quy đổi hệ 4 (0.0 – 4.0)'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<GradePassStatus>(
                      initialValue: status,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Trạng thái'),
                      items: const [
                        DropdownMenuItem(
                          value: GradePassStatus.pass,
                          child: Text('Đạt (Qua môn)'),
                        ),
                        DropdownMenuItem(
                          value: GradePassStatus.conditionalPass,
                          child: Text('Đạt có ĐK (D/D+) ⚠️'),
                        ),
                        DropdownMenuItem(
                          value: GradePassStatus.fail,
                          child: Text('Không đạt (F/F+) ❌'),
                        ),
                      ],
                      onChanged: (GradePassStatus? val) {
                        if (val != null) {
                          setDialogState(() => status = val);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  child: const Text('Hủy'),
                ),
                FilledButton(
                  onPressed: () {
                    final double? minVal = double.tryParse(minCtrl.text.trim());
                    final double? maxVal = double.tryParse(maxCtrl.text.trim());
                    final double? gpaVal = double.tryParse(gpaCtrl.text.trim());
                    final String letter = letterCtrl.text.trim();

                    if (minVal != null && maxVal != null && gpaVal != null) {
                      Navigator.of(dialogCtx).pop(
                        GradeTier(
                          letter: letter.isEmpty ? 'X' : letter,
                          minScore10: minVal,
                          maxScore10: maxVal,
                          gpa4: gpaVal,
                          status: status,
                          classificationLabel: current.classificationLabel,
                        ),
                      );
                    }
                  },
                  child: const Text('Xong'),
                ),
              ],
            );
          },
        );
      },
    );

    if (updated != null) {
      setState(() {
        _tiers[index] = updated;
      });
    }
  }
}

class _EditableTierCard extends StatelessWidget {
  const _EditableTierCard({
    super.key,
    required this.tier,
    required this.index,
    required this.onEdit,
    required this.onDelete,
  });

  final GradeTier tier;
  final int index;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    Color letterColor;
    if (tier.status == GradePassStatus.pass) {
      letterColor = const Color(0xFF10B981);
    } else if (tier.status == GradePassStatus.conditionalPass) {
      letterColor = Colors.amber[800]!;
    } else {
      letterColor = const Color(0xFFE11D48);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: flex.subtleSurface,
        borderRadius: BorderRadius.circular(AppConstants.radiusSm + 2),
        border: Border.all(color: flex.cardBorder),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Text(
              tier.letter,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
                color: letterColor,
              ),
            ),
          ),
          Expanded(
            child: Text(
              '${tier.minScore10.toStringAsFixed(1)} – ${tier.maxScore10.toStringAsFixed(1)}  •  Hệ 4: ${tier.gpa4.toStringAsFixed(1)}',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Sửa bậc',
            icon: const Icon(Icons.edit_outlined, size: 18),
            onPressed: onEdit,
            visualDensity: VisualDensity.compact,
          ),
          IconButton(
            tooltip: 'Xóa bậc',
            icon: Icon(Icons.delete_outline, size: 18, color: scheme.error),
            onPressed: onDelete,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
