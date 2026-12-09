import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/primary_gradient_button.dart';
import 'package:flexgpa/core/widgets/screen_help_sheet.dart';
import 'package:flexgpa/domain/models/term_course.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Output payload returned by [AddEditCourseSheet].
class CourseSheetResult {
  const CourseSheetResult({
    required this.name,
    this.courseCode,
    required this.credits,
    required this.inputMode,
    required this.processWeight,
    this.processScore,
    this.finalScore,
    this.directScore10,
  });

  final String name;
  final String? courseCode;
  final int credits;
  final CourseInputMode inputMode;
  final double processWeight;
  final double? processScore;
  final double? finalScore;
  final double? directScore10;
}

/// Opens a modal bottom sheet to create or edit a current-semester [TermCourse].
Future<CourseSheetResult?> showAddEditCourseSheet(
  BuildContext context, {
  TermCourse? initialCourse,
  required CourseInputMode defaultInputMode,
  required double defaultProcessWeight,
}) {
  return showModalBottomSheet<CourseSheetResult>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (BuildContext ctx) {
      return AddEditCourseSheet(
        initialCourse: initialCourse,
        defaultInputMode: defaultInputMode,
        defaultProcessWeight: defaultProcessWeight,
      );
    },
  );
}

class AddEditCourseSheet extends StatefulWidget {
  const AddEditCourseSheet({
    super.key,
    this.initialCourse,
    required this.defaultInputMode,
    required this.defaultProcessWeight,
  });

  final TermCourse? initialCourse;
  final CourseInputMode defaultInputMode;
  final double defaultProcessWeight;

  @override
  State<AddEditCourseSheet> createState() => _AddEditCourseSheetState();
}

class _AddEditCourseSheetState extends State<AddEditCourseSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _codeCtrl;
  late final TextEditingController _customWeightCtrl;
  late final TextEditingController _processCtrl;
  late final TextEditingController _finalCtrl;
  late final TextEditingController _directCtrl;

  late int _credits;
  late CourseInputMode _inputMode;
  late double _processWeight;
  bool _showCustomWeightInput = false;

  bool get _isEditing => widget.initialCourse != null;

  @override
  void initState() {
    super.initState();
    final TermCourse? c = widget.initialCourse;
    _nameCtrl = TextEditingController(text: c?.name ?? '');
    _codeCtrl = TextEditingController(text: c?.courseCode ?? '');
    _credits = (c?.credits ?? 3).clamp(1, 10);
    _inputMode = c?.inputMode ?? widget.defaultInputMode;
    _processWeight = (c?.processWeight ?? widget.defaultProcessWeight).clamp(
      0.05,
      0.95,
    );
    _showCustomWeightInput =
        (_processWeight - 0.50).abs() > 0.005 &&
        (_processWeight - 0.40).abs() > 0.005 &&
        (_processWeight - 0.30).abs() > 0.005;

    _customWeightCtrl = TextEditingController(
      text: (_processWeight * 100).round().toString(),
    );
    _processCtrl = TextEditingController(
      text: _formatScore(c?.processScore),
    );
    _finalCtrl = TextEditingController(text: _formatScore(c?.finalScore));
    _directCtrl = TextEditingController(
      text: _formatScore(c?.directScore10),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _customWeightCtrl.dispose();
    _processCtrl.dispose();
    _finalCtrl.dispose();
    _directCtrl.dispose();
    super.dispose();
  }

  static String _formatScore(double? score) {
    if (score == null) return '';
    return score
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  static double? _parseOptionalScore(String raw) {
    final String normalized = raw.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    return double.tryParse(normalized);
  }

  static String? _validateOptionalScore(String? raw) {
    final String trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final double? val = _parseOptionalScore(trimmed);
    if (val == null || val < 0.0 || val > 10.0) {
      return 'Nhập điểm từ 0.0 đến 10.0';
    }
    return null;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    double effectiveWeight = _processWeight;
    if (_inputMode == CourseInputMode.component && _showCustomWeightInput) {
      final int? pct = int.tryParse(_customWeightCtrl.text.trim());
      if (pct != null && pct >= 5 && pct <= 95) {
        effectiveWeight = pct / 100.0;
      }
    }

    final String code = _codeCtrl.text.trim();
    Navigator.of(context).pop(
      CourseSheetResult(
        name: _nameCtrl.text.trim(),
        courseCode: code.isEmpty ? null : code,
        credits: _credits,
        inputMode: _inputMode,
        processWeight: effectiveWeight,
        processScore: _inputMode == CourseInputMode.component
            ? _parseOptionalScore(_processCtrl.text)
            : null,
        finalScore: _inputMode == CourseInputMode.component
            ? _parseOptionalScore(_finalCtrl.text)
            : null,
        directScore10: _inputMode == CourseInputMode.direct
            ? _parseOptionalScore(_directCtrl.text)
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;
    final int qtPct = (_processWeight * 100).round();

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
                    _isEditing ? 'Sửa môn học kỳ này' : 'Thêm môn học kỳ này',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                const ScreenHelpButton(topic: HelpTopic.addEditCourse),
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
                hintText: 'Ví dụ: Lập trình trên thiết bị di động',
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
                hintText: 'Ví dụ: CNT302',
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
              'Chế độ nhập điểm của môn',
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('⚖️ Thành phần')),
                    selected: _inputMode == CourseInputMode.component,
                    onSelected: (_) =>
                        setState(() => _inputMode = CourseInputMode.component),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('🎯 Nhập thẳng')),
                    selected: _inputMode == CourseInputMode.direct,
                    onSelected: (_) =>
                        setState(() => _inputMode = CourseInputMode.direct),
                  ),
                ),
              ],
            ),
            if (_inputMode == CourseInputMode.component) ...[
              const SizedBox(height: 12),
              Text(
                'Tỷ lệ điểm riêng ($qtPct% QT / ${100 - qtPct}% CK)',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final double w in <double>[0.50, 0.40, 0.30]) ...[
                      ChoiceChip(
                        label: Text(
                          '${(w * 100).round()}/${100 - (w * 100).round()}',
                        ),
                        selected:
                            !_showCustomWeightInput &&
                            (_processWeight - w).abs() < 0.005,
                        visualDensity: VisualDensity.compact,
                        onSelected: (_) {
                          setState(() {
                            _showCustomWeightInput = false;
                            _processWeight = w;
                            _customWeightCtrl.text =
                                (w * 100).round().toString();
                          });
                        },
                      ),
                      const SizedBox(width: 6),
                    ],
                    ChoiceChip(
                      label: const Text('⚙️ Tùy chỉnh %'),
                      selected: _showCustomWeightInput,
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) =>
                          setState(() => _showCustomWeightInput = true),
                    ),
                  ],
                ),
              ),
              if (_showCustomWeightInput) ...[
                const SizedBox(height: 10),
                TextFormField(
                  controller: _customWeightCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Phần trăm Quá trình (5 – 95%)',
                    suffixText: '% QT',
                  ),
                  validator: (String? value) {
                    if (!_showCustomWeightInput) return null;
                    final int? pct = int.tryParse(value?.trim() ?? '');
                    if (pct == null || pct < 5 || pct > 95) {
                      return 'Nhập từ 5 đến 95%';
                    }
                    return null;
                  },
                  onChanged: (String value) {
                    final int? pct = int.tryParse(value.trim());
                    if (pct != null && pct >= 5 && pct <= 95) {
                      setState(() => _processWeight = pct / 100.0);
                    }
                  },
                ),
              ],
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _processCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Điểm QT',
                        hintText: '8.5',
                      ),
                      validator: _validateOptionalScore,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _finalCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Điểm CK',
                        hintText: 'Để trống = Gợi ý',
                      ),
                      validator: _validateOptionalScore,
                    ),
                  ),
                ],
              ),
            ] else ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _directCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                decoration: const InputDecoration(
                  labelText: 'Điểm tổng kết hệ 10 (tùy chọn)',
                  hintText: 'Ví dụ: 8.8',
                ),
                validator: _validateOptionalScore,
              ),
            ],
            const SizedBox(height: 18),
            PrimaryGradientButton(
              label: _isEditing ? 'Lưu thay đổi' : 'Thêm môn vào kỳ này',
              leadingIcon: _isEditing
                  ? Icons.check_rounded
                  : Icons.add_circle_outline_rounded,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
