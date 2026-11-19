import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/app_typography.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/flex_card.dart';
import 'package:flexgpa/core/widgets/grade_badge.dart';
import 'package:flexgpa/core/widgets/primary_gradient_button.dart';
import 'package:flexgpa/core/widgets/theme_toggle_pill.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

/// Placeholder shell for Tab 1 (Tính GPA & Chiến lược kỳ tới) built in T03.
class HomeStrategyScreen extends StatelessWidget {
  const HomeStrategyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('home_strategy_scroll'),
        padding: const EdgeInsets.fromLTRB(
          AppConstants.spaceMd,
          AppConstants.spaceSm,
          AppConstants.spaceMd,
          AppConstants.spaceLg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Brand Header + ThemeTogglePill
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppConstants.appName,
                        style: AppTypography.headlineMd.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppConstants.appTagline,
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

            // Empty-by-default school / grading scale prompt (Rule #1: no hardcoded university).
            FlexCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              onTap: () => context.go(AppConstants.routeExams),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: const Text('🎓', style: TextStyle(fontSize: 16)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Chọn trường / Thang điểm của bạn',
                      style: theme.textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const GradeBadge(
                    label: 'Chưa chọn',
                    tone: GradeBadgeTone.neutral,
                    compact: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceMd),

            // Hero Preview Card verifying Plus Jakarta Sans Vietnamese diacritics & Dual Theme
            FlexCard(
              gradient: flex.heroGradient,
              showNeonGlow: true,
              padding: const EdgeInsets.all(AppConstants.spaceLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'GPA TÍCH LŨY MỤC TIÊU',
                    style: theme.textTheme.labelMedium?.copyWith(
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  Text(
                    '0.00',
                    style: AppTypography.displayHero.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                  Text('/ 4.00', style: theme.textTheme.bodySmall),
                  const SizedBox(height: AppConstants.spaceMd),
                  const Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      GradeBadge(
                        label: 'A • Xuất sắc',
                        tone: GradeBadgeTone.safe,
                      ),
                      GradeBadge(
                        label: 'D+ ⚠️ Cải thiện',
                        tone: GradeBadgeTone.warning,
                      ),
                      GradeBadge(
                        label: 'F ❌ Học lại',
                        tone: GradeBadgeTone.danger,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spaceMd),
                  Text(
                    'Kiểm tra hiển thị tiếng Việt: Ă Â Đ Ê Ô Ơ Ư — Tính GPA nhanh trong 10 giây, hoàn toàn ngoại tuyến.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceMd),

            // Placeholder overview card for T03
            FlexCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Chiến lược điểm kỳ tới',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppConstants.spaceXs),
                  Text(
                    'Nhập 4 chỉ số nền tảng và kéo thanh mục tiêu GPA để nhận 2 phương án tổ hợp điểm chữ phù hợp quy chế trường bạn.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceMd),
                  PrimaryGradientButton(
                    label: 'Mở FlexGPA Studio',
                    leadingIcon: Icons.auto_awesome,
                    trailingIcon: Icons.arrow_forward_rounded,
                    onPressed: () => context.go(AppConstants.routeStudio),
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
