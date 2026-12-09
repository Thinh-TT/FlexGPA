/// Shared key constants synchronized 1:1 between Dart (`HomeWidgetSyncService`)
/// and Android Kotlin (`ExamCountdownWidgetProvider`).
abstract final class HomeWidgetKeys {
  static const String androidProviderName = 'ExamCountdownWidgetProvider';
  static const String qualifiedAndroidProviderName =
      'com.flexgpa.flexgpa.ExamCountdownWidgetProvider';
  static const String launchExamsUri = 'flexgpa://exams';

  static const String widgetState = 'widget_state';
  static const String examId = 'exam_id';
  static const String subjectName = 'subject_name';
  static const String examEpochMs = 'exam_epoch_ms';
  static const String examDateLabel = 'exam_date_label';
  static const String roomLabel = 'room_label';
  static const String weightLabel = 'weight_label';
  static const String targetHintShort = 'target_hint_short';
  static const String targetHintCompact = 'target_hint_compact';
  static const String upcomingExtraCount = 'upcoming_extra_count';
  static const String themeMode = 'theme_mode';
  static const String updatedAtEpochMs = 'updated_at_epoch_ms';
}

/// Visual state rendered by the Home Screen countdown widget.
enum HomeWidgetState {
  upcoming('upcoming'),
  allDone('all_done'),
  empty('empty');

  const HomeWidgetState(this.storageKey);

  final String storageKey;
}

/// Immutable data snapshot pushed to the native Home Screen Widget.
class HomeWidgetSnapshot {
  const HomeWidgetSnapshot({
    required this.state,
    this.examId = '',
    this.subjectName = '',
    this.examEpochMs,
    this.examDateLabel = '',
    this.roomLabel = '',
    this.weightLabel = '',
    this.targetHintShort = '',
    this.targetHintCompact = '',
    this.upcomingExtraCount = 0,
    required this.themeModeKey,
    required this.updatedAtEpochMs,
  });

  final HomeWidgetState state;
  final String examId;
  final String subjectName;
  final int? examEpochMs;
  final String examDateLabel;
  final String roomLabel;
  final String weightLabel;
  final String targetHintShort;
  final String targetHintCompact;
  final int upcomingExtraCount;

  /// `'light'`, `'dark'`, or `'system'`.
  final String themeModeKey;
  final int updatedAtEpochMs;

  /// Converts to key-value entries safe for Android SharedPreferences.
  ///
  /// Large epoch millisecond timestamps are encoded as strings so Android
  /// SharedPreferences never faces 32-bit `Int` vs 64-bit `Long` mismatches.
  Map<String, Object?> toStorageMap() {
    return <String, Object?>{
      HomeWidgetKeys.widgetState: state.storageKey,
      HomeWidgetKeys.examId: examId,
      HomeWidgetKeys.subjectName: subjectName,
      HomeWidgetKeys.examEpochMs: examEpochMs?.toString() ?? '',
      HomeWidgetKeys.examDateLabel: examDateLabel,
      HomeWidgetKeys.roomLabel: roomLabel,
      HomeWidgetKeys.weightLabel: weightLabel,
      HomeWidgetKeys.targetHintShort: targetHintShort,
      HomeWidgetKeys.targetHintCompact: targetHintCompact,
      HomeWidgetKeys.upcomingExtraCount: upcomingExtraCount,
      HomeWidgetKeys.themeMode: themeModeKey,
      HomeWidgetKeys.updatedAtEpochMs: updatedAtEpochMs.toString(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HomeWidgetSnapshot &&
        other.state == state &&
        other.examId == examId &&
        other.subjectName == subjectName &&
        other.examEpochMs == examEpochMs &&
        other.examDateLabel == examDateLabel &&
        other.roomLabel == roomLabel &&
        other.weightLabel == weightLabel &&
        other.targetHintShort == targetHintShort &&
        other.targetHintCompact == targetHintCompact &&
        other.upcomingExtraCount == upcomingExtraCount &&
        other.themeModeKey == themeModeKey;
  }

  @override
  int get hashCode => Object.hash(
    state,
    examId,
    subjectName,
    examEpochMs,
    examDateLabel,
    roomLabel,
    weightLabel,
    targetHintShort,
    targetHintCompact,
    upcomingExtraCount,
    themeModeKey,
  );
}
