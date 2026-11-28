import 'dart:async';

import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/screen_help_sheet.dart';
import 'package:flexgpa/data/preferences/app_settings_repository.dart';
import 'package:flexgpa/data/repositories/term_course_repository.dart';
import 'package:flexgpa/domain/engines/hot_calc_engine.dart';
import 'package:flexgpa/domain/models/exam_schedule.dart';
import 'package:flexgpa/domain/models/exam_target_insight.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/domain/models/term_course.dart';
import 'package:flexgpa/features/exam_schedule/presentation/exam_schedule_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

/// Modal bottom sheet for adding or editing an exam/project deadline.
///
/// Optionally accepts [initialCourse] (from Tab 2 shortcut) to pre-link and
/// auto-fill course metadata.
Future<void> showAddEditExamSheet(
  BuildContext context, {
  ExamSchedule? exam,
  TermCourse? initialCourse,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (BuildContext sheetCtx) {
      return AddEditExamSheet(
        exam: exam,
        initialCourse: initialCourse,
      );
    },
  );
}

class AddEditExamSheet extends ConsumerStatefulWidget {
  const AddEditExamSheet({
    super.key,
    this.exam,
    this.initialCourse,
  });

  final ExamSchedule? exam;
  final TermCourse? initialCourse;

  @override
  ConsumerState<AddEditExamSheet> createState() => _AddEditExamSheetState();
}

class _AddEditExamSheetState extends ConsumerState<AddEditExamSheet> {
  static const int _maxChecklistItems = 8;
  static const List<String> _defaultChecklistTemplates = <String>[
    'Tổng hợp slide & đề cương',
    'Xem lại bài tập / lab trọng tâm',
    'Làm thử đề thi năm trước',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final Uuid _uuid = const Uuid();

  late TextEditingController _subjectNameCtrl;
  late TextEditingController _courseCodeCtrl;
  late TextEditingController _creditsCtrl;
  late TextEditingController _roomCtrl;
  late TextEditingController _customWeightCtrl;
  final TextEditingController _newChecklistCtrl = TextEditingController();

  late DateTime _selectedDateTime;
  late String _selectedType;
  late String _selectedWeight;
  late bool _reminderEnabled;
  String? _linkedCourseId;
  String? _targetTierLetter;
  late List<ExamChecklistItem> _checklist;
  bool _isSaving = false;

  final List<String> _quickWeightPresets = <String>[
    '50% CK',
    '30% GK',
    'Báo cáo Đồ án',
    'Thi Giữa Kỳ',
  ];

  @override
  void initState() {
    super.initState();
    final ExamSchedule? e = widget.exam;
    final TermCourse? c = widget.initialCourse;

    _subjectNameCtrl = TextEditingController(
      text: e?.subjectName ?? c?.name ?? '',
    );
    _courseCodeCtrl = TextEditingController(
      text: e?.courseCode ?? c?.courseCode ?? '',
    );
    final int? initCredits = e?.credits ?? c?.credits;
    _creditsCtrl = TextEditingController(
      text: initCredits != null ? '$initCredits' : '',
    );
    _roomCtrl = TextEditingController(text: e?.room ?? '');
    _customWeightCtrl = TextEditingController();

    if (e != null) {
      _selectedDateTime = e.examDateTime;
      _selectedType = e.examType;
      _selectedWeight = e.weightLabel;
      _reminderEnabled = e.reminderEnabled;
      _linkedCourseId = e.linkedCourseId;
      _targetTierLetter = e.targetTierLetter;
      _checklist = List<ExamChecklistItem>.from(e.studyChecklist);
      if (!_quickWeightPresets.contains(e.weightLabel)) {
        _customWeightCtrl.text = e.weightLabel;
      }
    } else {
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
      _linkedCourseId = c?.id;
      _targetTierLetter = null;
      _checklist = <ExamChecklistItem>[];
      if (c != null) {
        _applyCourseWeight(c);
      }
    }
  }

  @override
  void dispose() {
    _subjectNameCtrl.dispose();
    _courseCodeCtrl.dispose();
    _creditsCtrl.dispose();
    _roomCtrl.dispose();
    _customWeightCtrl.dispose();
    _newChecklistCtrl.dispose();
    super.dispose();
  }

  void _applyCourseWeight(TermCourse course) {
    if (course.inputMode == CourseInputMode.component) {
      final int ckPct = (course.finalWeight * 100).round();
      final String label = '$ckPct% CK';
      if (_quickWeightPresets.contains(label)) {
        _selectedWeight = label;
        _customWeightCtrl.clear();
      } else {
        _selectedWeight = label;
        _customWeightCtrl.text = label;
      }
    } else {
      _selectedWeight = 'Thi cuối kỳ';
      _customWeightCtrl.text = 'Thi cuối kỳ';
    }
  }

  void _selectLinkedCourse(TermCourse? course) {
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      if (course == null) {
        _linkedCourseId = null;
        _targetTierLetter = null;
        return;
      }
      _linkedCourseId = course.id;
      _subjectNameCtrl.text = course.name;
      _courseCodeCtrl.text = course.courseCode ?? '';
      _creditsCtrl.text = '${course.credits}';
      _applyCourseWeight(course);
    });
  }

  void _addDefaultChecklistItems() {
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      for (final String title in _defaultChecklistTemplates) {
        if (_checklist.length >= _maxChecklistItems) break;
        _checklist.add(
          ExamChecklistItem(
            id: _uuid.v4(),
            title: title,
          ),
        );
      }
    });
  }

  void _addCustomChecklistItem() {
    final String text = _newChecklistCtrl.text.trim();
    if (text.isEmpty || _checklist.length >= _maxChecklistItems) return;
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      _checklist.add(
        ExamChecklistItem(
          id: _uuid.v4(),
          title: text,
        ),
      );
      _newChecklistCtrl.clear();
    });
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
        id: _uuid.v4(),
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
        linkedCourseId: _linkedCourseId,
        targetTierLetter: _linkedCourseId != null ? _targetTierLetter : null,
        studyChecklist: List<ExamChecklistItem>.unmodifiable(_checklist),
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
        linkedCourseId: () => _linkedCourseId,
        targetTierLetter: () =>
            _linkedCourseId != null ? _targetTierLetter : null,
        studyChecklist: List<ExamChecklistItem>.unmodifiable(_checklist),
      );

      await ref.read(examScheduleControllerProvider.notifier).updateExam(
            updated,
            previousNotificationIds: widget.exam!.notificationIds,
          );
    }

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  TermCourse? _findLinkedCourse(List<TermCourse> courses) {
    if (_linkedCourseId == null) return null;
    for (final TermCourse c in courses) {
      if (c.id == _linkedCourseId) return c;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;
    final DateFormat dateFormat = DateFormat('dd/MM/yyyy');
    final DateFormat timeFormat = DateFormat('HH:mm');

    final List<TermCourse> termCourses =
        ref.watch(termCoursesStreamProvider).value ?? const <TermCourse>[];
    final GradingScale? activeScale = ref.watch(activeGradingScaleProvider);
    final TermCourse? linkedCourse = _findLinkedCourse(termCourses);

    final List<FinalExamHint> targetPreviewHints =
        (linkedCourse != null &&
            activeScale != null &&
            linkedCourse.hasOnlyProcessScore)
        ? HotCalcEngine.calculateFinalExamHints(
            processScore: linkedCourse.processScore!,
            processWeight: linkedCourse.processWeight,
            finalWeight: linkedCourse.finalWeight,
            applyHalfRounding: linkedCourse.applyHalfRounding,
            scale: activeScale,
          )
        : const <FinalExamHint>[];

    final bool isPast = _selectedDateTime.isBefore(DateTime.now());
    final double viewportHeight = MediaQuery.sizeOf(context).height;
    final double maxSheetHeight =
        viewportHeight > 0 ? viewportHeight * 0.90 : 600.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppConstants.spaceMd,
        AppConstants.spaceSm,
        AppConstants.spaceMd,
        AppConstants.spaceMd + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxSheetHeight),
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
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: scheme.outlineVariant,
                    borderRadius:
                        BorderRadius.circular(AppConstants.radiusFull),
                  ),
                ),
              ),
              // Header (pinned)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.exam == null
                          ? 'Thêm Lịch Thi / Đồ Án'
                          : 'Sửa Lịch Thi / Đồ Án',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const ScreenHelpButton(topic: HelpTopic.addEditExam),
                  IconButton(
                    tooltip: 'Đóng',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(top: 6, bottom: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Quick Course Link Picker (when Tab 2 has courses)
                      if (termCourses.isNotEmpty) ...[
                        Text(
                          '🔗 Liên kết nhanh môn kỳ này',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Tự nhập độc lập'),
                        selected: _linkedCourseId == null,
                        onSelected: (_) => _selectLinkedCourse(null),
                        visualDensity: VisualDensity.compact,
                      ),
                      const SizedBox(width: 6),
                      for (final TermCourse c in termCourses) ...[
                        ChoiceChip(
                          avatar: Icon(
                            _linkedCourseId == c.id
                                ? Icons.link_rounded
                                : Icons.menu_book_outlined,
                            size: 16,
                          ),
                          label: Text(c.name),
                          selected: _linkedCourseId == c.id,
                          onSelected: (_) => _selectLinkedCourse(c),
                          visualDensity: VisualDensity.compact,
                        ),
                        const SizedBox(width: 6),
                      ],
                    ],
                  ),
                ),
                if (targetPreviewHints.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusDefault,
                      ),
                      border: Border.all(
                        color: scheme.primary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '🎯 Đang có điểm QT ${linkedCourse!.processScore!.toStringAsFixed(1)} • Chọn hạng mục tiêu:',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            ChoiceChip(
                              label: const Text('Tự động'),
                              selected: _targetTierLetter == null,
                              onSelected: (_) =>
                                  setState(() => _targetTierLetter = null),
                              visualDensity: VisualDensity.compact,
                            ),
                            for (final FinalExamHint hint
                                in targetPreviewHints.take(5))
                              ChoiceChip(
                                label: Text(
                                  hint.alreadyGuaranteed
                                      ? '${hint.targetTier.letter} (Chắc ✓)'
                                      : hint.isImpossible
                                      ? '${hint.targetTier.letter} (>10)'
                                      : '${hint.targetTier.letter} (≥ ${hint.requiredFinalScore.toStringAsFixed(1)})',
                                ),
                                selected:
                                    _targetTierLetter?.toUpperCase() ==
                                    hint.targetTier.letter.toUpperCase(),
                                onSelected: (_) => setState(
                                  () =>
                                      _targetTierLetter = hint.targetTier.letter,
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ] else if (linkedCourse != null &&
                    linkedCourse.inputMode == CourseInputMode.component &&
                    linkedCourse.processScore == null) ...[
                  const SizedBox(height: 6),
                  Text(
                    '💡 Đã liên kết môn "${linkedCourse.name}". Khi nhập điểm quá trình ở tab Học phần, điểm CK cần đạt sẽ tự hiện ở đây.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: AppConstants.spaceSm),
              ],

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
                    color: flex.gradeWarningColor,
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

              // Type & Weight Quick Chips (single horizontal row)
              Text(
                'Hình thức & Trọng số',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final String weight in _quickWeightPresets) ...[
                      ChoiceChip(
                        label: Text(weight),
                        selected:
                            _selectedWeight == weight &&
                            _customWeightCtrl.text.isEmpty,
                        onSelected: (bool selected) {
                          setState(() {
                            _selectedWeight = weight;
                            _customWeightCtrl.clear();
                          });
                        },
                        visualDensity: VisualDensity.compact,
                      ),
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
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

              // Study Checklist Section (Optional)
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: flex.subtleSurface,
                  borderRadius: BorderRadius.circular(
                    AppConstants.radiusDefault,
                  ),
                  border: Border.all(color: flex.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '📝 Checklist ôn thi (${_checklist.length}/$_maxChecklistItems)',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (_checklist.isEmpty)
                          TextButton.icon(
                            onPressed: _addDefaultChecklistItems,
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            icon: const Icon(Icons.auto_fix_high_rounded, size: 15),
                            label: const Text('Tạo 3 việc mẫu'),
                          ),
                      ],
                    ),
                    if (_checklist.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      for (int i = 0; i < _checklist.length; i++)
                        Row(
                          children: [
                            Checkbox(
                              value: _checklist[i].isDone,
                              visualDensity: VisualDensity.compact,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              onChanged: (bool? checked) {
                                setState(() {
                                  _checklist[i] = _checklist[i].copyWith(
                                    isDone: checked == true,
                                  );
                                });
                              },
                            ),
                            Expanded(
                              child: Text(
                                _checklist[i].title,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  decoration: _checklist[i].isDone
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              constraints: const BoxConstraints(
                                minWidth: 28,
                                minHeight: 28,
                              ),
                              padding: EdgeInsets.zero,
                              icon: Icon(
                                Icons.close_rounded,
                                size: 16,
                                color: scheme.onSurfaceVariant,
                              ),
                              onPressed: () {
                                setState(() => _checklist.removeAt(i));
                              },
                            ),
                          ],
                        ),
                    ],
                    if (_checklist.length < _maxChecklistItems) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _newChecklistCtrl,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _addCustomChecklistItem(),
                              decoration: const InputDecoration(
                                hintText: 'Thêm việc cần ôn (vd: Ôn chương 4)',
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          IconButton.filledTonal(
                            tooltip: 'Thêm vào checklist',
                            onPressed: _addCustomChecklistItem,
                            icon: const Icon(Icons.add_rounded, size: 18),
                          ),
                        ],
                      ),
                    ],
                  ],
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
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Pinned Save Button
              FilledButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        widget.exam == null
                            ? 'Lưu lịch thi'
                            : 'Cập nhật lịch thi',
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
