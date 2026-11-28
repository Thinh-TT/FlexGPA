import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/flex_card.dart';
import 'package:flexgpa/core/widgets/grade_badge.dart';
import 'package:flexgpa/domain/models/exam_schedule.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/domain/models/grade_tier.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/domain/models/term_course.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Current-semester course card supporting inline edits in Component or Direct mode,
/// independent mode/ratio switching, minimum final-exam score hints, and swipe-to-delete.
class TermCourseCard extends StatefulWidget {
  const TermCourseCard({
    super.key,
    required this.course,
    required this.scoreResult,
    required this.activeScale,
    required this.defaultProcessWeight,
    required this.onProcessScoreChanged,
    required this.onFinalScoreChanged,
    required this.onDirectScoreChanged,
    required this.onSwitchModeAndWeight,
    required this.onEditDetails,
    required this.onDelete,
    this.onAddToRetake,
    this.linkedUpcomingExam,
    this.onTapExamShortcut,
  });

  final TermCourse course;
  final CourseScoreResult? scoreResult;
  final GradingScale? activeScale;
  final double? defaultProcessWeight;
  final ValueChanged<double?> onProcessScoreChanged;
  final ValueChanged<double?> onFinalScoreChanged;
  final ValueChanged<double?> onDirectScoreChanged;
  final void Function(CourseInputMode mode, double? processWeight)
  onSwitchModeAndWeight;
  final VoidCallback onEditDetails;
  final VoidCallback onDelete;
  final ValueChanged<CourseScoreResult>? onAddToRetake;
  final ExamSchedule? linkedUpcomingExam;
  final VoidCallback? onTapExamShortcut;

  @override
  State<TermCourseCard> createState() => _TermCourseCardState();
}

class _TermCourseCardState extends State<TermCourseCard> {
  late final TextEditingController _processCtrl;
  late final TextEditingController _finalCtrl;
  late final TextEditingController _directCtrl;

  late final FocusNode _processFocus;
  late final FocusNode _finalFocus;
  late final FocusNode _directFocus;

  String? _processError;
  String? _finalError;
  String? _directError;

  @override
  void initState() {
    super.initState();
    _processCtrl = TextEditingController(
      text: _formatScore(widget.course.processScore),
    );
    _finalCtrl = TextEditingController(
      text: _formatScore(widget.course.finalScore),
    );
    _directCtrl = TextEditingController(
      text: _formatScore(widget.course.directScore10),
    );
    _processFocus = FocusNode();
    _finalFocus = FocusNode();
    _directFocus = FocusNode();
  }

  @override
  void didUpdateWidget(covariant TermCourseCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.course.id != widget.course.id) {
      _processCtrl.text = _formatScore(widget.course.processScore);
      _finalCtrl.text = _formatScore(widget.course.finalScore);
      _directCtrl.text = _formatScore(widget.course.directScore10);
      _processError = null;
      _finalError = null;
      _directError = null;
      return;
    }

    _syncIfUnfocused(
      controller: _processCtrl,
      focusNode: _processFocus,
      value: widget.course.processScore,
    );
    _syncIfUnfocused(
      controller: _finalCtrl,
      focusNode: _finalFocus,
      value: widget.course.finalScore,
    );
    _syncIfUnfocused(
      controller: _directCtrl,
      focusNode: _directFocus,
      value: widget.course.directScore10,
    );
  }

  @override
  void dispose() {
    _processCtrl.dispose();
    _finalCtrl.dispose();
    _directCtrl.dispose();
    _processFocus.dispose();
    _finalFocus.dispose();
    _directFocus.dispose();
    super.dispose();
  }

  static String _formatScore(double? score) {
    if (score == null) return '';
    if ((score - score.roundToDouble()).abs() < 1e-6) {
      return score.toStringAsFixed(1);
    }
    return score
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  static void _syncIfUnfocused({
    required TextEditingController controller,
    required FocusNode focusNode,
    required double? value,
  }) {
    if (focusNode.hasFocus) return;
    final double? currentParsed = _parseNormalized(controller.text);
    if (value == null && controller.text.trim().isEmpty) return;
    if (value != null &&
        currentParsed != null &&
        (currentParsed - value).abs() < 1e-6) {
      return;
    }
    controller.text = _formatScore(value);
  }

  static double? _parseNormalized(String raw) {
    final String normalized = raw.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    return double.tryParse(normalized);
  }

  void _handleScoreInput({
    required String raw,
    required void Function(String? err) setError,
    required ValueChanged<double?> onValidChange,
  }) {
    final String trimmed = raw.trim();
    if (trimmed.isEmpty) {
      setError(null);
      onValidChange(null);
      return;
    }

    final String normalized = trimmed.replaceAll(',', '.');
    if (normalized == '.' || normalized.endsWith('.')) {
      // Allow intermediate typing like "8." without flashing an error.
      final double? partial = double.tryParse(
        normalized == '.' ? '0' : normalized.substring(0, normalized.length - 1),
      );
      if (partial != null && partial >= 0.0 && partial <= 10.0) {
        setError(null);
        return;
      }
    }

    final double? parsed = double.tryParse(normalized);
    if (parsed == null) {
      setError('Số không hợp lệ');
      return;
    }
    if (parsed < 0.0 || parsed > 10.0) {
      setError('Từ 0.0 – 10.0');
      return;
    }

    setError(null);
    onValidChange(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;
    final TermCourse course = widget.course;
    final CourseScoreResult? res = widget.scoreResult;

    final String subtitle = course.courseCode != null
        ? '${course.credits} Tín chỉ • Mã HP: ${course.courseCode}'
        : '${course.credits} Tín chỉ';

    final int qtPct = (course.processWeight * 100).round();
    final int ckPct = 100 - qtPct;

    return Dismissible(
      key: ValueKey<String>('dismiss_term_${course.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Xóa môn',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onErrorContainer,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.delete_outline_rounded, color: scheme.onErrorContainer),
          ],
        ),
      ),
      onDismissed: (_) => widget.onDelete(),
      child: FlexCard(
        padding: const EdgeInsets.all(AppConstants.spaceMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        course.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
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
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                _CourseModePillMenu(
                  course: course,
                  defaultProcessWeight: widget.defaultProcessWeight,
                  onSelected: widget.onSwitchModeAndWeight,
                ),
                PopupMenuButton<String>(
                  tooltip: 'Tùy chọn môn học',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  icon: Icon(
                    Icons.more_vert_rounded,
                    size: 20,
                    color: scheme.onSurfaceVariant,
                  ),
                  onSelected: (String action) {
                    if (action == 'edit') {
                      widget.onEditDetails();
                    } else if (action == 'delete') {
                      widget.onDelete();
                    }
                  },
                  itemBuilder: (BuildContext ctx) => const <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 18),
                          SizedBox(width: 8),
                          Text('Sửa môn học'),
                        ],
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline_rounded, size: 18),
                          SizedBox(width: 8),
                          Text('Xóa môn'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (course.inputMode == CourseInputMode.component) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _ScoreFieldBox(
                      label: 'Quá trình ($qtPct%)',
                      controller: _processCtrl,
                      focusNode: _processFocus,
                      errorText: _processError,
                      helperText: course.applyHalfRounding
                          ? _halfRoundingHelper(
                              raw: course.processScore,
                              effective: res?.effectiveProcessScore,
                            )
                          : null,
                      onChanged: (String value) {
                        _handleScoreInput(
                          raw: value,
                          setError: (String? e) =>
                              setState(() => _processError = e),
                          onValidChange: widget.onProcessScoreChanged,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ScoreFieldBox(
                      label: 'Thi Cuối kỳ ($ckPct%)',
                      controller: _finalCtrl,
                      focusNode: _finalFocus,
                      errorText: _finalError,
                      helperText: course.applyHalfRounding
                          ? _halfRoundingHelper(
                              raw: course.finalScore,
                              effective: res?.effectiveFinalScore,
                            )
                          : null,
                      onChanged: (String value) {
                        _handleScoreInput(
                          raw: value,
                          setError: (String? e) =>
                              setState(() => _finalError = e),
                          onValidChange: widget.onFinalScoreChanged,
                        );
                      },
                    ),
                  ),
                ],
              ),
              if (res?.isBelowFinalFailureThreshold == true ||
                  (widget.activeScale == null &&
                      course.finalScore != null &&
                      course.finalScore! < 3.0)) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: flex.gradeWarningBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 15,
                        color: flex.gradeWarningColor,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Lưu ý: Nhiều trường quy định điểm liệt CK < 3.0',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: flex.gradeWarningColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (course.processScore != null && course.finalScore == null) ...[
                const SizedBox(height: 10),
                _FinalExamHintSection(
                  activeScale: widget.activeScale,
                  hints: res?.finalExamHints ?? const <FinalExamHint>[],
                ),
              ],
            ] else ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: flex.subtleSurface,
                  borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
                  border: Border.all(
                    color: _directError != null
                        ? scheme.error
                        : flex.cardBorder,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ĐIỂM TỔNG KẾT HỌC PHẦN',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _directError ?? 'Thang điểm 10 (Ví dụ: 8.8)',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: _directError != null
                                  ? scheme.error
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 96,
                      child: TextField(
                        controller: _directCtrl,
                        focusNode: _directFocus,
                        textAlign: TextAlign.center,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                        ],
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                        decoration: InputDecoration(
                          hintText: '0.0',
                          isDense: true,
                          filled: true,
                          fillColor: flex.cardSurface,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 10,
                          ),
                        ),
                        onChanged: (String value) {
                          _handleScoreInput(
                            raw: value,
                            setError: (String? e) =>
                                setState(() => _directError = e),
                            onValidChange: widget.onDirectScoreChanged,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
            _CourseFooterStatus(
              course: course,
              activeScale: widget.activeScale,
              scoreResult: res,
              onAddToRetake: widget.onAddToRetake,
            ),
            if (widget.onTapExamShortcut != null) ...[
              const SizedBox(height: 8),
              _CourseExamShortcutStrip(
                linkedExam: widget.linkedUpcomingExam,
                onTap: widget.onTapExamShortcut!,
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _halfRoundingHelper({double? raw, double? effective}) {
    if (raw != null &&
        effective != null &&
        (raw - effective).abs() > 0.005) {
      return 'Làm tròn 0.5 → ${effective.toStringAsFixed(1)}';
    }
    return 'Làm tròn 0.5';
  }
}

class _CourseModePillMenu extends StatelessWidget {
  const _CourseModePillMenu({
    required this.course,
    required this.defaultProcessWeight,
    required this.onSelected,
  });

  final TermCourse course;
  final double? defaultProcessWeight;
  final void Function(CourseInputMode mode, double? processWeight) onSelected;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDirect = course.inputMode == CourseInputMode.direct;

    final String label = isDirect
        ? '🎯 Nhập thẳng'
        : 'Tỷ lệ ${course.weightRatioLabel}';

    return PopupMenuButton<String>(
      tooltip: 'Đổi chế độ / tỷ lệ riêng cho môn này',
      onSelected: (String choice) {
        HapticFeedback.selectionClick();
        switch (choice) {
          case 'direct':
            onSelected(CourseInputMode.direct, null);
          case '50':
            onSelected(CourseInputMode.component, 0.50);
          case '40':
            onSelected(CourseInputMode.component, 0.40);
          case '30':
            onSelected(CourseInputMode.component, 0.30);
          case 'default_component':
            onSelected(
              CourseInputMode.component,
              defaultProcessWeight ?? course.processWeight,
            );
        }
      },
      itemBuilder: (BuildContext ctx) => <PopupMenuEntry<String>>[
        if (isDirect)
          PopupMenuItem<String>(
            value: 'default_component',
            child: Text(
              '⚖️ Thành phần (${((defaultProcessWeight ?? course.processWeight) * 100).round()}/${100 - ((defaultProcessWeight ?? course.processWeight) * 100).round()})',
            ),
          ),
        const PopupMenuItem<String>(
          value: '50',
          child: Text('⚖️ Thành phần 50% - 50%'),
        ),
        const PopupMenuItem<String>(
          value: '40',
          child: Text('⚖️ Thành phần 40% - 60%'),
        ),
        const PopupMenuItem<String>(
          value: '30',
          child: Text('⚖️ Thành phần 30% - 70%'),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'direct',
          child: Text('🎯 Nhập thẳng (Hệ 10)'),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: scheme.primaryContainer.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: scheme.primary.withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.arrow_drop_down_rounded,
              size: 16,
              color: scheme.primary,
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreFieldBox extends StatelessWidget {
  const _ScoreFieldBox({
    required this.label,
    required this.controller,
    required this.focusNode,
    required this.errorText,
    required this.helperText,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final FocusNode focusNode;
  final String? errorText;
  final String? helperText;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: flex.subtleSurface,
        borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
        border: Border.all(
          color: errorText != null ? scheme.error : flex.cardBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            focusNode: focusNode,
            textAlign: TextAlign.center,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
            decoration: InputDecoration(
              hintText: '--',
              isDense: true,
              filled: true,
              fillColor: flex.cardSurface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 9,
              ),
            ),
            onChanged: onChanged,
          ),
          if (errorText != null) ...[
            const SizedBox(height: 4),
            Text(
              errorText!,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ] else if (helperText != null) ...[
            const SizedBox(height: 4),
            Text(
              helperText!,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FinalExamHintSection extends StatelessWidget {
  const _FinalExamHintSection({
    required this.activeScale,
    required this.hints,
  });

  final GradingScale? activeScale;
  final List<FinalExamHint> hints;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    if (activeScale == null) {
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: scheme.primaryContainer.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          '💡 Đã có điểm QT! Chọn thang điểm trường để xem điểm thi cuối kỳ tối thiểu đạt A / B+ / B.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    final List<FinalExamHint> curated = _selectHighlightHints(
      hints,
      activeScale!,
    );
    if (curated.isEmpty) return const SizedBox.shrink();

    final String lowestPassLetter = activeScale!.lowestPassingTier.letter;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.32),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: scheme.primary.withValues(alpha: 0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.tips_and_updates_rounded,
                size: 15,
                color: scheme.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Cần thi cuối kỳ tối thiểu để đạt:',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final FinalExamHint hint in curated)
                _FinalHintChip(
                  hint: hint,
                  isLowestPassing: hint.targetTier.letter == lowestPassLetter,
                  flex: flex,
                ),
            ],
          ),
        ],
      ),
    );
  }

  static List<FinalExamHint> _selectHighlightHints(
    List<FinalExamHint> allHints,
    GradingScale scale,
  ) {
    if (allHints.isEmpty) return const <FinalExamHint>[];
    final String lowestLetter = scale.lowestPassingTier.letter.toUpperCase();
    const List<String> preferred = <String>['A+', 'A', 'B+', 'B', 'C'];
    final List<FinalExamHint> picked = <FinalExamHint>[];

    for (final String letter in preferred) {
      for (final FinalExamHint hint in allHints) {
        if (hint.targetTier.letter.toUpperCase() == letter) {
          picked.add(hint);
          break;
        }
      }
      if (picked.length >= 4) break;
    }

    final bool hasLowest = picked.any(
      (FinalExamHint h) => h.targetTier.letter.toUpperCase() == lowestLetter,
    );
    if (!hasLowest) {
      for (final FinalExamHint hint in allHints) {
        if (hint.targetTier.letter.toUpperCase() == lowestLetter) {
          picked.add(hint);
          break;
        }
      }
    }

    return picked.isNotEmpty ? picked : allHints.take(4).toList();
  }
}

class _FinalHintChip extends StatelessWidget {
  const _FinalHintChip({
    required this.hint,
    required this.isLowestPassing,
    required this.flex,
  });

  final FinalExamHint hint;
  final bool isLowestPassing;
  final FlexThemeExtension flex;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    final String prefix = isLowestPassing
        ? 'Qua môn (${hint.targetTier.letter})'
        : hint.targetTier.letter;

    final String statusText;
    final Color textColor;
    final Color bgColor;

    if (hint.alreadyGuaranteed) {
      statusText = '$prefix: Đã chắc ✓';
      textColor = flex.gradeSafeColor;
      bgColor = flex.gradeSafeBg;
    } else if (hint.isImpossible) {
      statusText = '$prefix: Khó đạt';
      textColor = flex.gradeDangerColor;
      bgColor = flex.gradeDangerBg;
    } else {
      statusText = '$prefix: ≥ ${hint.requiredFinalScore.toStringAsFixed(1)}';
      textColor = scheme.onSurface;
      bgColor = flex.cardSurface;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: hint.isImpossible
              ? flex.gradeDangerColor.withValues(alpha: 0.3)
              : flex.cardBorder,
        ),
      ),
      child: Text(
        statusText,
        style: theme.textTheme.labelSmall?.copyWith(
          color: textColor,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _CourseFooterStatus extends StatelessWidget {
  const _CourseFooterStatus({
    required this.course,
    required this.activeScale,
    required this.scoreResult,
    this.onAddToRetake,
  });

  final TermCourse course;
  final GradingScale? activeScale;
  final CourseScoreResult? scoreResult;
  final ValueChanged<CourseScoreResult>? onAddToRetake;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    if (activeScale == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: flex.subtleSurface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          course.hasScore
              ? 'Đã lưu điểm — Chọn thang điểm trường để quy đổi chữ & hệ 4'
              : 'Chờ nhập điểm — Chưa tính vào GPA kỳ này',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      );
    }

    final CourseScoreResult? res = scoreResult;
    if (res == null || !res.hasFinalGrade || res.gradeTier == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: flex.subtleSurface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              Icons.hourglass_empty_rounded,
              size: 15,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Chờ nhập điểm — Chưa tính vào mẫu số GPA kỳ này',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final GradeTier tier = res.gradeTier!;
    final double score10 = res.finalScore10 ?? 0.0;
    final double? impact = res.cumulativeGpaImpact;

    final (Color fgColor, Color bgColor, IconData icon) = tier.isFail
        ? (flex.gradeDangerColor, flex.gradeDangerBg, Icons.error_outline_rounded)
        : tier.isConditionalPass
        ? (
            flex.gradeWarningColor,
            flex.gradeWarningBg,
            Icons.warning_amber_rounded,
          )
        : (
            flex.gradeSafeColor,
            flex.gradeSafeBg,
            Icons.check_circle_outline_rounded,
          );

    final String summaryText = course.inputMode == CourseInputMode.direct
        ? 'Quy đổi: ${tier.letter} (${tier.gpa4.toStringAsFixed(1)} - ${tier.classificationLabel})'
        : 'Điểm TK: ${score10.toStringAsFixed(1)} • ${tier.letter} (${tier.gpa4.toStringAsFixed(1)} - ${tier.classificationLabel})';

    final String? impactText = impact == null
        ? null
        : '${impact >= 0 ? '+' : ''}${impact.toStringAsFixed(2)} GPA';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(icon, size: 17, color: fgColor),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  summaryText,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: fgColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (impactText != null) ...[
                const SizedBox(width: 6),
                GradeBadge(
                  label: impactText,
                  tone: impact! >= 0
                      ? GradeBadgeTone.safe
                      : GradeBadgeTone.danger,
                  compact: true,
                ),
              ],
            ],
          ),
        ),
        if ((tier.isConditionalPass || tier.isFail) &&
            onAddToRetake != null) ...[
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: const Size(0, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: () => onAddToRetake!(res),
              icon: const Icon(Icons.autorenew_rounded, size: 15),
              label: Text(
                'Đưa môn ${tier.letter} vào Cải thiện',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _CourseExamShortcutStrip extends StatelessWidget {
  const _CourseExamShortcutStrip({
    required this.linkedExam,
    required this.onTap,
  });

  final ExamSchedule? linkedExam;
  final VoidCallback onTap;

  static String _formatCountdownLabel(ExamSchedule exam) {
    final Duration remaining = exam.examDateTime.difference(DateTime.now());
    final String timePart;
    if (remaining.inDays >= 1) {
      timePart = 'Thi còn ${remaining.inDays} ngày';
    } else if (remaining.inHours >= 1) {
      timePart = 'Thi còn ${remaining.inHours} giờ';
    } else {
      timePart = 'Sắp thi hôm nay';
    }
    if (exam.room.trim().isNotEmpty && exam.room.trim() != 'Phòng chưa xếp') {
      return '$timePart • ${exam.room.trim()}';
    }
    return timePart;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;
    final ExamSchedule? exam = linkedExam;

    if (exam != null) {
      final bool isUrgent =
          exam.examDateTime.difference(DateTime.now()).inDays <= 3;
      final Color accent = isUrgent ? flex.gradeWarningColor : scheme.primary;
      final Color bg = isUrgent
          ? flex.gradeWarningBg
          : scheme.primaryContainer.withValues(alpha: 0.35);

      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: accent.withValues(alpha: 0.25)),
            ),
            child: Row(
              children: [
                Icon(Icons.alarm_rounded, size: 15, color: accent),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _formatCountdownLabel(exam),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'Xem lịch →',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: onTap,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          minimumSize: const Size(0, 30),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        icon: Icon(
          Icons.event_note_outlined,
          size: 15,
          color: scheme.primary,
        ),
        label: Text(
          'Đặt lịch thi',
          style: theme.textTheme.labelSmall?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
