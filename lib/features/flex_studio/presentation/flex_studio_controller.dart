import 'package:flexgpa/data/preferences/app_settings_repository.dart';
import 'package:flexgpa/data/repositories/retake_course_repository.dart';
import 'package:flexgpa/data/repositories/term_course_repository.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/domain/models/quick_profile.dart';
import 'package:flexgpa/domain/models/retake_course.dart';
import 'package:flexgpa/domain/models/term_course.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_autofill_engine.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_models.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_payload.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_sticker_catalog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

/// Complete reactive state for FlexGPA Studio workspace.
class StudioViewState {
  const StudioViewState({
    required this.payload,
    required this.selectedTemplate,
    required this.aspectRatio,
    required this.selectedPalette,
    required this.hideCumulative,
    required this.stickers,
    required this.selectedStickerId,
    required this.isExporting,
    required this.hasSelectedScale,
  });

  final StudioPayload payload;
  final StudioTemplateType selectedTemplate;
  final StudioAspectRatio aspectRatio;
  final StudioColorPalette selectedPalette;
  final bool hideCumulative;
  final List<PlacedSticker> stickers;
  final String? selectedStickerId;
  final bool isExporting;
  final bool hasSelectedScale;

  PlacedSticker? get selectedSticker {
    if (selectedStickerId == null) return null;
    for (final s in stickers) {
      if (s.id == selectedStickerId) return s;
    }
    return null;
  }

  StudioViewState copyWith({
    StudioPayload? payload,
    StudioTemplateType? selectedTemplate,
    StudioAspectRatio? aspectRatio,
    StudioColorPalette? selectedPalette,
    bool? hideCumulative,
    List<PlacedSticker>? stickers,
    String? selectedStickerId,
    bool clearSelectedSticker = false,
    bool? isExporting,
    bool? hasSelectedScale,
  }) {
    return StudioViewState(
      payload: payload ?? this.payload,
      selectedTemplate: selectedTemplate ?? this.selectedTemplate,
      aspectRatio: aspectRatio ?? this.aspectRatio,
      selectedPalette: selectedPalette ?? this.selectedPalette,
      hideCumulative: hideCumulative ?? this.hideCumulative,
      stickers: stickers ?? this.stickers,
      selectedStickerId: clearSelectedSticker
          ? null
          : (selectedStickerId ?? this.selectedStickerId),
      isExporting: isExporting ?? this.isExporting,
      hasSelectedScale: hasSelectedScale ?? this.hasSelectedScale,
    );
  }
}

/// Controller managing canvas templates, stickers, gestures and palette state.
class FlexStudioController extends Notifier<StudioViewState> {
  static const Uuid _uuid = Uuid();

  @override
  StudioViewState build() {
    final StudioPayload? incoming = ref.watch(studioPayloadProvider);
    final QuickProfile profile = ref.watch(quickProfileProvider);
    final GradingScale? activeScale = ref.watch(activeGradingScaleProvider);
    final GradingSettings settings = ref.watch(gradingSettingsProvider);

    final List<TermCourse> termCourses =
        ref.watch(termCoursesStreamProvider).value ?? const [];
    final List<RetakeCourse> retakeCourses =
        ref.watch(retakeCoursesStreamProvider).value ?? const [];

    final StudioPayload payload = incoming ??
        StudioAutofillEngine.resolveFallbackPayload(
          profile: profile,
          activeScale: activeScale,
          termCourses: termCourses,
          retakeCourses: retakeCourses,
          settings: settings,
        );

    final List<PlacedSticker> initialStickers =
        StudioStickerCatalog.suggestInitialStickers(payload);

    return StudioViewState(
      payload: payload,
      selectedTemplate: payload.suggestedTemplate,
      aspectRatio: StudioAspectRatio.story9_16,
      selectedPalette: StudioColorPalette.kemPastel,
      hideCumulative: false,
      stickers: initialStickers,
      selectedStickerId: null,
      isExporting: false,
      hasSelectedScale: activeScale != null,
    );
  }

  void setTemplate(StudioTemplateType template) {
    state = state.copyWith(selectedTemplate: template);
  }

  void setAspectRatio(StudioAspectRatio ratio) {
    state = state.copyWith(aspectRatio: ratio);
  }

  void setPalette(StudioColorPalette palette) {
    state = state.copyWith(selectedPalette: palette);
  }

  void toggleHideCumulative() {
    state = state.copyWith(hideCumulative: !state.hideCumulative);
  }

  void selectSticker(String? stickerId) {
    state = state.copyWith(
      selectedStickerId: stickerId,
      clearSelectedSticker: stickerId == null,
    );
  }

  void deselectSticker() {
    state = state.copyWith(clearSelectedSticker: true);
  }

  void addSticker(String stickerCatalogId) {
    final String newId = _uuid.v4();
    // Position slightly offset from center
    final int count = state.stickers.length;
    final double dx = (0.50 + (count % 3 - 1) * 0.12).clamp(0.2, 0.8);
    final double dy = (0.50 + (count % 2 == 0 ? 0.08 : -0.08)).clamp(0.2, 0.8);

    final PlacedSticker newSticker = PlacedSticker(
      id: newId,
      stickerId: stickerCatalogId,
      dxRatio: dx,
      dyRatio: dy,
      scale: 1.0,
      rotation: (count % 2 == 0 ? 0.05 : -0.05),
    );

    final List<PlacedSticker> updated = List.of(state.stickers)..add(newSticker);
    state = state.copyWith(
      stickers: updated,
      selectedStickerId: newId,
    );
  }

  void addCustomTextSticker(String text, {bool isDark = false}) {
    if (text.trim().isEmpty) return;

    final String newId = _uuid.v4();
    final int count = state.stickers.length;
    final double dx = (0.50 + (count % 3 - 1) * 0.10).clamp(0.2, 0.8);
    final double dy = (0.45 + (count % 2 == 0 ? 0.06 : -0.06)).clamp(0.2, 0.8);

    final PlacedSticker newSticker = PlacedSticker(
      id: newId,
      customText: text.trim(),
      isDarkBadge: isDark,
      dxRatio: dx,
      dyRatio: dy,
      scale: 1.0,
      rotation: 0.0,
    );

    final List<PlacedSticker> updated = List.of(state.stickers)..add(newSticker);
    state = state.copyWith(
      stickers: updated,
      selectedStickerId: newId,
    );
  }

  void updateSticker(PlacedSticker updated) {
    final List<PlacedSticker> list = state.stickers.map((s) {
      return s.id == updated.id ? updated : s;
    }).toList(growable: false);

    state = state.copyWith(stickers: list);
  }

  void deleteSticker(String id) {
    final List<PlacedSticker> list =
        state.stickers.where((s) => s.id != id).toList(growable: false);

    state = state.copyWith(
      stickers: list,
      clearSelectedSticker: state.selectedStickerId == id,
    );
  }

  void resetStickers() {
    final List<PlacedSticker> initial =
        StudioStickerCatalog.suggestInitialStickers(state.payload);
    state = state.copyWith(
      stickers: initial,
      clearSelectedSticker: true,
    );
  }

  void switchPayloadSource(String sourceBranch) {
    final QuickProfile profile = ref.read(quickProfileProvider);
    final GradingScale? activeScale = ref.read(activeGradingScaleProvider);
    final GradingSettings settings = ref.read(gradingSettingsProvider);
    final List<TermCourse> termCourses =
        ref.read(termCoursesStreamProvider).value ?? const [];
    final List<RetakeCourse> retakeCourses =
        ref.read(retakeCoursesStreamProvider).value ?? const [];

    StudioPayload? newPayload;
    switch (sourceBranch) {
      case 'semester':
        newPayload = StudioAutofillEngine.buildSemesterPayload(
          profile: profile,
          activeScale: activeScale,
          termCourses: termCourses,
          settings: settings,
        );
      case 'retake':
        newPayload = StudioAutofillEngine.buildRetakePayload(
          profile: profile,
          activeScale: activeScale,
          retakeCourses: retakeCourses,
        );
      case 'strategy':
        newPayload = StudioAutofillEngine.buildTargetStrategyPayload(
          profile: profile,
          activeScale: activeScale,
        );
    }

    newPayload ??= StudioAutofillEngine.buildTargetStrategyPayload(
      profile: profile,
      activeScale: activeScale,
    );

    ref.read(studioPayloadProvider.notifier).setPayload(newPayload);
    state = state.copyWith(
      payload: newPayload,
      selectedTemplate: newPayload.suggestedTemplate,
      stickers: StudioStickerCatalog.suggestInitialStickers(newPayload),
      clearSelectedSticker: true,
    );
  }

  void setExporting(bool isExporting) {
    state = state.copyWith(isExporting: isExporting);
  }

  /// Updates the card header metadata (semesterLabel and/or facultyName) on the active payload.
  void updateHeaderMetadata({
    String? semesterLabel,
    String? facultyName,
  }) {
    final StudioPayload updated = state.payload.copyWithMetadata(
      semesterLabel: semesterLabel,
      facultyName: facultyName,
    );
    ref.read(studioPayloadProvider.notifier).setPayload(updated);
    state = state.copyWith(payload: updated);
  }
}

final flexStudioControllerProvider =
    NotifierProvider<FlexStudioController, StudioViewState>(
      FlexStudioController.new,
    );
