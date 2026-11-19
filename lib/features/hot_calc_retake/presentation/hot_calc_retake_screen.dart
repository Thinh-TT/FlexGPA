import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/widgets/flex_card.dart';
import 'package:flexgpa/core/widgets/grade_badge.dart';
import 'package:flexgpa/core/widgets/theme_toggle_pill.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholder shell for Tab 2 (Tính nóng GPA & Học cải thiện D/D+) built in T04.
class HotCalcRetakeScreen extends StatelessWidget {
  const HotCalcRetakeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('hot_calc_retake_scroll'),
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
                        'Tính Điểm & Cải Thiện',
                        style: theme.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Nhập điểm thành phần, nhập thẳng & tối ưu học lại D/D+',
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Tính nóng GPA kỳ hiện tại',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      const GradeBadge(
                        label: '2 chế độ nhập',
                        tone: GradeBadgeTone.neutral,
                        compact: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  Text(
                    'Hỗ trợ nhập điểm thành phần theo tỷ lệ trường và nhập thẳng điểm tổng kết hệ 10, kèm tính ngược điểm thi cuối kỳ tối thiểu.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceMd),
            FlexCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Đề xuất Môn Học Cải Thiện',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      const GradeBadge(
                        label: 'Đặc trị D / D+',
                        tone: GradeBadgeTone.warning,
                        compact: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  Text(
                    'Xếp hạng các môn điểm thấp theo độ bật +ΔGPA cao nhất để lên kế hoạch gỡ điểm sang kỳ sau.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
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
