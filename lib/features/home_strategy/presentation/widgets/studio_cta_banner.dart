import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:material_ui/material_ui.dart';

/// Compact gradient CTA banner packaging target strategy into FlexGPA Studio.
class StudioCtaBanner extends StatelessWidget {
  const StudioCtaBanner({super.key, required this.onTapFlexNow});

  final VoidCallback onTapFlexNow;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final FlexThemeExtension flex = context.flexTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: flex.ctaGradient,
        borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
        boxShadow: [
          BoxShadow(
            color: flex.neonGlowColor,
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Tạo thẻ mục tiêu kỳ tới',
              style: theme.textTheme.titleSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: onTapFlexNow,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF3730A3),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              textStyle: const TextStyle(
                fontFamily: AppConstants.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w800,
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
