import 'package:flexgpa/data/preferences/app_settings_repository.dart';
import 'package:flexgpa/data/repositories/retake_course_repository.dart';
import 'package:flexgpa/data/repositories/term_course_repository.dart';
import 'package:flexgpa/domain/engines/hot_calc_engine.dart';
import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/domain/engines/retake_roi_engine.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/domain/models/grade_tier.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/domain/models/quick_profile.dart';
import 'package:flexgpa/domain/models/retake_course.dart';
import 'package:flexgpa/domain/models/term_course.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

/// Tracks the user's preferred default input mode on Tab 2.
class DefaultCourseInputModeNotifier extends Notifier<CourseInputMode> {
  @override
  CourseInputMode build() => CourseInputMode.component;

  void setMode(CourseInputMode mode) {
    state = mode;
  }
}

final defaultCourseInputModeProvider =
    NotifierProvider<DefaultCourseInputModeNotifier, CourseInputMode>(
      DefaultCourseInputModeNotifier.new,
    );

/// Combined reactive state for Tab 2 (Hot Semester Calc & Retake ROI Optimizer).
class HotCalcRetakeViewState {
  const HotCalcRetakeViewState({
    required this.profile,
    required this.settings,
    required this.activeScale,
    required this.defaultInputMode,
    required this.termCourses,
    required this.semesterResult,
    required this.retakeCourses,
    required this.retakeSummary,
    required this.isLoadingTermCourses,
    required this.isLoadingRetakeCourses,
  });

  final QuickProfile profile;
  final GradingSettings settings;
  final GradingScale? activeScale;
  final CourseInputMode defaultInputMode;
  final List<TermCourse> termCourses;
  final SemesterCalculationResult? semesterResult;
  final List<RetakeCourse> retakeCourses;
  final RetakeCampaignSummary retakeSummary;
  final bool isLoadingTermCourses;
  final bool isLoadingRetakeCourses;

  bool get hasSelectedScale => activeScale != null;

  double? get defaultProcessWeight => settings.defaultProcessWeight;

  String? get defaultWeightRatioLabel {
    final double? qt = defaultProcessWeight;
    if (qt == null) return null;
    final int qtPct = (qt * 100).round();
    final int ckPct = 100 - qtPct;
    return '$qtPct/$ckPct';
  }

  int get scoredCourseCount {
    if (semesterResult == null) {
      return termCourses.where((TermCourse c) => c.hasScore).length;
    }
    return semesterResult!.courseResults
        .where((CourseScoreResult r) => r.hasFinalGrade)
        .length;
  }

  int get conditionalOrFailRetakeCount => retakeSummary.rankedCourses
      .where((RetakeRoiResult r) => r.isPriorityConditionalOrFail)
      .length;

  bool get hasCoursesNeedingBulkSync {
    if (termCourses.isEmpty) return false;
    final double? targetQt = defaultProcessWeight;
    for (final TermCourse course in termCourses) {
      if (course.inputMode != defaultInputMode) return true;
      if (defaultInputMode == CourseInputMode.component && targetQt != null) {
        if ((course.processWeight - targetQt).abs() > 0.005) return true;
      }
    }
    return false;
  }

  bool get hasAnyEnteredTermScore {
    return termCourses.any(
      (TermCourse c) =>
          c.processScore != null ||
          c.finalScore != null ||
          c.directScore10 != null,
    );
  }

  CourseScoreResult? resultForCourse(String courseId) {
    final SemesterCalculationResult? sem = semesterResult;
    if (sem == null) return null;
    for (final CourseScoreResult item in sem.courseResults) {
      if (item.course.id == courseId) return item;
    }
    return null;
  }
}

final hotCalcRetakeStateProvider = Provider<HotCalcRetakeViewState>((Ref ref) {
  final QuickProfile profile = ref.watch(quickProfileProvider);
  final GradingSettings settings = ref.watch(gradingSettingsProvider);
  final GradingScale? activeScale = ref.watch(activeGradingScaleProvider);
  final CourseInputMode defaultInputMode = ref.watch(
    defaultCourseInputModeProvider,
  );
  final AsyncValue<List<TermCourse>> termAsync = ref.watch(
    termCoursesStreamProvider,
  );
  final AsyncValue<List<RetakeCourse>> retakeAsync = ref.watch(
    retakeCoursesStreamProvider,
  );

  final List<TermCourse> termCourses = termAsync.value ?? const <TermCourse>[];
  final List<RetakeCourse> retakeCourses =
      retakeAsync.value ?? const <RetakeCourse>[];

  // Apply the active scale's half-rounding rule consistently across courses.
  final List<TermCourse> evaluatedCourses = termCourses
      .map(
        (TermCourse c) =>
            c.copyWith(applyHalfRounding: settings.roundComponentToHalf),
      )
      .toList(growable: false);

  final SemesterCalculationResult? semesterResult = activeScale == null
      ? null
      : HotCalcEngine.calculateSemester(
          courses: evaluatedCourses,
          scale: activeScale,
          accumulatedCredits: profile.accumulatedCredits,
          currentGpa: profile.currentGpa,
        );

  final RetakeCampaignSummary retakeSummary = RetakeRoiEngine.analyze(
    courses: retakeCourses,
    accumulatedCredits: profile.accumulatedCredits,
    currentGpa: profile.currentGpa,
    scale: activeScale,
  );

  return HotCalcRetakeViewState(
    profile: profile,
    settings: settings,
    activeScale: activeScale,
    defaultInputMode: defaultInputMode,
    termCourses: evaluatedCourses,
    semesterResult: semesterResult,
    retakeCourses: retakeCourses,
    retakeSummary: retakeSummary,
    isLoadingTermCourses: termAsync.isLoading && !termAsync.hasValue,
    isLoadingRetakeCourses: retakeAsync.isLoading && !retakeAsync.hasValue,
  );
});

/// Imperative mutation facade for Tab 2 backed by Drift repositories & SharedPreferences.
class HotCalcRetakeController {
  HotCalcRetakeController(this._ref);

  static const Uuid _uuid = Uuid();
  final Ref _ref;

  TermCourseRepository get _termRepo => _ref.read(termCourseRepositoryProvider);
  RetakeCourseRepository get _retakeRepo =>
      _ref.read(retakeCourseRepositoryProvider);

  void setDefaultInputMode(CourseInputMode mode) {
    _ref.read(defaultCourseInputModeProvider.notifier).setMode(mode);
  }

  Future<void> setDefaultProcessWeight(double processWeight) async {
    await _ref
        .read(gradingSettingsProvider.notifier)
        .setDefaultProcessWeight(processWeight.clamp(0.05, 0.95));
  }

  Future<void> applyDefaultModeAndRatioToAllCourses() async {
    final CourseInputMode mode = _ref.read(defaultCourseInputModeProvider);
    final GradingSettings settings = _ref.read(gradingSettingsProvider);
    final double? qt = settings.defaultProcessWeight;
    final double? ck = qt == null
        ? null
        : double.parse((1.0 - qt).toStringAsFixed(4));

    await _termRepo.applySettingsToAll(
      inputMode: mode,
      processWeight: mode == CourseInputMode.component ? qt : null,
      finalWeight: mode == CourseInputMode.component ? ck : null,
      applyHalfRounding: settings.roundComponentToHalf,
    );
  }

  Future<void> createTermCourse({
    required String name,
    String? courseCode,
    required int credits,
    required CourseInputMode inputMode,
    required double processWeight,
    double? processScore,
    double? finalScore,
    double? directScore10,
  }) async {
    final GradingSettings settings = _ref.read(gradingSettingsProvider);
    final List<TermCourse> existing =
        _ref.read(termCoursesStreamProvider).value ?? const <TermCourse>[];
    final int nextOrder = existing.isEmpty
        ? 0
        : existing
                  .map((TermCourse c) => c.sortOrder)
                  .reduce((int a, int b) => a > b ? a : b) +
              1;

    final double qt = processWeight.clamp(0.05, 0.95);
    final double ck = double.parse((1.0 - qt).toStringAsFixed(4));

    final TermCourse course = TermCourse(
      id: _uuid.v4(),
      name: name.trim(),
      courseCode: _normalizeOptionalText(courseCode),
      credits: credits.clamp(1, 10),
      inputMode: inputMode,
      processScore: processScore,
      finalScore: finalScore,
      processWeight: qt,
      finalWeight: ck,
      directScore10: directScore10,
      applyHalfRounding: settings.roundComponentToHalf,
      sortOrder: nextOrder,
      updatedAt: DateTime.now(),
    );

    await _termRepo.upsert(course);
  }

  Future<void> updateTermCourse(TermCourse updated) async {
    await _termRepo.upsert(updated.copyWith(updatedAt: DateTime.now()));
  }

  Future<void> updateCourseComponentScores(
    TermCourse course, {
    double? processScore,
    bool updateProcess = false,
    double? finalScore,
    bool updateFinal = false,
  }) async {
    final TermCourse updated = course.copyWith(
      processScore: updateProcess ? () => processScore : null,
      finalScore: updateFinal ? () => finalScore : null,
      updatedAt: DateTime.now(),
    );
    await _termRepo.upsert(updated);
  }

  Future<void> updateCourseDirectScore(
    TermCourse course,
    double? directScore10,
  ) async {
    await _termRepo.upsert(
      course.copyWith(
        directScore10: () => directScore10,
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> switchSingleCourseMode(
    TermCourse course, {
    required CourseInputMode targetMode,
    double? processWeight,
  }) async {
    final double qt =
        (processWeight ??
                _ref.read(gradingSettingsProvider).defaultProcessWeight ??
                course.processWeight)
            .clamp(0.05, 0.95);
    final double ck = double.parse((1.0 - qt).toStringAsFixed(4));

    await _termRepo.upsert(
      course.copyWith(
        inputMode: targetMode,
        processWeight: qt,
        finalWeight: ck,
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> deleteTermCourse(String id) => _termRepo.deleteById(id);

  Future<void> restoreTermCourse(TermCourse course) => _termRepo.upsert(course);

  Future<void> createRetakeCourse({
    required String name,
    String? courseCode,
    required int credits,
    double? currentScore10,
    required String currentLetter,
    required double currentGpa4,
    required String targetLetter,
    required double targetGpa4,
    bool isPlanned = false,
  }) async {
    final RetakeCourse course = RetakeCourse(
      id: _uuid.v4(),
      name: name.trim(),
      courseCode: _normalizeOptionalText(courseCode),
      credits: credits.clamp(1, 10),
      currentScore10: currentScore10,
      currentLetter: currentLetter,
      currentGpa4: currentGpa4,
      targetLetter: targetLetter,
      targetGpa4: targetGpa4,
      isPlanned: isPlanned,
      updatedAt: DateTime.now(),
    );
    await _retakeRepo.upsert(course);
  }

  Future<void> updateRetakeCourse(RetakeCourse updated) async {
    await _retakeRepo.upsert(updated.copyWith(updatedAt: DateTime.now()));
  }

  Future<void> toggleRetakePlanned(String id, bool isPlanned) {
    return _retakeRepo.togglePlanned(id, isPlanned);
  }

  Future<void> quickSwitchRetakeTarget(
    RetakeCourse course,
    GradingScale? activeScale,
  ) async {
    final List<GradeTier> tiers =
        (activeScale ?? PresetGradingScales.standardPlus).sortedDescendingTiers
            .where((GradeTier t) => t.isPassing)
            .toList(growable: false);

    // Quick toggle B+ <-> A if both exist; otherwise step between top 2 passing tiers.
    final GradeTier? tierBPlus = _findTierByLetter(tiers, 'B+');
    final GradeTier? tierA = _findTierByLetter(tiers, 'A');

    GradeTier nextTier;
    if (tierBPlus != null && tierA != null) {
      nextTier = course.targetLetter.toUpperCase() == 'A' ? tierBPlus : tierA;
    } else if (tiers.length >= 2) {
      nextTier = course.targetLetter.toUpperCase() == tiers.first.letter
          ? tiers[1]
          : tiers.first;
    } else {
      nextTier = tiers.first;
    }

    await _retakeRepo.upsert(
      course.copyWith(
        targetLetter: nextTier.letter,
        targetGpa4: nextTier.gpa4,
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> setRetakeTargetTier(
    RetakeCourse course,
    GradeTier targetTier,
  ) async {
    await _retakeRepo.upsert(
      course.copyWith(
        targetLetter: targetTier.letter,
        targetGpa4: targetTier.gpa4,
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> addLowGradeTermCourseToRetake(
    CourseScoreResult scoreResult, {
    required GradingScale activeScale,
  }) async {
    final GradeTier? tier = scoreResult.gradeTier;
    if (tier == null) return;

    final List<GradeTier> passing = activeScale.sortedDescendingTiers
        .where((GradeTier t) => t.isPassing)
        .toList(growable: false);
    final GradeTier defaultTarget =
        _findTierByLetter(passing, 'B+') ??
        (passing.length >= 2 ? passing[1] : passing.first);

    await createRetakeCourse(
      name: scoreResult.course.name,
      courseCode: scoreResult.course.courseCode,
      credits: scoreResult.course.credits,
      currentScore10: scoreResult.finalScore10,
      currentLetter: tier.letter,
      currentGpa4: tier.gpa4,
      targetLetter: defaultTarget.letter,
      targetGpa4: defaultTarget.gpa4,
      isPlanned: false,
    );
  }

  Future<void> deleteRetakeCourse(String id) => _retakeRepo.deleteById(id);

  Future<void> restoreRetakeCourse(RetakeCourse course) =>
      _retakeRepo.upsert(course);

  static GradeTier? _findTierByLetter(List<GradeTier> tiers, String letter) {
    final String upper = letter.toUpperCase();
    for (final GradeTier t in tiers) {
      if (t.letter.toUpperCase() == upper) return t;
    }
    return null;
  }

  static String? _normalizeOptionalText(String? raw) {
    if (raw == null) return null;
    final String trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

final hotCalcRetakeControllerProvider = Provider<HotCalcRetakeController>((
  Ref ref,
) {
  return HotCalcRetakeController(ref);
});
