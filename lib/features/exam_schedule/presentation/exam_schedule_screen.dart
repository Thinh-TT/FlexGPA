import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/widgets/flex_card.dart';
import 'package:flexgpa/core/widgets/grade_badge.dart';
import 'package:flexgpa/core/widgets/theme_toggle_pill.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholder shell for Tab 4 (Lịch thi & Cấu hình thang điểm) built in T06.
class ExamScheduleScreen extends StatelessWidget {
  const ExamScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('exam_schedule_scroll'),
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
                        'Lịch Thi & Thang Điểm',
                        style: theme.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Đếm ngược lịch thi, thông báo nhắc lịch & 5+1 thang điểm',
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
                          'Thang điểm quy đổi theo trường',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      const GradeBadge(
                        label: 'Chưa chọn',
                        tone: GradeBadgeTone.neutral,
                        compact: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  Text(
                    'Mở app lần đầu luôn để trống để bạn tự chọn 1 trong 5 bộ thang điểm chuẩn đại học Việt Nam hoặc tạo thang điểm tùy chỉnh.',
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
                  Text(
                    'Đếm ngược & Nhắc lịch thi cục bộ',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  Text(
                    'Theo dõi giờ G ngay trong ứng dụng và nhận thông báo nhắc trước 3 ngày, 1 ngày và 2 giờ.',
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
