import 'dart:async';

import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/widgets/compact_screen_header.dart';
import 'package:flexgpa/core/widgets/screen_help_sheet.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_export_service.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_models.dart';
import 'package:flexgpa/features/flex_studio/presentation/flex_studio_controller.dart';
import 'package:flexgpa/features/flex_studio/presentation/widgets/studio_canvas_stage.dart';
import 'package:flexgpa/features/flex_studio/presentation/widgets/studio_editor_dock.dart';
import 'package:flexgpa/features/flex_studio/presentation/widgets/studio_top_toolbar.dart';
import 'package:flexgpa/features/onboarding/presentation/quick_university_setup_sheet.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Tab 3: FlexGPA Studio — fit-viewport stage keeping card preview and editor dock
/// simultaneously visible on modern phones, with safe scroll fallback on compact displays.
class FlexStudioScreen extends ConsumerStatefulWidget {
  const FlexStudioScreen({super.key});

  @override
  ConsumerState<FlexStudioScreen> createState() => _FlexStudioScreenState();
}

class _FlexStudioScreenState extends ConsumerState<FlexStudioScreen> {
  final GlobalKey _boundaryKey = GlobalKey();
  final GlobalKey<StudioEditorDockState> _dockKey =
      GlobalKey<StudioEditorDockState>();

  void _openScalePicker() {
    unawaited(showQuickUniversitySetupSheet(context, isOnboarding: false));
  }

  Future<void> _handleDownload() async {
    final FlexStudioController controller =
        ref.read(flexStudioControllerProvider.notifier);
    controller.deselectSticker();
    controller.setExporting(true);

    try {
      await WidgetsBinding.instance.endOfFrame;
      final StudioAspectRatio ratio =
          ref.read(flexStudioControllerProvider).aspectRatio;

      final Uint8List? bytes = await StudioExportService.capturePngBytes(
        boundaryKey: _boundaryKey,
        aspectRatio: ratio,
      );

      if (bytes == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Không thể chụp canvas! Vui lòng thử lại.'),
            ),
          );
        }
        return;
      }

      final String filePath = await StudioExportService.writeToTempFile(bytes);
      final bool saved = await StudioExportService.saveToGallery(filePath);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              saved
                  ? 'Đã lưu ảnh HD vào Thư viện (Album FlexGPA)! 🎉'
                  : 'Ảnh đã sẵn sàng! Bạn có thể dùng nút Chia sẻ.',
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi xuất ảnh: $e')),
        );
      }
    } finally {
      controller.setExporting(false);
    }
  }

  Future<void> _handleShare() async {
    final FlexStudioController controller =
        ref.read(flexStudioControllerProvider.notifier);
    controller.deselectSticker();
    controller.setExporting(true);

    try {
      await WidgetsBinding.instance.endOfFrame;
      final StudioAspectRatio ratio =
          ref.read(flexStudioControllerProvider).aspectRatio;

      final Uint8List? bytes = await StudioExportService.capturePngBytes(
        boundaryKey: _boundaryKey,
        aspectRatio: ratio,
      );

      if (bytes == null) return;

      final String filePath = await StudioExportService.writeToTempFile(bytes);
      await StudioExportService.shareCard(
        filePath: filePath,
        caption: 'Tạo bằng FlexGPA Studio ✨',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi chia sẻ: $e')),
        );
      }
    } finally {
      controller.setExporting(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final StudioViewState viewState = ref.watch(flexStudioControllerProvider);
    final FlexStudioController controller =
        ref.read(flexStudioControllerProvider.notifier);
    final bool keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;

    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (BuildContext ctx, BoxConstraints constraints) {
          final bool useFitLayout =
              !keyboardVisible && constraints.maxHeight >= 600;

          if (useFitLayout) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppConstants.spaceMd,
                    AppConstants.spaceSm,
                    AppConstants.spaceMd,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const CompactScreenHeader(
                        title: 'Flex Studio',
                        helpTopic: HelpTopic.flexStudio,
                      ),
                      const SizedBox(height: 8),
                      StudioTopToolbar(
                        viewState: viewState,
                        controller: controller,
                        onTapSelectScale: _openScalePicker,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.spaceMd,
                      vertical: 10,
                    ),
                    child: StudioCanvasStage(
                      boundaryKey: _boundaryKey,
                      viewState: viewState,
                      controller: controller,
                      fitAvailableHeight: true,
                    ),
                  ),
                ),
                StudioEditorDock(
                  key: _dockKey,
                  viewState: viewState,
                  controller: controller,
                  onDownload: _handleDownload,
                  onShare: _handleShare,
                ),
              ],
            );
          }

          return SingleChildScrollView(
            key: const PageStorageKey<String>('flex_studio_scroll'),
            padding: const EdgeInsets.fromLTRB(
              AppConstants.spaceMd,
              AppConstants.spaceSm,
              AppConstants.spaceMd,
              AppConstants.spaceLg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const CompactScreenHeader(
                  title: 'Flex Studio',
                  helpTopic: HelpTopic.flexStudio,
                ),
                const SizedBox(height: 8),
                StudioTopToolbar(
                  viewState: viewState,
                  controller: controller,
                  onTapSelectScale: _openScalePicker,
                ),
                const SizedBox(height: 12),
                StudioCanvasStage(
                  boundaryKey: _boundaryKey,
                  viewState: viewState,
                  controller: controller,
                ),
                const SizedBox(height: 12),
                StudioEditorDock(
                  key: _dockKey,
                  viewState: viewState,
                  controller: controller,
                  onDownload: _handleDownload,
                  onShare: _handleShare,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
