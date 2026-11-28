import 'dart:async';

import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/flex_card.dart';
import 'package:flexgpa/features/home_widget/data/home_widget_sync_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Compact card on Tab 4 letting Android users pin the countdown widget to their
/// Home Screen in 1 tap (or view a 2-step guide if the launcher blocks pinning).
class PinWidgetBannerCard extends ConsumerWidget {
  const PinWidgetBannerCard({super.key});

  Future<void> _onPinPressed(
    BuildContext context,
    WidgetRef ref,
    bool pinSupported,
  ) async {
    unawaited(HapticFeedback.selectionClick());

    if (!pinSupported) {
      _showManualPinGuide(context);
      return;
    }

    final bool requested = await ref
        .read(homeWidgetSyncServiceProvider)
        .requestPinWidget();

    if (!context.mounted) return;
    if (requested) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Đã gửi yêu cầu ghim Widget — xác nhận trên hộp thoại hệ thống!',
            ),
            duration: Duration(seconds: 2),
          ),
        );
    } else {
      _showManualPinGuide(context);
    }
  }

  void _showManualPinGuide(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogCtx) {
        return AlertDialog(
          title: const Text('Thêm Widget ra Màn hình chính'),
          content: const Text(
            '1. Ra màn hình chính điện thoại và nhấn giữ vào khoảng trống.\n'
            '2. Chọn mục "Widget" → tìm "FlexGPA — Đếm ngược Lịch thi" rồi kéo ra màn hình.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Đã hiểu'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return const SizedBox.shrink();
    }

    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;
    final bool pinSupported =
        ref.watch(isPinWidgetSupportedProvider).value ?? false;

    return FlexCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spaceMd,
        vertical: 12,
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
              border: Border.all(
                color: scheme.primary.withValues(alpha: 0.22),
              ),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.widgets_outlined,
              size: 20,
              color: scheme.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ghim Widget đếm ngược',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Xem ngày thi & điểm CK cần đạt ngay ngoài màn hình chính.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.tonal(
            onPressed: () => _onPinPressed(context, ref, pinSupported),
            style: FilledButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              backgroundColor: flex.subtleSurface,
              foregroundColor: scheme.primary,
              side: BorderSide(color: scheme.primary.withValues(alpha: 0.25)),
            ),
            child: Text(pinSupported ? 'Ghim ngay' : 'Hướng dẫn'),
          ),
        ],
      ),
    );
  }
}
