import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_models.dart';
import 'package:flexgpa/features/flex_studio/presentation/flex_studio_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Compact single-row toolbar for FlexGPA Studio:
/// Aspect ratio (9:16 | 1:1), data source picker, privacy toggle, optional scale prompt, and reset.
class StudioTopToolbar extends StatelessWidget {
  const StudioTopToolbar({
    super.key,
    required this.viewState,
    required this.controller,
    required this.onTapSelectScale,
  });

  final StudioViewState viewState;
  final FlexStudioController controller;
  final VoidCallback onTapSelectScale;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;
    final Color pillBg = flex.cardSurface;
    final Color pillBorder = flex.cardBorder;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          // 1. Aspect Ratio Segmented Pill (9:16 | 1:1)
          Container(
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              color: flex.subtleSurface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: pillBorder, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildRatioChip(
                  ratio: StudioAspectRatio.story9_16,
                  isSelected:
                      viewState.aspectRatio == StudioAspectRatio.story9_16,
                  scheme: scheme,
                ),
                const SizedBox(width: 2),
                _buildRatioChip(
                  ratio: StudioAspectRatio.post1_1,
                  isSelected:
                      viewState.aspectRatio == StudioAspectRatio.post1_1,
                  scheme: scheme,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),

          // 2. Source Switcher Pill
          InkWell(
            onTap: () => _showSourceSheet(context),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: pillBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: pillBorder, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    viewState.payload.sourceBranchLabel,
                    style: TextStyle(
                      fontFamily: AppConstants.fontFamily,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    Icons.arrow_drop_down_rounded,
                    size: 16,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),

          // 3. Privacy Toggle (Hide / Show Cumulative GPA)
          InkWell(
            onTap: controller.toggleHideCumulative,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: pillBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: pillBorder, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    viewState.hideCumulative
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    size: 14,
                    color: viewState.hideCumulative
                        ? flex.gradeDangerColor
                        : flex.gradeSafeColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    viewState.hideCumulative ? 'GPA: Đã ẩn' : 'GPA: Hiện',
                    style: TextStyle(
                      fontFamily: AppConstants.fontFamily,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: viewState.hideCumulative
                          ? flex.gradeDangerColor
                          : scheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),

          // 4. Unselected School Prompt (only when activeScale == null)
          if (!viewState.hasSelectedScale) ...[
            InkWell(
              onTap: onTapSelectScale,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: flex.gradeWarningBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: flex.gradeWarningColor.withValues(alpha: 0.4),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.school_outlined,
                      size: 13,
                      color: flex.gradeWarningColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Chọn trường',
                      style: TextStyle(
                        fontFamily: AppConstants.fontFamily,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: flex.gradeWarningColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],

          // 5. Reset Stickers Icon Button
          Tooltip(
            message: 'Khôi phục sticker mặc định',
            child: InkWell(
              onTap: () {
                controller.resetStickers();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Đã khôi phục bộ sticker mặc định!'),
                    duration: Duration(seconds: 1),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: pillBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: pillBorder, width: 1),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.refresh_rounded,
                  size: 16,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatioChip({
    required StudioAspectRatio ratio,
    required bool isSelected,
    required ColorScheme scheme,
  }) {
    return GestureDetector(
      onTap: () => controller.setAspectRatio(ratio),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
        decoration: BoxDecoration(
          color: isSelected ? scheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              ratio.icon,
              size: 12,
              color: isSelected ? scheme.onPrimary : scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 3),
            Text(
              ratio.label,
              style: TextStyle(
                fontFamily: AppConstants.fontFamily,
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? scheme.onPrimary : scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSourceSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Chọn nguồn dữ liệu thẻ',
                  style: TextStyle(
                    fontFamily: AppConstants.fontFamily,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Text('🎯', style: TextStyle(fontSize: 20)),
                  title: const Text(
                    'Chiến lược kỳ tới (Tổng quan)',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Mục tiêu GPA, số tín chỉ & tổ hợp điểm'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    controller.switchPayloadSource('strategy');
                  },
                ),
                ListTile(
                  leading: const Text('🧾', style: TextStyle(fontSize: 20)),
                  title: const Text(
                    'Kết quả kỳ này (Học phần)',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Điểm thành phần, điểm chữ & GPA kỳ này'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    controller.switchPayloadSource('semester');
                  },
                ),
                ListTile(
                  leading: const Text('🚀', style: TextStyle(fontSize: 20)),
                  title: const Text(
                    'Học cải thiện D/D+ (Học phần)',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Chiến dịch gỡ điểm & mức bật GPA'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    controller.switchPayloadSource('retake');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
