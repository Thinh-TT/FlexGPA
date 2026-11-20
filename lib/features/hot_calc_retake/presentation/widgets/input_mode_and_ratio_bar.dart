import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/domain/models/term_course.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Default input mode segmented toggle (Component vs Direct) + neutral quick ratio chips
/// + custom percentage weight dialog and optional bulk-apply trigger.
class InputModeAndRatioBar extends StatelessWidget {
  const InputModeAndRatioBar({
    super.key,
    required this.selectedMode,
    required this.defaultProcessWeight,
    required this.semesterLabel,
    required this.scoredCourseCount,
    required this.totalCourseCount,
    required this.showBulkApplyButton,
    required this.hasEnteredTermScores,
    required this.onModeChanged,
    required this.onRatioSelected,
    required this.onApplyToAllCourses,
  });

  final CourseInputMode selectedMode;
  final double? defaultProcessWeight;
  final String semesterLabel;
  final int scoredCourseCount;
  final int totalCourseCount;
  final bool showBulkApplyButton;
  final bool hasEnteredTermScores;
  final ValueChanged<CourseInputMode> onModeChanged;
  final ValueChanged<double> onRatioSelected;
  final VoidCallback onApplyToAllCourses;

  static const List<double> _presetWeights = <double>[0.50, 0.40, 0.30];

  bool get _isCustomWeightSelected {
    final double? qt = defaultProcessWeight;
    if (qt == null) return false;
    for (final double preset in _presetWeights) {
      if ((qt - preset).abs() < 0.005) return false;
    }
    return true;
  }

  String? get _ratioLabel {
    final double? qt = defaultProcessWeight;
    if (qt == null) return null;
    final int qtPct = (qt * 100).round();
    return '$qtPct/${100 - qtPct}';
  }

  Future<void> _openCustomWeightDialog(BuildContext context) async {
    final int initialQtPct = defaultProcessWeight != null
        ? (defaultProcessWeight! * 100).round()
        : 50;
    final int? customPct = await showDialog<int>(
      context: context,
      builder: (BuildContext ctx) =>
          _CustomWeightDialog(initialProcessPct: initialQtPct),
    );
    if (customPct != null) {
      onRatioSelected(customPct / 100.0);
    }
  }

  Future<void> _handleBulkApply(BuildContext context) async {
    if (!hasEnteredTermScores) {
      onApplyToAllCourses();
      return;
    }

    final String modeSummary = selectedMode == CourseInputMode.direct
        ? 'Nhập thẳng điểm tổng kết'
        : 'Điểm thành phần (${_ratioLabel ?? "50/50"})';

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: const Text('Áp dụng cho toàn bộ học kỳ?'),
          content: Text(
            'Chuyển toàn bộ $totalCourseCount môn hiện tại sang chế độ "$modeSummary"?\n\nCác con số bạn đã nhập sẵn trên từng môn vẫn được giữ lại.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Áp dụng'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      onApplyToAllCourses();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    final String componentLabel = _ratioLabel != null
        ? '⚖️ Thành phần ($_ratioLabel)'
        : '⚖️ Điểm thành phần';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.edit_document, size: 20, color: scheme.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Nhập điểm môn học kỳ này',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: flex.subtleSurface,
                borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                border: Border.all(color: flex.cardBorder),
              ),
              child: Text(
                totalCourseCount > 0
                    ? '$scoredCourseCount/$totalCourseCount Môn'
                    : semesterLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: flex.subtleSurface,
            borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
            border: Border.all(color: flex.cardBorder),
          ),
          child: Row(
            children: [
              Expanded(
                child: _SegmentButton(
                  label: componentLabel,
                  isSelected: selectedMode == CourseInputMode.component,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onModeChanged(CourseInputMode.component);
                  },
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: _SegmentButton(
                  label: '🎯 Nhập thẳng',
                  isSelected: selectedMode == CourseInputMode.direct,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onModeChanged(CourseInputMode.direct);
                  },
                ),
              ),
            ],
          ),
        ),
        if (selectedMode == CourseInputMode.component) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final double qt in _presetWeights)
                _RatioChip(
                  label:
                      '${(qt * 100).round()}% - ${100 - (qt * 100).round()}%',
                  isSelected:
                      defaultProcessWeight != null &&
                      (defaultProcessWeight! - qt).abs() < 0.005,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onRatioSelected(qt);
                  },
                ),
              _RatioChip(
                label: _isCustomWeightSelected
                    ? '⚙️ ${_ratioLabel!.replaceAll('/', '% - ')}%'
                    : '⚙️ Tùy chỉnh',
                isSelected: _isCustomWeightSelected,
                onTap: () {
                  HapticFeedback.selectionClick();
                  _openCustomWeightDialog(context);
                },
              ),
            ],
          ),
          if (defaultProcessWeight == null) ...[
            const SizedBox(height: 6),
            Text(
              'Chọn nhanh tỷ lệ QT/CK mặc định cho môn mới hoặc giữ tùy chọn trên từng môn.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
        if (showBulkApplyButton) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                minimumSize: const Size(0, 34),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: () => _handleBulkApply(context),
              icon: const Icon(Icons.sync_rounded, size: 16),
              label: Text(
                selectedMode == CourseInputMode.direct
                    ? 'Áp dụng Nhập thẳng cho cả $totalCourseCount môn'
                    : 'Áp dụng ${_ratioLabel ?? "50/50"} cho cả $totalCourseCount môn',
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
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

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? scheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: theme.textTheme.labelMedium?.copyWith(
                color: isSelected ? scheme.onPrimary : scheme.onSurfaceVariant,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                letterSpacing: 0.1,
              ),
            ),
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
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;
    final bool isDark = theme.brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusFull),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            color: isSelected
                ? scheme.primary.withValues(alpha: isDark ? 0.22 : 0.12)
                : flex.cardSurface,
            borderRadius: BorderRadius.circular(AppConstants.radiusFull),
            border: Border.all(
              color: isSelected ? scheme.primary : flex.cardBorder,
              width: isSelected ? 1.4 : 1.0,
            ),
          ),
          child: Text(
            isSelected ? '✓ $label' : label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: isSelected ? scheme.primary : scheme.onSurfaceVariant,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              letterSpacing: 0.1,
            ),
          ),
        ),
      ),
    );
  }
}

class _CustomWeightDialog extends StatefulWidget {
  const _CustomWeightDialog({required this.initialProcessPct});

  final int initialProcessPct;

  @override
  State<_CustomWeightDialog> createState() => _CustomWeightDialogState();
}

class _CustomWeightDialogState extends State<_CustomWeightDialog> {
  late final TextEditingController _ctrl;
  String? _error;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialProcessPct.toString());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  int? get _parsedQt => int.tryParse(_ctrl.text.trim());

  void _submit() {
    final int? qt = _parsedQt;
    if (qt == null || qt < 5 || qt > 95) {
      setState(() => _error = 'Nhập số nguyên từ 5% đến 95%');
      return;
    }
    Navigator.of(context).pop(qt);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final int? qt = _parsedQt;
    final int? ck = (qt != null && qt >= 5 && qt <= 95) ? 100 - qt : null;

    return AlertDialog(
      title: const Text('Tỷ lệ điểm thành phần'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _ctrl,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: 'Phần trăm Quá trình (5 – 95%)',
              suffixText: '%',
              errorText: _error,
            ),
            onChanged: (_) => setState(() => _error = null),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 12),
          Text(
            ck != null
                ? 'Tự động tính: Quá trình $qt% — Cuối kỳ $ck%'
                : 'Nhập từ 5 đến 95 để tự động suy ra % Cuối kỳ',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Hủy'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Lưu tỷ lệ')),
      ],
    );
  }
}
