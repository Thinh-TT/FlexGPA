import 'package:barcode_widget/barcode_widget.dart';
import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_models.dart';
import 'package:material_ui/material_ui.dart';

/// Subtle brand footer with FlexGPA logo, tagline, crisp Barcode & Google Play badge.
class SubtleBrandFooter extends StatelessWidget {
  const SubtleBrandFooter({
    super.key,
    required this.palette,
    this.isCompact = false,
  });

  final StudioColorPalette palette;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(top: isCompact ? 5 : 10),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: palette.dividerColor.withValues(alpha: 0.6),
            width: 1,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Left: FlexGPA Studio brand mark & tagline
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '✨',
                        style: TextStyle(
                          fontSize: 13,
                          color: palette.accentPrimary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'FlexGPA Studio',
                        style: TextStyle(
                          fontFamily: AppConstants.fontFamily,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                          color: palette.accentPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  AppConstants.studioTagline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppConstants.fontFamily,
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Right: Barcode & Google Play badge
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 96,
                    height: 20,
                    child: BarcodeWidget(
                      barcode: Barcode.code128(),
                      data: AppConstants.studioBarcodeValue,
                      color: palette.barcodeColor,
                      drawText: false,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: palette.isDark
                              ? Colors.white.withValues(alpha: 0.12)
                              : Colors.black.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: Text(
                          'Google Play',
                          style: TextStyle(
                            fontFamily: AppConstants.fontFamily,
                            fontSize: 7.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                            color: palette.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'FLEXGPA-4.0',
                        style: TextStyle(
                          fontFamily: AppConstants.fontFamily,
                          fontSize: 7.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
