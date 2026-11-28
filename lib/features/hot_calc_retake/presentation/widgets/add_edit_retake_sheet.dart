import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/primary_gradient_button.dart';
import 'package:flexgpa/core/widgets/screen_help_sheet.dart';
import 'package:flexgpa/domain/engines/grading_scale_engine.dart';
import 'package:flexgpa/domain/models/grade_tier.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/domain/models/retake_course.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Output payload returned by [AddEditRetakeSheet].
class RetakeSheetResult {
  const RetakeSheetResult({
    required this.name,
    this.courseCode,
    required this.credits,
    this.currentScore10,
    required this.currentLetter,
    required this.currentGpa4,
    required this.targetLetter,
    required this.targetGpa4,
  });

  final String name;
  final String? courseCode;
  final int credits;
  final double? currentScore10;
  final String currentLetter;
  final double currentGpa4;
  final String targetLetter;
  final double targetGpa4;
}

/// Opens a modal bottom sheet to create or edit a low-grade [RetakeCourse].
Future<RetakeSheetResult?> showAddEditRetakeSheet(
  BuildContext context, {
  RetakeCourse? initialCourse,
  required GradingScale? activeScale,
}) {
  return showModalBottomSheet<RetakeSheetResult>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (BuildContext ctx) {
      return AddEditRetakeSheet(
        initialCourse: initialCourse,
        activeScale: activeScale,
      );
    },
  );
}

class AddEditRetakeSheet extends StatefulWidget {
  const AddEditRetakeSheet({
    super.key,
    this.initialCourse,
    required this.activeScale,
  });

  final RetakeCourse? initialCourse;
  final GradingScale? activeScale;

  @override
  State<AddEditRetakeSheet> createState() => _AddEditRetakeSheetState();
}

class _AddEditRetakeSheetState extends State<AddEditRetakeSheet> {
  static const List<GradeTier> _neutralFallbackCurrentTiers = <GradeTier>[
    GradeTier(
      letter: 'C+',
      minScore10: 6.5,
      maxScore10: 6.9,
      gpa4: 2.5,
      status: GradePassStatus.pass,
      classificationLabel: 'Trung bình khá',
    ),
    GradeTier(
      letter: 'C',
      minScore10: 5.5,
      maxScore10: 6.4,
      gpa4: 2.0,
      status: GradePassStatus.pass,
      classificationLabel: 'Trung bình',
    ),
    GradeTier(
      letter: 'D+',
      minScore10: 5.0,
      maxScore10: 5.4,
      gpa4: 1.5,
      status: GradePassStatus.conditionalPass,
      classificationLabel: 'Trung bình yếu',
    ),
    GradeTier(
      letter: 'D',
      minScore10: 4.0,
      maxScore10: 4.9,
      gpa4: 1.0,
      status: GradePassStatus.conditionalPass,
      classificationLabel: 'Trung bình yếu',
    ),
    GradeTier(
      letter: 'F',
      minScore10: 0.0,
      maxScore10: 3.9,
      gpa4: 0.0,
      status: GradePassStatus.fail,
      classificationLabel: 'Kém',
    ),
  ];

  static const List<GradeTier> _neutralFallbackTargetTiers = <GradeTier>[
    GradeTier(
      letter: 'A',
      minScore10: 8.5,
      maxScore10: 10.0,
      gpa4: 4.0,
      status: GradePassStatus.pass,
      classificationLabel: 'Giỏi',
    ),
    GradeTier(
      letter: 'B+',
      minScore10: 8.0,
      maxScore10: 8.4,
      gpa4: 3.5,
      status: GradePassStatus.pass,
      classificationLabel: 'Khá giỏi',
    ),
    GradeTier(
      letter: 'B',
      minScore10: 7.0,
      maxScore10: 7.9,
      gpa4: 3.0,
      status: GradePassStatus.pass,
      classificationLabel: 'Khá',
    ),
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _codeCtrl;
  late final TextEditingController _score10Ctrl;

  late int _credits;
  late String _currentLetter;
  late double _currentGpa4;
  late String _targetLetter;
  late double _targetGpa4;
  double? _score10;

  bool get _isEditing => widget.initialCourse != null;

  List<GradeTier> get _currentGradeChoices {
    final GradingScale? scale = widget.activeScale;
    if (scale == null) return _neutralFallbackCurrentTiers;

    // Show low & average tiers (prefer <= C+ and conditional/fail tiers).
    final List<GradeTier> sorted = scale.sortedDescendingTiers;
    final List<GradeTier> lowTiers = sorted
        .where((GradeTier t) => t.gpa4 <= 2.5 + 1e-6)
        .toList(growable: false);
    if (lowTiers.isNotEmpty) return lowTiers;
    return sorted.length > 1 ? sorted.sublist(1) : sorted;
  }

  List<GradeTier> get _targetGradeChoices {
    final GradingScale? scale = widget.activeScale;
    if (scale == null) return _neutralFallbackTargetTiers;

    final List<GradeTier> passing = scale.sortedDescendingTiers
        .where((GradeTier t) => t.isPassing && t.gpa4 > _currentGpa4 + 1e-6)
        .toList(growable: false);
    if (passing.isNotEmpty) return passing.take(4).toList(growable: false);
    return scale.sortedDescendingTiers
        .where((GradeTier t) => t.isPassing)
        .take(3)
        .toList(growable: false);
  }

  @override
  void initState() {
    super.initState();
    final RetakeCourse? c = widget.initialCourse;
    _nameCtrl = TextEditingController(text: c?.name ?? '');
    _codeCtrl = TextEditingController(text: c?.courseCode ?? '');
    _credits = (c?.credits ?? 4).clamp(1, 10);
    _score10 = c?.currentScore10;
    _score10Ctrl = TextEditingController(
      text: _score10 != null ? _score10!.toStringAsFixed(1) : '',
    );

    if (c != null) {
      _currentLetter = c.currentLetter;
      _currentGpa4 = c.currentGpa4;
      _targetLetter = c.targetLetter;
      _targetGpa4 = c.targetGpa4;
    } else {
      final List<GradeTier> lowChoices = _currentGradeChoices;
      final GradeTier defaultCurrent =
          _findByLetter(lowChoices, 'D') ??
          _findByLetter(lowChoices, 'D+') ??
          lowChoices.first;
      _currentLetter = defaultCurrent.letter;
      _currentGpa4 = defaultCurrent.gpa4;

      final List<GradeTier> targets = _targetGradeChoices;
      final GradeTier defaultTarget =
          _findByLetter(targets, 'B+') ??
          _findByLetter(targets, 'B') ??
          targets.first;
      _targetLetter = defaultTarget.letter;
      _targetGpa4 = defaultTarget.gpa4;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _score10Ctrl.dispose();
    super.dispose();
  }

  static GradeTier? _findByLetter(List<GradeTier> tiers, String letter) {
    final String upper = letter.toUpperCase();
    for (final GradeTier t in tiers) {
      if (t.letter.toUpperCase() == upper) return t;
    }
    return null;
  }

  void _onScore10Changed(String raw) {
    final String normalized = raw.trim().replaceAll(',', '.');
    if (normalized.isEmpty) {
      setState(() => _score10 = null);
      return;
    }
    final double? parsed = double.tryParse(normalized);
    if (parsed == null || parsed < 0.0 || parsed > 10.0) return;

    final GradingScale? scale = widget.activeScale;
    setState(() {
      _score10 = GradingScaleEngine.roundToOneDecimal(parsed);
      if (scale != null) {
        final GradeTier matched = GradingScaleEngine.convertScore10(
          _score10!,
          scale,
        );
        _currentLetter = matched.letter;
        _currentGpa4 = matched.gpa4;
        _ensureValidTargetAfterCurrentChanged();
      }
    });
  }

  void _onSelectCurrentTier(GradeTier tier) {
    HapticFeedback.selectionClick();
    setState(() {
      _currentLetter = tier.letter;
      _currentGpa4 = tier.gpa4;
      // Clear mismatched 10-point score if user explicitly picked a different letter chip.
      if (_score10 != null &&
          (_score10! < tier.minScore10 - 1e-6 ||
              _score10! > tier.maxScore10 + 1e-6)) {
        _score10 = null;
        _score10Ctrl.clear();
      }
      _ensureValidTargetAfterCurrentChanged();
    });
  }

  void _ensureValidTargetAfterCurrentChanged() {
    if (_targetGpa4 > _currentGpa4 + 1e-6) return;
    final List<GradeTier> targets = _targetGradeChoices;
    if (targets.isNotEmpty) {
      final GradeTier fallback =
          _findByLetter(targets, 'B+') ?? targets.first;
      _targetLetter = fallback.letter;
      _targetGpa4 = fallback.gpa4;
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final String code = _codeCtrl.text.trim();

    Navigator.of(context).pop(
      RetakeSheetResult(
        name: _nameCtrl.text.trim(),
        courseCode: code.isEmpty ? null : code,
        credits: _credits,
        currentScore10: _score10,
        currentLetter: _currentLetter,
        currentGpa4: _currentGpa4,
        targetLetter: _targetLetter,
        targetGpa4: _targetGpa4,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;
    final List<GradeTier> currentChoices = _currentGradeChoices;
    final List<GradeTier> targetChoices = _targetGradeChoices;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppConstants.spaceMd,
        AppConstants.spaceSm,
        AppConstants.spaceMd,
        AppConstants.spaceMd + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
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
                    _isEditing
                        ? 'Sửa môn học cải thiện'
                        : 'Thêm môn điểm thấp cần gỡ',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                const ScreenHelpButton(topic: HelpTopic.addEditRetake),
                IconButton(
                  tooltip: 'Đóng',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameCtrl,
              autofocus: !_isEditing,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Tên môn học *',
                hintText: 'Ví dụ: Cấu trúc dữ liệu & Giải thuật',
              ),
              validator: (String? value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập tên môn học';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _codeCtrl,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Mã học phần (tùy chọn)',
                hintText: 'Ví dụ: CNT104',
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Số tín chỉ (1 – 10 TC)',
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final int tc in <int>[2, 3, 4, 5])
                        ChoiceChip(
                          label: Text('$tc TC'),
                          selected: _credits == tc,
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            setState(() => _credits = tc);
                          },
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color: flex.subtleSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: flex.cardBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Giảm tín chỉ',
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                        padding: EdgeInsets.zero,
                        onPressed: _credits > 1
                            ? () => setState(() => _credits--)
                            : null,
                        icon: const Icon(Icons.remove_rounded, size: 18),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          '$_credits TC',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Tăng tín chỉ',
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                        padding: EdgeInsets.zero,
                        onPressed: _credits < 10
                            ? () => setState(() => _credits++)
                            : null,
                        icon: const Icon(Icons.add_rounded, size: 18),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Điểm hiện tại (chọn điểm chữ hoặc nhập điểm 10)',
              style: theme.textTheme.labelLarge,
            ),
            if (widget.activeScale == null) ...[
              const SizedBox(height: 4),
              Text(
                'Đang dùng hệ điểm chữ phổ thông vì bạn chưa chọn thang điểm trường.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: flex.gradeWarningColor,
                ),
              ),
            ],
            const SizedBox(height: 8),
            TextFormField(
              controller: _score10Ctrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              decoration: InputDecoration(
                labelText: 'Điểm hệ 10 hiện tại (tùy chọn)',
                hintText: 'Ví dụ: 4.5 (tự suy ra điểm chữ)',
                suffixText: '$_currentLetter (${_currentGpa4.toStringAsFixed(1)})',
              ),
              onChanged: _onScore10Changed,
              validator: (String? value) {
                final String trimmed = value?.trim() ?? '';
                if (trimmed.isEmpty) return null;
                final double? val = double.tryParse(
                  trimmed.replaceAll(',', '.'),
                );
                if (val == null || val < 0.0 || val > 10.0) {
                  return 'Nhập điểm từ 0.0 đến 10.0';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final GradeTier tier in currentChoices)
                  ChoiceChip(
                    label: Text(
                      '${tier.letter} (${tier.gpa4.toStringAsFixed(1)})',
                    ),
                    selected:
                        _currentLetter.toUpperCase() ==
                        tier.letter.toUpperCase(),
                    onSelected: (_) => _onSelectCurrentTier(tier),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Mục tiêu học lại',
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final GradeTier tier in targetChoices)
                  ChoiceChip(
                    label: Text(
                      '${tier.letter} (${tier.gpa4.toStringAsFixed(1)})',
                    ),
                    selected:
                        _targetLetter.toUpperCase() ==
                        tier.letter.toUpperCase(),
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _targetLetter = tier.letter;
                        _targetGpa4 = tier.gpa4;
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 18),
            PrimaryGradientButton(
              label: _isEditing
                  ? 'Lưu thay đổi'
                  : 'Xếp hạng độ bật +ΔGPA ngay',
              leadingIcon: _isEditing
                  ? Icons.check_rounded
                  : Icons.trending_up_rounded,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
