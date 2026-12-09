import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/widgets/primary_gradient_button.dart';
import 'package:flexgpa/core/widgets/screen_help_sheet.dart';
import 'package:flexgpa/data/preferences/app_settings_repository.dart';
import 'package:flexgpa/domain/models/quick_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Identifies which of the 4 core metrics the user tapped to edit.
enum QuickMetricField {
  totalProgramCredits,
  accumulatedCredits,
  currentGpa,
  nextTermCredits,
}

/// Opens a modal bottom sheet for editing the 4 foundational GPA metrics.
Future<void> showQuickMetricEditSheet(
  BuildContext context, {
  required QuickMetricField initialField,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (BuildContext ctx) {
      return QuickMetricEditSheet(initialField: initialField);
    },
  );
}

/// Modal form editing Total Credits, Accumulated Credits, Current GPA, and Next Term Credits.
class QuickMetricEditSheet extends ConsumerStatefulWidget {
  const QuickMetricEditSheet({super.key, required this.initialField});

  final QuickMetricField initialField;

  @override
  ConsumerState<QuickMetricEditSheet> createState() =>
      _QuickMetricEditSheetState();
}

class _QuickMetricEditSheetState extends ConsumerState<QuickMetricEditSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _totalCtrl;
  late final TextEditingController _accCtrl;
  late final TextEditingController _gpaCtrl;
  late final TextEditingController _nextCtrl;

  String? _crossFieldWarning;

  @override
  void initState() {
    super.initState();
    final QuickProfile profile = ref.read(quickProfileProvider);
    _totalCtrl = TextEditingController(
      text: profile.totalProgramCredits.toString(),
    );
    _accCtrl = TextEditingController(
      text: profile.accumulatedCredits.toString(),
    );
    _gpaCtrl = TextEditingController(
      text: profile.currentGpa.toStringAsFixed(2),
    );
    _nextCtrl = TextEditingController(
      text: profile.nextTermCredits.toString(),
    );
  }

  @override
  void dispose() {
    _totalCtrl.dispose();
    _accCtrl.dispose();
    _gpaCtrl.dispose();
    _nextCtrl.dispose();
    super.dispose();
  }

  static double? _parseDecimal(String raw) {
    final String normalized = raw.trim().replaceAll(',', '.');
    return double.tryParse(normalized);
  }

  void _applyFreshmanPreset() {
    setState(() {
      _accCtrl.text = '0';
      _gpaCtrl.text = '0.00';
      _crossFieldWarning = null;
    });
  }

  void _bumpTotalCreditsToMatchAcc() {
    final int? acc = int.tryParse(_accCtrl.text.trim());
    if (acc == null) return;
    setState(() {
      _totalCtrl.text = acc.clamp(30, 250).toString();
      _crossFieldWarning = null;
    });
  }

  Future<void> _submit() async {
    setState(() => _crossFieldWarning = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final int total = int.parse(_totalCtrl.text.trim());
    final int acc = int.parse(_accCtrl.text.trim());
    final double gpa = _parseDecimal(_gpaCtrl.text)!;
    final int next = int.parse(_nextCtrl.text.trim());

    if (acc > total) {
      setState(() {
        _crossFieldWarning =
            'TC đã tích lũy ($acc) không thể lớn hơn Tổng TC khóa ($total).';
      });
      return;
    }

    await ref
        .read(quickProfileProvider.notifier)
        .updateCoreMetrics(
          totalProgramCredits: total,
          accumulatedCredits: acc,
          currentGpa: gpa,
          nextTermCredits: next,
        );

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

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
                    'Cập nhật 4 chỉ số nền tảng',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                const ScreenHelpButton(topic: HelpTopic.quickMetrics),
                IconButton(
                  tooltip: 'Đóng',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _applyFreshmanPreset,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                icon: const Icon(Icons.bolt_rounded, size: 16),
                label: const Text('Năm nhất (0 TC)'),
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _totalCtrl,
              autofocus:
                  widget.initialField == QuickMetricField.totalProgramCredits,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '1. Tổng số tín chỉ toàn khóa (30 – 250)',
                suffixText: 'TC',
              ),
              validator: (String? value) {
                final int? v = int.tryParse(value?.trim() ?? '');
                if (v == null || v < 30 || v > 250) {
                  return 'Nhập số nguyên từ 30 đến 250 TC';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _accCtrl,
              autofocus:
                  widget.initialField == QuickMetricField.accumulatedCredits,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '2. Số tín chỉ đã tích lũy',
                suffixText: 'TC',
              ),
              validator: (String? value) {
                final int? v = int.tryParse(value?.trim() ?? '');
                if (v == null || v < 0 || v > 250) {
                  return 'Nhập số nguyên từ 0 trở lên';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _gpaCtrl,
              autofocus: widget.initialField == QuickMetricField.currentGpa,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: '3. GPA tích lũy hiện tại (0.00 – 4.00)',
                hintText: 'Ví dụ: 3.15 hoặc 3,15',
                suffixText: '/ 4.0',
              ),
              validator: (String? value) {
                final double? v = _parseDecimal(value ?? '');
                if (v == null || v < 0.0 || v > 4.0) {
                  return 'Nhập GPA hợp lệ từ 0.00 đến 4.00';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nextCtrl,
              autofocus:
                  widget.initialField == QuickMetricField.nextTermCredits,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '4. Đăng ký kỳ tới (1 – 30 TC)',
                suffixText: 'TC',
              ),
              validator: (String? value) {
                final int? v = int.tryParse(value?.trim() ?? '');
                if (v == null || v < 1 || v > 30) {
                  return 'Nhập số tín chỉ từ 1 đến 30';
                }
                return null;
              },
            ),
            if (_crossFieldWarning != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _crossFieldWarning!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onErrorContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: _bumpTotalCreditsToMatchAcc,
                      child: const Text('Tự động nâng Tổng TC khóa bằng TC tích lũy'),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            PrimaryGradientButton(
              label: 'Lưu & Tính chiến lược',
              leadingIcon: Icons.check_rounded,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
