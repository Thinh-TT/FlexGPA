import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_models.dart';
import 'package:flexgpa/features/flex_studio/presentation/flex_studio_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Top toolbar for FlexGPA Studio with aspect ratio toggle, privacy switch,
/// source branch selector, and quick palette indicator.
class StudioTopToolbar extends StatelessWidget {
  const StudioTopToolbar({
    super.key,
    required this.viewState,
    required this.controller,
    required this.onTapSelectScale,
    required this.onTapSelectPalette,
  });

  final StudioViewState viewState;
  final FlexStudioController controller;
  final VoidCallback onTapSelectScale;
  final VoidCallback onTapSelectPalette;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;

    return Column(
      children: [
        // Top Row: Creator Badge + Aspect Ratio Pills + Reset
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: isDark
                ? scheme.surfaceContainerHighest.withValues(alpha: 0.8)
                : Colors.white.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Creator pill
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3.5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6366F1).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 13,
                          color: Color(0xFF6366F1),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'STUDIO 4K',
                          style: TextStyle(
                            fontFamily: AppConstants.fontFamily,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: Color(0xFF6366F1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const Spacer(),

              // Aspect Ratio Pills
              Flexible(
                flex: 2,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      color:
                          isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildRatioChip(
                          context,
                          ratio: StudioAspectRatio.story9_16,
                          isSelected:
                              viewState.aspectRatio == StudioAspectRatio.story9_16,
                        ),
                        const SizedBox(width: 2),
                        _buildRatioChip(
                          context,
                          ratio: StudioAspectRatio.post1_1,
                          isSelected:
                              viewState.aspectRatio == StudioAspectRatio.post1_1,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),

              // Reset Stickers Button
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                tooltip: 'Reset sticker',
                onPressed: () {
                  controller.resetStickers();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Đã khôi phục bộ sticker mặc định!'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),

        // Second Row: Toggle Hide Cumulative + Source Switcher + Scale Reminder
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              // Privacy Toggle Pill
              InkWell(
                onTap: controller.toggleHideCumulative,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? scheme.surfaceContainerHigh : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF334155)
                          : const Color(0xFFE2E8F0),
                      width: 1,
                    ),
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
                            ? const Color(0xFFEF4444)
                            : const Color(0xFF10B981),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'GPA Tích lũy: ',
                        style: TextStyle(
                          fontFamily: AppConstants.fontFamily,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        viewState.hideCumulative ? 'Đã Ẩn' : 'Hiện',
                        style: TextStyle(
                          fontFamily: AppConstants.fontFamily,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: viewState.hideCumulative
                              ? const Color(0xFFEF4444)
                              : const Color(0xFF10B981),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),

              // Source Switcher Pill
              InkWell(
                onTap: () => _showSourceSheet(context),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? scheme.surfaceContainerHigh : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF334155)
                          : const Color(0xFFE2E8F0),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('📌', style: TextStyle(fontSize: 11)),
                      const SizedBox(width: 4),
                      Text(
                        viewState.payload.sourceBranchLabel,
                        style: TextStyle(
                          fontFamily: AppConstants.fontFamily,
                          fontSize: 10,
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

              // Active Scale Reminder if not selected
              if (!viewState.hasSelectedScale) ...[
                InkWell(
                  onTap: onTapSelectScale,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFF59E0B),
                        width: 1,
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('🏫', style: TextStyle(fontSize: 11)),
                        SizedBox(width: 4),
                        Text(
                          'Chọn trường để hiện lên thẻ',
                          style: TextStyle(
                            fontFamily: AppConstants.fontFamily,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFB45309),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],

              // Quick Palette Chip
              InkWell(
                onTap: onTapSelectPalette,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? scheme.surfaceContainerHigh : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF334155)
                          : const Color(0xFFE2E8F0),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        viewState.selectedPalette.emoji,
                        style: const TextStyle(fontSize: 11),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        viewState.selectedPalette.name,
                        style: TextStyle(
                          fontFamily: AppConstants.fontFamily,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRatioChip(
    BuildContext context, {
    required StudioAspectRatio ratio,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => controller.setAspectRatio(ratio),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF4F46E5) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              ratio.icon,
              size: 12,
              color: isSelected ? Colors.white : Colors.grey.shade600,
            ),
            const SizedBox(width: 3),
            Text(
              ratio.label,
              style: TextStyle(
                fontFamily: AppConstants.fontFamily,
                fontSize: 9.5,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? Colors.white : Colors.grey.shade700,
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
                  'Chọn Nguồn Dữ Liệu Tạo Thẻ',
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
                    'Chiến lược kỳ tới (Tab 1)',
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
                    'Kết quả kỳ này (Tab 2)',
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
                    'Học cải thiện D/D+ (Tab 2)',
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
