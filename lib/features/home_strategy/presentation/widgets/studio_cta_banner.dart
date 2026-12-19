import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/app_typography.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:material_ui/material_ui.dart';

/// Editorial Terracotta CTA banner packaging target strategy into FlexGPA Studio.
class StudioCtaBanner extends StatelessWidget {
  const StudioCtaBanner({super.key, required this.onTapFlexNow});

  final VoidCallback onTapFlexNow;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: flex.actionColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
      ),
      child: Row(
        children: [
          Icon(
            Icons.auto_awesome_rounded,
            color: flex.onActionColor,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Tạo thẻ mục tiêu kỳ tới',
              style: AppTypography.titleMd.copyWith(
                fontFamily: AppConstants.displayFontFamily,
                fontWeight: FontWeight.w600,
                color: flex.onActionColor,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: onTapFlexNow,
            style: ElevatedButton.styleFrom(
              backgroundColor: scheme.surface,
              foregroundColor: scheme.onSurface,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              textStyle: const TextStyle(
                fontFamily: AppConstants.fontFamily,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Flex ngay'),
                SizedBox(width: 4),
                Icon(Icons.arrow_forward_rounded, size: 15),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
