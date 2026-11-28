import 'package:flexgpa/features/flex_studio/domain/studio_models.dart';
import 'package:flexgpa/features/flex_studio/presentation/flex_studio_controller.dart';
import 'package:flexgpa/features/flex_studio/presentation/widgets/interactive_sticker_node.dart';
import 'package:flexgpa/features/flex_studio/presentation/widgets/templates/gacha_quest_template.dart';
import 'package:flexgpa/features/flex_studio/presentation/widgets/templates/gpa_wrapped_template.dart';
import 'package:flexgpa/features/flex_studio/presentation/widgets/templates/receiptify_template.dart';
import 'package:material_ui/material_ui.dart';

/// Canvas stage with dot-grid pattern, RepaintBoundary, and interactive sticker layer.
class StudioCanvasStage extends StatelessWidget {
  const StudioCanvasStage({
    super.key,
    required this.boundaryKey,
    required this.viewState,
    required this.controller,
    this.fitAvailableHeight = false,
  });

  final GlobalKey boundaryKey;
  final StudioViewState viewState;
  final FlexStudioController controller;
  final bool fitAvailableHeight;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    // Logical canvas width keeps template typography consistent while
    // FittedBox smoothly scales to fit the available viewport stage.
    final double screenWidth = MediaQuery.of(context).size.width;
    final double canvasWidth = (screenWidth - 32).clamp(280.0, 340.0);

    final Widget canvasCard = Container(
      width: canvasWidth,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.5)
                : Colors.indigo.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: AspectRatio(
        aspectRatio: viewState.aspectRatio.ratio,
        child: RepaintBoundary(
          key: boundaryKey,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: LayoutBuilder(
              builder: (BuildContext ctx, BoxConstraints constraints) {
                final Size canvasSize = Size(
                  constraints.maxWidth,
                  constraints.maxHeight,
                );

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Layer 1: Base Card Template
                    Positioned.fill(
                      child: _buildTemplate(viewState),
                    ),

                    // Layer 2: Interactive Sticker Overlay Nodes
                    ...viewState.stickers.map((PlacedSticker s) {
                      final bool isSelected =
                          viewState.selectedStickerId == s.id &&
                          !viewState.isExporting;

                      return InteractiveStickerNode(
                        key: ValueKey(s.id),
                        sticker: s,
                        isSelected: isSelected,
                        canvasSize: canvasSize,
                        onTap: () => controller.selectSticker(s.id),
                        onUpdate: controller.updateSticker,
                        onDelete: () => controller.deleteSticker(s.id),
                      );
                    }),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: controller.deselectSticker,
      child: Center(
        child: fitAvailableHeight
            ? FittedBox(fit: BoxFit.contain, child: canvasCard)
            : canvasCard,
      ),
    );
  }

  Widget _buildTemplate(StudioViewState state) {
    switch (state.selectedTemplate) {
      case StudioTemplateType.receiptify:
        return ReceiptifyTemplate(
          payload: state.payload,
          palette: state.selectedPalette,
          aspectRatio: state.aspectRatio,
          hideCumulative: state.hideCumulative,
        );

      case StudioTemplateType.gpaWrapped:
        return GpaWrappedTemplate(
          payload: state.payload,
          palette: state.selectedPalette,
          aspectRatio: state.aspectRatio,
          hideCumulative: state.hideCumulative,
        );

      case StudioTemplateType.gachaQuest:
        return GachaQuestTemplate(
          payload: state.payload,
          palette: state.selectedPalette,
          aspectRatio: state.aspectRatio,
          hideCumulative: state.hideCumulative,
        );
    }
  }
}
