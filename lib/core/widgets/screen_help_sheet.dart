import 'dart:async';

import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/app_typography.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Identifies which screen, sub-tab, or modal sheet is requesting contextual help.
enum HelpTopic {
  homeStrategy,
  hotCalc,
  retake,
  flexStudio,
  examSchedule,
  settings,
  customScaleEditor,
  addEditExam,
  addEditCourse,
  addEditRetake,
  quickMetrics,
  schoolSetup,
}

class _HelpStep {
  const _HelpStep({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;
}

class _HelpGuideContent {
  const _HelpGuideContent({
    required this.emoji,
    required this.title,
    required this.summary,
    required this.steps,
    required this.tip,
  });

  final String emoji;
  final String title;
  final String summary;
  final List<_HelpStep> steps;
  final String tip;
}

const Map<HelpTopic, _HelpGuideContent> _helpContents =
    <HelpTopic, _HelpGuideContent>{
      HelpTopic.homeStrategy: _HelpGuideContent(
        emoji: '🎯',
        title: 'Tổng quan & Chiến lược GPA',
        summary:
            'Xem nhanh cục diện GPA hiện tại và biết chính xác kỳ tới cần đạt bao nhiêu điểm để giữ bằng Giỏi / Xuất sắc.',
        steps: <_HelpStep>[
          _HelpStep(
            icon: Icons.school_outlined,
            title: 'Chọn thang điểm trường',
            detail:
                'Chạm thanh trường ở trên để áp đúng bảng quy đổi hệ 10 → hệ 4 của trường bạn.',
          ),
          _HelpStep(
            icon: Icons.edit_outlined,
            title: 'Chạm vào 4 ô chỉ số để nhập',
            detail:
                'Nhập Tổng TC khóa, TC đã tích lũy, GPA hiện tại và số TC dự kiến kỳ tới (chỉ mất 10 giây).',
          ),
          _HelpStep(
            icon: Icons.tune_rounded,
            title: 'Kéo mục tiêu ra trường',
            detail:
                'Kéo thanh trượt hoặc chọn nhanh Khá / Giỏi / Xuất sắc để xem ngay GPA kỳ cần đạt và 2 phương án tổ hợp điểm.',
          ),
        ],
        tip:
            'Bấm "Flex ngay" ở cuối trang để đóng gói mục tiêu thành thẻ Story đăng mạng xã hội.',
      ),
      HelpTopic.hotCalc: _HelpGuideContent(
        emoji: '⚡',
        title: 'Tính điểm kỳ này',
        summary:
            'Tính nóng GPA học kỳ hiện tại và GPA tích lũy mới ngay khi giảng viên trả điểm lẻ tẻ từng môn.',
        steps: <_HelpStep>[
          _HelpStep(
            icon: Icons.swap_horiz_rounded,
            title: 'Chọn chế độ nhập điểm',
            detail:
                'Dùng "Thành phần" (Quá trình + Cuối kỳ theo tỷ lệ 50/50, 40/60...) hoặc "Nhập thẳng" điểm tổng kết hệ 10.',
          ),
          _HelpStep(
            icon: Icons.add_circle_outline_rounded,
            title: 'Thêm môn và gõ điểm trực tiếp',
            detail:
                'Chỉ cần nhập Điểm Quá trình, app tự tính ngược điểm Thi Cuối kỳ tối thiểu cần đạt để lấy A, B+, B hoặc qua môn.',
          ),
          _HelpStep(
            icon: Icons.event_outlined,
            title: 'Đặt lịch thi 1 chạm',
            detail:
                'Chạm "Đặt lịch thi" ngay dưới thẻ môn để liên kết sang Tab Lịch thi và theo dõi điểm mục tiêu.',
          ),
        ],
        tip:
            'Mỗi môn có thể đổi riêng chế độ hoặc tỷ lệ QT/CK bằng nút tỷ lệ ở góc trên phải của thẻ môn.',
      ),
      HelpTopic.retake: _HelpGuideContent(
        emoji: '🔁',
        title: 'Học cải thiện (D / D+)',
        summary:
            'Tìm ra môn điểm thấp nào học lại sẽ giúp kéo GPA tích lũy lên mạnh nhất (ROI +ΔGPA cao nhất).',
        steps: <_HelpStep>[
          _HelpStep(
            icon: Icons.add_rounded,
            title: 'Thêm các môn điểm thấp',
            detail:
                'Nhập nhanh các môn đang bị D, D+, C (số tín chỉ & điểm cũ). App tự ưu tiên cảnh báo môn đạt có điều kiện.',
          ),
          _HelpStep(
            icon: Icons.leaderboard_rounded,
            title: 'Xem thứ hạng ưu tiên #1, #2',
            detail:
                'Hệ thống xếp hạng tự động theo độ bật +ΔGPA khi cải thiện lên B+ hoặc A.',
          ),
          _HelpStep(
            icon: Icons.checklist_rounded,
            title: 'Đưa vào kế hoạch kỳ sau',
            detail:
                'Chạm để gom các môn muốn học lại và xem tổng mức tăng GPA tích lũy dự kiến.',
          ),
        ],
        tip:
            'Nhớ nhập đúng Số tín chỉ đã tích lũy ở Tab Tổng quan để công thức +ΔGPA tính chính xác nhất.',
      ),
      HelpTopic.flexStudio: _HelpGuideContent(
        emoji: '✨',
        title: 'FlexGPA Studio',
        summary:
            'Biến bảng điểm, mục tiêu kỳ tới hoặc kế hoạch gỡ điểm thành thẻ ảnh cực chất để chia sẻ Story / Post.',
        steps: <_HelpStep>[
          _HelpStep(
            icon: Icons.style_outlined,
            title: 'Chọn mẫu thẻ & nguồn dữ liệu',
            detail:
                'Chuyển nhanh giữa Hóa đơn Receipt, GPA Wrapped, Thẻ Gacha/Quest và chọn nguồn dữ liệu ở thanh trên.',
          ),
          _HelpStep(
            icon: Icons.auto_awesome_outlined,
            title: 'Trang trí Meme, Màu & Chữ',
            detail:
                'Chạm sticker để dán lên thẻ; kéo di chuyển trực tiếp trên thẻ hoặc dùng thanh trượt để phóng to / xoay.',
          ),
          _HelpStep(
            icon: Icons.download_rounded,
            title: 'Lưu HD hoặc Chia sẻ 1 chạm',
            detail:
                'Chọn tỷ lệ 9:16 (Story) hoặc 1:1 (Post), bật ẩn GPA tích lũy nếu muốn giữ riêng tư rồi bấm Tải ảnh HD.',
          ),
        ],
        tip:
            'Chạm vào khoảng trống trên thẻ để bỏ khung chọn sticker; bấm nút ↺ trên thanh công cụ để khôi phục bộ sticker mặc định.',
      ),
      HelpTopic.examSchedule: _HelpGuideContent(
        emoji: '⏰',
        title: 'Chiến trường Lịch thi',
        summary:
            'Đếm ngược thời gian tới giờ thi, theo dõi điểm thi cuối kỳ tối thiểu cần đạt và nhắc lịch ôn tập.',
        steps: <_HelpStep>[
          _HelpStep(
            icon: Icons.add_alarm_rounded,
            title: 'Thêm lịch thi & liên kết môn',
            detail:
                'Bấm "+ Thêm" và chọn nhanh môn từ Tab Học phần để tự điền tên môn, tín chỉ và điểm quá trình.',
          ),
          _HelpStep(
            icon: Icons.track_changes_rounded,
            title: 'Theo dõi điểm CK mục tiêu',
            detail:
                'Xem ngay cần thi cuối kỳ tối thiểu bao nhiêu để đạt A / B+ và chạm đổi mục tiêu trực tiếp trên thẻ.',
          ),
          _HelpStep(
            icon: Icons.event_available_rounded,
            title: 'Xuất 1 chạm sang Lịch điện thoại',
            detail:
                'Bấm "Thêm vào Lịch điện thoại" để đẩy môn thi kèm phòng thi & điểm mục tiêu vào Google/Samsung Calendar.',
          ),
        ],
        tip:
            'Vào mục "Cài đặt" ngay kế bên để ghim Widget đếm ngược ra màn hình chính điện thoại.',
      ),
      HelpTopic.settings: _HelpGuideContent(
        emoji: '⚙️',
        title: 'Thang điểm & Cài đặt',
        summary:
            'Tùy chỉnh quy chế quy đổi điểm của trường bạn, giao diện Sáng/Tối và ghim Widget màn hình chính.',
        steps: <_HelpStep>[
          _HelpStep(
            icon: Icons.school_outlined,
            title: 'Chọn Preset hoặc Tự tạo thang điểm',
            detail:
                'Chạm 1 trong 5 bộ thang điểm đại học phổ biến hoặc chọn "Tùy chỉnh" để tự nhập mốc điểm hệ 10 → hệ 4.',
          ),
          _HelpStep(
            icon: Icons.rule_rounded,
            title: 'Bật/Tắt làm tròn 0.5 & Tỷ lệ QT/CK',
            detail:
                'Thiết lập tỷ lệ thành phần mặc định và quy tắc làm tròn điểm thành phần đến 0.5 nếu trường áp dụng.',
          ),
          _HelpStep(
            icon: Icons.widgets_outlined,
            title: 'Giao diện & Home Screen Widget',
            detail:
                'Chuyển chế độ Sáng / Tối / Hệ thống và ghim Widget đếm ngược lịch thi ra màn hình chính Android.',
          ),
        ],
        tip:
            'Mọi dữ liệu của bạn được lưu 100% ngoại tuyến (Offline) trên máy, không cần tạo tài khoản.',
      ),
      HelpTopic.customScaleEditor: _HelpGuideContent(
        emoji: '⚙️',
        title: 'Thiết lập thang điểm tùy chỉnh',
        summary:
            'Tạo bảng quy đổi điểm hệ 10 → hệ 4 riêng nếu trường của bạn không nằm trong 5 bộ thang điểm có sẵn.',
        steps: <_HelpStep>[
          _HelpStep(
            icon: Icons.copy_all_rounded,
            title: 'Khởi tạo nhanh từ Preset gần nhất',
            detail:
                'Chạm 1 bộ có sẵn ở hàng trên để sao chép khung điểm rồi chỉ sửa lại các mốc khác biệt.',
          ),
          _HelpStep(
            icon: Icons.edit_outlined,
            title: 'Chỉnh sửa hoặc thêm bậc điểm',
            detail:
                'Chạm biểu tượng bút chì trên từng bậc để đổi chữ (A+, A, B+...), khoảng điểm hệ 10 và hệ 4.',
          ),
          _HelpStep(
            icon: Icons.auto_fix_high_rounded,
            title: 'Bấm "Tự nối khoảng" nếu báo lỗi',
            detail:
                'Hệ thống tự nối liền mạch các cận điểm từ 10.0 xuống 0.0 để không bị hở hay trùng khoảng.',
          ),
        ],
        tip:
            'Bật công tắc "Làm tròn điểm thành phần đến 0.5" nếu quy chế trường bạn làm tròn điểm QT/CK đến 0.5.',
      ),
      HelpTopic.addEditExam: _HelpGuideContent(
        emoji: '🗓️',
        title: 'Thêm / Sửa lịch thi & Đồ án',
        summary:
            'Tạo lịch thi có đếm ngược, tự tính điểm thi cuối kỳ tối thiểu cần đạt và nhắc lịch tự động.',
        steps: <_HelpStep>[
          _HelpStep(
            icon: Icons.link_rounded,
            title: 'Liên kết nhanh môn học kỳ này',
            detail:
                'Chạm vào tên môn ở hàng trên cùng để tự điền tên môn, số TC, tỷ lệ và hiện ngay điểm CK cần đạt.',
          ),
          _HelpStep(
            icon: Icons.track_changes_rounded,
            title: 'Chọn hạng mục tiêu muốn theo dõi',
            detail:
                'Khi môn đã có điểm quá trình, chọn mục tiêu (A, B+, B...) hoặc để "Tự động" để hiện lên thẻ thi & Widget.',
          ),
          _HelpStep(
            icon: Icons.checklist_rounded,
            title: 'Đặt ngày giờ, phòng & checklist ôn thi',
            detail:
                'Chọn ngày giờ thi, nhập phòng thi và bấm "Tạo 3 việc mẫu" để theo dõi tiến độ ôn tập nhanh.',
          ),
        ],
        tip:
            'Sau khi lưu, bạn có thể bấm "Thêm vào Lịch điện thoại" ngay trên thẻ đếm ngược để đồng bộ sang Google/Samsung Calendar.',
      ),
      HelpTopic.addEditCourse: _HelpGuideContent(
        emoji: '📘',
        title: 'Thêm / Sửa môn học kỳ này',
        summary:
            'Nhập thông tin môn học đang học trong kỳ để tính nóng GPA và xem điểm thi cuối kỳ tối thiểu.',
        steps: <_HelpStep>[
          _HelpStep(
            icon: Icons.book_outlined,
            title: 'Nhập tên môn & số tín chỉ',
            detail:
                'Điền tên môn và chọn nhanh số tín chỉ (2, 3, 4, 5 TC hoặc chỉnh bằng nút − / +).',
          ),
          _HelpStep(
            icon: Icons.swap_horiz_rounded,
            title: 'Chọn Thành phần hoặc Nhập thẳng',
            detail:
                'Chọn "Thành phần" để nhập QT + CK theo tỷ lệ (50/50, 40/60...), hoặc "Nhập thẳng" nếu đã có điểm tổng kết hệ 10.',
          ),
          _HelpStep(
            icon: Icons.lightbulb_outline_rounded,
            title: 'Để trống điểm CK để xem gợi ý',
            detail:
                'Nếu chưa thi cuối kỳ, chỉ cần nhập Điểm QT — app sẽ tự tính điểm CK tối thiểu cho từng hạng A / B+ / B.',
          ),
        ],
        tip:
            'Bạn có thể sửa điểm trực tiếp ngay ngoài thẻ môn mà không cần mở lại cửa sổ này.',
      ),
      HelpTopic.addEditRetake: _HelpGuideContent(
        emoji: '📈',
        title: 'Thêm môn học cải thiện',
        summary:
            'Nhập các môn điểm thấp (D, D+, C...) để tính độ bật +ΔGPA khi học lại và chọn môn "lời" nhất.',
        steps: <_HelpStep>[
          _HelpStep(
            icon: Icons.menu_book_outlined,
            title: 'Nhập tên môn & số tín chỉ',
            detail:
                'Môn có số tín chỉ càng cao (3–4 TC) thì độ bật GPA khi học lại càng lớn.',
          ),
          _HelpStep(
            icon: Icons.grade_outlined,
            title: 'Chọn điểm hiện tại',
            detail:
                'Gõ điểm hệ 10 cũ (app tự suy ra điểm chữ) hoặc chạm thẳng chip điểm chữ hiện tại (D, D+, C...).',
          ),
          _HelpStep(
            icon: Icons.flag_outlined,
            title: 'Chọn mục tiêu học lại',
            detail:
                'Chọn mức điểm kỳ vọng (thường là B+ hoặc A) rồi bấm xếp hạng độ bật +ΔGPA.',
          ),
        ],
        tip:
            'Thuật toán sẽ tự đặt môn mang lại +ΔGPA cao nhất lên vị trí #1 Tối ưu nhất.',
      ),
      HelpTopic.quickMetrics: _HelpGuideContent(
        emoji: '🧮',
        title: 'Cập nhật 4 chỉ số nền tảng',
        summary:
            'Chỉ cần 4 con số cơ bản lấy từ cổng đào tạo của trường để dự báo chiến lược GPA mà không cần nhập lại từng môn từ năm nhất.',
        steps: <_HelpStep>[
          _HelpStep(
            icon: Icons.school_outlined,
            title: 'Tổng TC khóa & TC đã tích lũy',
            detail:
                'Nhập tổng số tín chỉ chương trình học (vd 135 TC) và số tín chỉ bạn đã hoàn thành tính đến hết kỳ trước.',
          ),
          _HelpStep(
            icon: Icons.analytics_outlined,
            title: 'GPA tích lũy hiện tại (hệ 4.0)',
            detail:
                'Nhập GPA tích lũy hiện có (hỗ trợ cả dấu chấm 3.15 hoặc dấu phẩy 3,15).',
          ),
          _HelpStep(
            icon: Icons.calendar_today_rounded,
            title: 'Số tín chỉ dự kiến kỳ tới',
            detail:
                'Nhập số tín chỉ dự định đăng ký kỳ sau để tính chính xác GPA kỳ cần đạt.',
          ),
        ],
        tip:
            'Nếu bạn là sinh viên năm nhất chưa có điểm, chạm nhanh nút "Năm nhất (0 TC)" ở trên.',
      ),
      HelpTopic.schoolSetup: _HelpGuideContent(
        emoji: '🏫',
        title: 'Chọn trường / Thang điểm',
        summary:
            'Chọn đúng bộ quy đổi điểm hệ 10 → chữ → hệ 4 theo quy chế đào tạo của trường bạn.',
        steps: <_HelpStep>[
          _HelpStep(
            icon: Icons.touch_app_outlined,
            title: 'Chạm 1 chạm để áp dụng ngay',
            detail:
                'Mỗi preset tự đồng bộ bảng điểm chữ, tỷ lệ QT/CK gợi ý và quy tắc làm tròn phù hợp.',
          ),
          _HelpStep(
            icon: Icons.tune_rounded,
            title: 'Không thấy trường của bạn?',
            detail:
                'Chọn "Tự tạo thang điểm riêng" ở cuối danh sách để tự nhập bảng quy đổi chuẩn theo sổ tay sinh viên.',
          ),
          _HelpStep(
            icon: Icons.sync_rounded,
            title: 'Đổi bất cứ lúc nào',
            detail:
                'Đổi trường sẽ tự động tính lại toàn bộ điểm chữ & gợi ý mà không làm mất dữ liệu bạn đã nhập.',
          ),
        ],
        tip:
            'Bạn có thể xem đầy đủ ma trận quy đổi 3×3 của thang điểm đang dùng trong mục Lịch thi → Cài đặt.',
      ),
    };

/// Circular `(?)` icon button placed consistently on the top-right of every screen.
class ScreenHelpButton extends StatelessWidget {
  const ScreenHelpButton({
    super.key,
    required this.topic,
  });

  final HelpTopic topic;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    return Semantics(
      button: true,
      label: 'Hướng dẫn sử dụng màn hình hiện tại',
      child: Tooltip(
        message: 'Hướng dẫn màn hình này',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              unawaited(HapticFeedback.selectionClick());
              unawaited(showScreenHelpSheet(context, topic: topic));
            },
            borderRadius: BorderRadius.circular(AppConstants.radiusFull),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: flex.subtleSurface,
                shape: BoxShape.circle,
                border: Border.all(color: flex.cardBorder, width: 1),
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.help_outline_rounded,
                size: 19,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens a concise, contextual guide bottom sheet tailored to [topic].
Future<void> showScreenHelpSheet(
  BuildContext context, {
  required HelpTopic topic,
}) {
  final _HelpGuideContent content = _helpContents[topic]!;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (BuildContext sheetContext) {
      final ThemeData theme = Theme.of(sheetContext);
      final ColorScheme scheme = theme.colorScheme;
      final FlexThemeExtension flex = sheetContext.flexTheme;

      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.spaceMd,
          AppConstants.spaceSm,
          AppConstants.spaceMd,
          AppConstants.spaceMd,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                ),
              ),
            ),
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    content.emoji,
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hướng dẫn nhanh',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                      Text(
                        content.title,
                        style: AppTypography.headlineSm.copyWith(
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Đóng',
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              content.summary,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 10),
            for (int i = 0; i < content.steps.length; i++) ...[
              _HelpStepTile(
                stepNumber: i + 1,
                step: content.steps[i],
                scheme: scheme,
                flex: flex,
              ),
              if (i < content.steps.length - 1) const SizedBox(height: 6),
            ],
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: scheme.primaryContainer.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
                border: Border.all(
                  color: scheme.primary.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.tips_and_updates_rounded,
                    size: 18,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      content.tip,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: () => Navigator.of(sheetContext).pop(),
              child: const Text('Đã hiểu'),
            ),
          ],
        ),
      );
    },
  );
}

class _HelpStepTile extends StatelessWidget {
  const _HelpStepTile({
    required this.stepNumber,
    required this.step,
    required this.scheme,
    required this.flex,
  });

  final int stepNumber;
  final _HelpStep step;
  final ColorScheme scheme;
  final FlexThemeExtension flex;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: flex.subtleSurface,
        borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
        border: Border.all(color: flex.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: scheme.primary,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              '$stepNumber',
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(step.icon, size: 15, color: scheme.primary),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        step.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  step.detail,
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
