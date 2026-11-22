import 'dart:async';

import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/domain/models/exam_schedule.dart';
import 'package:flexgpa/features/exam_schedule/presentation/exam_schedule_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

/// Modal bottom sheet for adding or editing an exam/project deadline.
Future<void> showAddEditExamSheet(
  BuildContext context, {
  ExamSchedule? exam,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext sheetCtx) {
      return AddEditExamSheet(exam: exam);
    },
  );
}

class AddEditExamSheet extends ConsumerStatefulWidget {
  const AddEditExamSheet({super.key, this.exam});

  final ExamSchedule? exam;

  @override
  ConsumerState<AddEditExamSheet> createState() => _AddEditExamSheetState();
}

class _AddEditExamSheetState extends ConsumerState<AddEditExamSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late TextEditingController _subjectNameCtrl;
  late TextEditingController _courseCodeCtrl;
  late TextEditingController _creditsCtrl;
  late TextEditingController _roomCtrl;
  late TextEditingController _customWeightCtrl;

  late DateTime _selectedDateTime;
  late String _selectedType;
  late String _selectedWeight;
  late bool _reminderEnabled;
  bool _isSaving = false;

  final List<String> _quickWeightPresets = [
    '50% CK',
    '30% GK',
    'Báo cáo Đồ án',
    'Thi Giữa Kỳ',
  ];

  @override
  void initState() {
    super.initState();
    final ExamSchedule? e = widget.exam;
    _subjectNameCtrl = TextEditingController(text: e?.subjectName ?? '');
    _courseCodeCtrl = TextEditingController(text: e?.courseCode ?? '');
    _creditsCtrl =
        TextEditingController(text: e?.credits != null ? '${e!.credits}' : '');
    _roomCtrl = TextEditingController(text: e?.room ?? '');
    _customWeightCtrl = TextEditingController();

    if (e != null) {
      _selectedDateTime = e.examDateTime;
      _selectedType = e.examType;
      _selectedWeight = e.weightLabel;
      _reminderEnabled = e.reminderEnabled;
      if (!_quickWeightPresets.contains(e.weightLabel)) {
        _customWeightCtrl.text = e.weightLabel;
      }
    } else {
      // Default to 3 days from now at 08:00 AM.
      final DateTime now = DateTime.now();
      _selectedDateTime = DateTime(
        now.year,
        now.month,
        now.day + 3,
        8,
        0,
      );
      _selectedType = 'Thi cuối kỳ';
      _selectedWeight = '50% CK';
      _reminderEnabled = true;
    }
  }

  @override
  void dispose() {
    _subjectNameCtrl.dispose();
    _courseCodeCtrl.dispose();
    _creditsCtrl.dispose();
    _roomCtrl.dispose();
    _customWeightCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null) {
      setState(() {
        _selectedDateTime = DateTime(
          date.year,
          date.month,
          date.day,
          _selectedDateTime.hour,
          _selectedDateTime.minute,
        );
      });
    }
  }

  Future<void> _pickTime() async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: _selectedDateTime.hour,
        minute: _selectedDateTime.minute,
      ),
    );

    if (time != null) {
      setState(() {
        _selectedDateTime = DateTime(
          _selectedDateTime.year,
          _selectedDateTime.month,
          _selectedDateTime.day,
          time.hour,
          time.minute,
        );
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() => _isSaving = true);
    unawaited(HapticFeedback.selectionClick());

    final String finalWeight = _customWeightCtrl.text.trim().isNotEmpty
        ? _customWeightCtrl.text.trim()
        : _selectedWeight;

    final int? credits = int.tryParse(_creditsCtrl.text.trim());
    final String? courseCode = _courseCodeCtrl.text.trim().isEmpty
        ? null
        : _courseCodeCtrl.text.trim();

    if (widget.exam == null) {
      final ExamSchedule newExam = ExamSchedule(
        id: const Uuid().v4(),
        subjectName: _subjectNameCtrl.text.trim(),
        courseCode: courseCode,
        credits: credits,
        examDateTime: _selectedDateTime,
        room: _roomCtrl.text.trim().isEmpty
            ? 'Phòng chưa xếp'
            : _roomCtrl.text.trim(),
        examType: _selectedType,
        weightLabel: finalWeight,
        reminderEnabled: _reminderEnabled,
        isCompleted: false,
        notificationIds: const <int>[],
        createdAt: DateTime.now(),
      );

      await ref
          .read(examScheduleControllerProvider.notifier)
          .createExam(newExam);
    } else {
      final ExamSchedule updated = widget.exam!.copyWith(
        subjectName: _subjectNameCtrl.text.trim(),
        courseCode: () => courseCode,
        credits: () => credits,
        examDateTime: _selectedDateTime,
        room: _roomCtrl.text.trim().isEmpty
            ? 'Phòng chưa xếp'
            : _roomCtrl.text.trim(),
        examType: _selectedType,
        weightLabel: finalWeight,
        reminderEnabled: _reminderEnabled,
      );

      await ref.read(examScheduleControllerProvider.notifier).updateExam(
            updated,
            previousNotificationIds: widget.exam!.notificationIds,
          );
    }

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;
    final DateFormat dateFormat = DateFormat('dd/MM/yyyy');
    final DateFormat timeFormat = DateFormat('HH:mm');

    final bool isPast = _selectedDateTime.isBefore(DateTime.now());

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppConstants.spaceMd,
        AppConstants.spaceMd,
        AppConstants.spaceMd,
        AppConstants.spaceMd + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      widget.exam == null
                          ? 'Thêm Lịch Thi / Đồ Án'
                          : 'Sửa Lịch Thi / Đồ Án',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spaceSm),

              // Subject Name
              TextFormField(
                controller: _subjectNameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Tên môn học / Sự kiện *',
                  hintText: 'Ví dụ: Lập trình Di động',
                  prefixIcon: Icon(Icons.menu_book_rounded),
                ),
                validator: (String? val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Vui lòng nhập tên môn học hoặc sự kiện';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppConstants.spaceSm),

              // Code & Credits Row
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _courseCodeCtrl,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'Mã HP (Tùy chọn)',
                        hintText: 'CNT302',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppConstants.spaceSm),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _creditsCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Số TC',
                        hintText: '3',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spaceSm),

              // Date & Time Pickers
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today_rounded, size: 18),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(dateFormat.format(_selectedDateTime)),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppConstants.spaceSm),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickTime,
                      icon: const Icon(Icons.access_time_rounded, size: 18),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(timeFormat.format(_selectedDateTime)),
                      ),
                    ),
                  ),
                ],
              ),
              if (isPast) ...[
                const SizedBox(height: 6),
                Text(
                  '⚠️ Lịch thi này nằm ở quá khứ. Hệ thống sẽ không kích hoạt thông báo nhắc nhở.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.amber[800],
                  ),
                ),
              ],
              const SizedBox(height: AppConstants.spaceSm),

              // Room / Location
              TextFormField(
                controller: _roomCtrl,
                decoration: const InputDecoration(
                  labelText: 'Phòng thi / Địa điểm',
                  hintText: 'Ví dụ: Khu E - Phòng E1.08.04',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: AppConstants.spaceSm),

              // Type & Weight Quick Chips
              Text(
                'Hình thức & Trọng số',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final String weight in _quickWeightPresets)
                    ChoiceChip(
                      label: Text(weight),
                      selected: _selectedWeight == weight &&
                          _customWeightCtrl.text.isEmpty,
                      onSelected: (bool selected) {
                        setState(() {
                          _selectedWeight = weight;
                          _customWeightCtrl.clear();
                        });
                      },
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _customWeightCtrl,
                decoration: const InputDecoration(
                  labelText: 'Hoặc tự nhập hình thức / ghi chú khác',
                  hintText: 'Ví dụ: Vấn đáp 40%',
                  isDense: true,
                ),
              ),
              const SizedBox(height: AppConstants.spaceSm),

              // Auto Reminder Switch
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: flex.subtleSurface,
                  borderRadius:
                      BorderRadius.circular(AppConstants.radiusDefault),
                  border: Border.all(color: flex.cardBorder),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.notifications_active_outlined, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bật thông báo nhắc lịch',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Nhắc trước 3 ngày, 1 ngày và 2 giờ',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: _reminderEnabled,
                      onChanged: (bool val) =>
                          setState(() => _reminderEnabled = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spaceMd),

              // Save Button
              FilledButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(widget.exam == null
                        ? 'Lưu lịch thi'
                        : 'Cập nhật lịch thi'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
