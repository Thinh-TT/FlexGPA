import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_models.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_sticker_catalog.dart';
import 'package:material_ui/material_ui.dart';

/// Single interactive sticker rendered on top of the studio canvas.
/// Supports tap selection, 1-finger dragging, 2-finger pinch-zoom, rotate, and delete handle.
class InteractiveStickerNode extends StatefulWidget {
  const InteractiveStickerNode({
    super.key,
    required this.sticker,
    required this.isSelected,
    required this.canvasSize,
    required this.onTap,
    required this.onUpdate,
    required this.onDelete,
  });

  final PlacedSticker sticker;
  final bool isSelected;
  final Size canvasSize;
  final VoidCallback onTap;
  final ValueChanged<PlacedSticker> onUpdate;
  final VoidCallback onDelete;

  @override
  State<InteractiveStickerNode> createState() => _InteractiveStickerNodeState();
}

class _InteractiveStickerNodeState extends State<InteractiveStickerNode> {
  late Offset _startFocalPoint;
  late double _startDxRatio;
  late double _startDyRatio;
  late double _startScale;
  late double _startRotation;

  @override
  Widget build(BuildContext context) {
    final PlacedSticker s = widget.sticker;
    final Size size = widget.canvasSize;

    final double left = s.dxRatio * size.width;
    final double top = s.dyRatio * size.height;

    return Positioned(
      left: left,
      top: top,
      child: FractionalTranslation(
        translation: const Offset(-0.5, -0.5),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onScaleStart: (ScaleStartDetails details) {
            widget.onTap();
            _startFocalPoint = details.focalPoint;
            _startDxRatio = s.dxRatio;
            _startDyRatio = s.dyRatio;
            _startScale = s.scale;
            _startRotation = s.rotation;
          },
          onScaleUpdate: (ScaleUpdateDetails details) {
            final Offset delta = details.focalPoint - _startFocalPoint;
            final double newDx = (_startDxRatio + delta.dx / size.width)
                .clamp(0.05, 0.95);
            final double newDy = (_startDyRatio + delta.dy / size.height)
                .clamp(0.05, 0.95);
            final double newScale = (_startScale * details.scale)
                .clamp(0.5, 2.2);
            final double newRotation = _startRotation + details.rotation;

            widget.onUpdate(
              s.copyWith(
                dxRatio: newDx,
                dyRatio: newDy,
                scale: newScale,
                rotation: newRotation,
              ),
            );
          },
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.diagonal3Values(s.scale, s.scale, 1.0)
              ..rotateZ(s.rotation),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Sticker Content Body
                Container(
                  padding: widget.isSelected
                      ? const EdgeInsets.all(3)
                      : EdgeInsets.zero,
                  decoration: widget.isSelected
                      ? BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFF6366F1),
                            width: 1.8,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF6366F1).withValues(alpha: 0.25),
                              blurRadius: 10,
                            ),
                          ],
                        )
                      : null,
                  child: _buildStickerVisual(s),
                ),

                // Corner transform handles & delete button when selected
                if (widget.isSelected) ...[
                  Positioned(
                    top: -8,
                    right: -8,
                    child: GestureDetector(
                      onTap: widget.onDelete,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStickerVisual(PlacedSticker s) {
    if (s.isCustomText) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: s.isDarkBadge ? const Color(0xFF0F172A) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: s.isDarkBadge
                ? const Color(0xFF334155)
                : const Color(0xFFE2E8F0),
            width: 1,
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('💬', style: TextStyle(fontSize: 12)),
            const SizedBox(width: 4),
            Text(
              s.customText!,
              style: TextStyle(
                fontFamily: AppConstants.fontFamily,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: s.isDarkBadge ? Colors.white : const Color(0xFF1E1B4B),
              ),
            ),
          ],
        ),
      );
    }

    final StickerItem? item = s.stickerId != null
        ? StudioStickerCatalog.findById(s.stickerId!)
        : null;

    if (item == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: item.gradientColors),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: item.gradientColors.first.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            item.emoji,
            style: const TextStyle(fontSize: 14),
          ),
          const SizedBox(width: 5),
          Text(
            item.title,
            style: TextStyle(
              fontFamily: AppConstants.fontFamily,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.2,
              color: item.textColor,
            ),
          ),
        ],
      ),
    );
  }
}
