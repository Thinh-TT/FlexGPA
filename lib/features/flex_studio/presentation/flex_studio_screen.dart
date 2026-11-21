import 'dart:async';
import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/widgets/theme_toggle_pill.dart';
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

/// Tab 3: FlexGPA Studio v1 — Context-aware auto-fill, 3 card templates, 15 viral stickers & HD export.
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
    final ThemeData theme = Theme.of(context);
    final StudioViewState viewState = ref.watch(flexStudioControllerProvider);
    final FlexStudioController controller =
        ref.read(flexStudioControllerProvider.notifier);

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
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
            // Top Bar: Title & Theme Switcher
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'FlexGPA Studio',
                        style: theme.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Xưởng Chế Thẻ Điểm & Meme Viral',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppConstants.spaceSm),
                const ThemeTogglePill(),
              ],
            ),
            const SizedBox(height: 10),

            // Top Studio Toolbar (Ratio, Privacy, Source, Scale Reminder)
            StudioTopToolbar(
              viewState: viewState,
              controller: controller,
              onTapSelectScale: _openScalePicker,
              onTapSelectPalette: () => _dockKey.currentState?.switchToTab(1),
            ),
            const SizedBox(height: 12),

            // Center Interactive Canvas Stage
            StudioCanvasStage(
              boundaryKey: _boundaryKey,
              viewState: viewState,
              controller: controller,
            ),
            const SizedBox(height: 14),

            // Bottom Studio Editor Dock
            StudioEditorDock(
              key: _dockKey,
              viewState: viewState,
              controller: controller,
              onDownload: _handleDownload,
              onShare: _handleShare,
            ),
          ],
        ),
      ),
    );
  }
}
