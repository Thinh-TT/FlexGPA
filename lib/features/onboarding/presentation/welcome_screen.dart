import 'dart:async';

import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/app_typography.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/primary_gradient_button.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Concise single-page Welcome screen shown only on first launch before School Setup.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext ctx, BoxConstraints constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.spaceLg,
                AppConstants.spaceLg,
                AppConstants.spaceLg,
                AppConstants.spaceLg,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - AppConstants.spaceLg * 2,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 12),
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'FG',
                            style: AppTypography.headlineMd.copyWith(
                              color: scheme.onPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Làm chủ GPA\ntrong 10 giây',
                          style: AppTypography.headlineLg.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w600,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tính nhanh, lên kế hoạch điểm và theo dõi lịch thi ngay trên máy.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 24),
                        const _WelcomeFeatureTile(
                          icon: Icons.calculate_outlined,
                          title: 'Chiến lược & Tính nóng GPA',
                          subtitle:
                              'Biết ngay cần thi cuối kỳ bao nhiêu điểm và môn D/D+ nào đáng học lại nhất.',
                        ),
                        const SizedBox(height: 12),
                        const _WelcomeFeatureTile(
                          icon: Icons.auto_awesome_outlined,
                          title: 'FlexGPA Studio',
                          subtitle:
                              'Biến kết quả & mục tiêu thành thẻ Story đẹp mắt chỉ với 1 chạm.',
                        ),
                        const SizedBox(height: 12),
                        const _WelcomeFeatureTile(
                          icon: Icons.alarm_rounded,
                          title: 'Lịch thi & Widget đếm ngược',
                          subtitle:
                              'Nhắc giờ thi kèm điểm mục tiêu ngay ngoài màn hình chính.',
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.offline_bolt_outlined,
                                size: 15,
                                color: scheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  '100% Offline • Không cần đăng nhập',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          PrimaryGradientButton(
                            label: 'Bắt đầu',
                            trailingIcon: Icons.arrow_forward_rounded,
                            onPressed: () {
                              unawaited(HapticFeedback.selectionClick());
                              context.go(AppConstants.routeSchoolSetup);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _WelcomeFeatureTile extends StatelessWidget {
  const _WelcomeFeatureTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: flex.cardSurface,
        borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
        border: Border.all(color: flex.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: flex.subtleSurface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: flex.cardBorder),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 19, color: scheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
