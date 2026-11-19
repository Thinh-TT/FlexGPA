import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/flex_card.dart';
import 'package:flexgpa/core/widgets/grade_badge.dart';
import 'package:flexgpa/core/widgets/primary_gradient_button.dart';
import 'package:flexgpa/core/widgets/theme_toggle_pill.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholder shell for Tab 3 (FlexGPA Studio v1) built in T05.
class FlexStudioScreen extends StatelessWidget {
  const FlexStudioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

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
                        AppConstants.studioTagline,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppConstants.spaceSm),
                const ThemeTogglePill(),
              ],
            ),
            const SizedBox(height: AppConstants.spaceMd),
            FlexCard(
              gradient: flex.heroGradient,
              showNeonGlow: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      GradeBadge(
                        label: 'Receiptify GPA',
                        tone: GradeBadgeTone.neutral,
                      ),
                      GradeBadge(
                        label: 'GPA Wrapped',
                        tone: GradeBadgeTone.safe,
                      ),
                      GradeBadge(
                        label: 'Gacha / Quest',
                        tone: GradeBadgeTone.warning,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spaceMd),
                  Text(
                    'Xưởng Chế Thẻ Điểm & Meme Viral',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppConstants.spaceXs),
                  Text(
                    '3 mẫu thẻ cốt lõi, 15 sticker tương tác kéo-thả-xoay-zoom và xuất ảnh 9:16 / 1:1 sắc nét lưu thẳng vào thư viện.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceMd),
                  PrimaryGradientButton(
                    label: 'Sẵn sàng từ Epic T05',
                    leadingIcon: Icons.auto_awesome,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'FlexGPA Studio đầy đủ sẽ được kích hoạt tại T05!',
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
