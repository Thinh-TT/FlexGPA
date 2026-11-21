# T06 — Màn 4: Lịch Thi, Local Notification & Cấu Hình Thang Điểm (5 Presets + Custom)

> **Epic:** `T06` | **Lịch trình:** Ngày 13 – 14 | **Trạng thái:** `[x] Đã hoàn thành`  
> **Prerequisites:** Hoàn thành [T01](./T01_project_setup_and_theme.md) – [T05](./T05_flex_studio_v1.md).  
> **Tài liệu tham chiếu:** [Product Spec §2, §4 (Nhóm 4), §5](../flexgpa_product_spec.md) • [UI Preview Màn 4](../ui_design_preview.md#4-màn-hình-lịch-thi-widget-đếm-ngược--cấu-hình-thang-điểm-trường-light-mode) • [HTML Light](../ui_preview/screen4_light_exam_scale.html) • [HTML Dark](../ui_preview/screen4_exam_scale.html)

---

## 1. Mục Tiêu Epic

Hoàn thiện **Tab 4 (`Lịch thi`)** kết hợp 2 khối tính năng quan trọng giúp giữ chân người dùng và cá nhân hóa quy chế trường:
1. **Lịch thi & Đếm ngược Deadline:** Đếm ngược live trong ứng dụng cho môn thi gần nhất, quản lý CRUD lịch thi/đồ án, và tự động đặt **Local Notification** trước **3 ngày, 1 ngày, và 2 giờ**.
2. **Cấu hình Giao diện & Hệ thống Thang điểm đầy đủ:** Chuyển 3 chế độ giao diện (`Sáng / Tối / Hệ thống`), chọn nhanh **5 Preset đại học**, bật/tắt làm tròn `0.5`, và **Trình chỉnh sửa Thang điểm Tùy chỉnh (Preset 6 – Custom Scale Editor)** có kiểm tra hợp lệ real-time.

> **Lưu ý ranh giới Phase 1:** **KHÔNG** triển khai `Home Screen Widget` (`home_widget`) và **KHÔNG** đặt nút chết *"Đồng bộ Apple / Google Calendar"* trong Phase 1 — `home_widget` sẽ được làm trọn vẹn ở **Phase 2**.

---

## 2. Cấu Trúc File Tạo Mới Trong Epic Này

```text
lib/features/
├── exam_schedule/
│   ├── data/
│   │   └── notification_service.dart            # Wrapper flutter_local_notifications + timezone
│   └── presentation/
│       ├── exam_and_settings_screen.dart        # Màn hình chính Tab 4 (hỗ trợ ?section=scale)
│       ├── exam_schedule_controller.dart        # Riverpod Notifier nối ExamRepository + NotificationService
│       └── widgets/
│           ├── theme_and_weight_card.dart       # Segmented Sáng/Tối/Hệ thống + callout trọng số mặc định
│           ├── exam_countdown_hero_card.dart    # In-app Countdown live (Ngày:Giờ:Phút) cho môn thi gần nhất
│           ├── exam_timeline_list.dart          # Danh sách hạn chót sắp đến + empty state + đánh dấu hoàn thành
│           └── add_edit_exam_sheet.dart         # Bottom Sheet CRUD Lịch thi / Đồ án (Date/TimePicker, phòng, trọng số)
└── grading_scale/
    └── presentation/
        ├── grading_scale_section.dart           # Card chọn 5 Presets + Custom, lưới 3×3 bậc điểm & công tắc làm tròn 0.5
        └── custom_scale_editor_sheet.dart       # Màn hình / Full-height Bottom Sheet chỉnh sửa Preset 6 Custom Scale
```

---

## 3. Danh Sách Sub-task Chi Tiết

### `[x]` T06.1 — Khối Cấu Hình Giao Diện (3 Chế Độ) & Trọng Số Thành Phần
- Xây dựng `ThemeAndWeightCard`:
  - Segmented Control 3 chế độ: `☀️ Sáng (Mặc định)` | `🌙 Tối (Cyber Neon)` | `📱 Hệ thống` nối trực tiếp với `themeModeProvider`.
  - Box callout hiển thị **Tỷ lệ điểm thành phần** hiện hành (nếu chưa chọn trường/tỷ lệ thì hiển thị *"Chưa chọn tỷ lệ — Chạm để thiết lập"* thay vì gán cứng `50/50`) kèm nút chọn nhanh tỷ lệ `50/50`, `40/60`, `30/70` hoặc tùy chỉnh `%`.
- **Acceptance Criteria:** Chuyển 3 chế độ Theme mượt mà, lưu ngay vào `SharedPreferences`; chọn/sửa trọng số đồng bộ lập tức sang Tab 2.

### `[x]` T06.2 — In-App Countdown Hero Card & Quản Lý Lịch Thi / Đồ Án (CRUD)
- **Header:** Tiêu đề `⏰ Lịch Thi & Cấu Hình Trường` + nút **`+ Thêm lịch thi`** mở `AddEditExamSheet`.
- **`ExamCountdownHeroCard` (Đếm ngược In-app):**
  - Tự động chọn lịch thi chưa hoàn thành có `examDateTime > DateTime.now()` gần nhất.
  - Đồng hồ live `NGÀY : GIỜ : PHÚT` cập nhật tự động bằng `Timer.periodic(Duration(seconds: 30))` (hủy timer trong `dispose`).
  - Hiển thị Tên môn, Mã HP/TC (nếu có), 3 info pills (`Ngày giờ thi`, `Phòng thi` ví dụ *Khu E - Phòng E1.08.04*, `Hình thức / Trọng số` ví dụ *Trọng số 50% CK* hoặc *Báo cáo Đồ án*), và công tắc bật/tắt `🔔 Nhắc lịch tự động (Trước 3 ngày, 1 ngày, 2 giờ)`.
  - Khi chưa có lịch thi sắp tới: hiển thị Empty Hero Card gọn đẹp mời bấm `+ Thêm lịch thi đầu tiên`.
- **`ExamTimelineList` & `AddEditExamSheet`:**
  - Hiển thị danh sách các lịch thi/đồ án sắp tới sắp theo thời gian tăng dần, vạch màu bên trái theo mức độ gấp (`<= 3 ngày`: Amber/Rose, `> 3 ngày`: Cyan/Indigo), tách nhẹ mục *Đã hoàn thành / Đã qua* có thể thu gọn.
  - Thao tác: chạm vào thẻ để sửa, nút tick để đánh dấu hoàn thành, vuốt để xóa (có Undo Snackbar).
  - Form `AddEditExamSheet`: Tên môn/sự kiện (bắt buộc), Mã HP & Số TC (tùy chọn), Chọn Ngày (`showDatePicker`) + Chọn Giờ (`showTimePicker`), Phòng thi / Địa điểm, Chip chọn nhanh loại/trọng số (`50% CK`, `30% GK`, `Báo cáo Đồ án`, `Tự nhập`), Công tắc bật nhắc lịch (mặc định `true`).
- **Acceptance Criteria:** Thêm/sửa/xóa/hoàn thành lịch thi lưu bền vững xuống Drift SQLite và tự cập nhật ngay Hero Countdown Card.

### `[x]` T06.3 — Dịch Vụ Local Notification (`NotificationService`) Chuẩn Google Play
- Cấu hình `NotificationService` dùng `flutter_local_notifications` + `timezone` (khởi tạo `tz.initializeTimeZones()`, set local timezone `Asia/Ho_Chi_Minh` hoặc timezone thực tế của máy).
- Tạo Android Notification Channel: `id: 'flexgpa_exam_reminders'`, `name: 'Nhắc lịch thi & Đồ án'`, `importance: Importance.high`.
- Khai báo tối thiểu trong `AndroidManifest.xml`:
  - `android.permission.POST_NOTIFICATIONS` (cho Android 13+)
  - `android.permission.RECEIVE_BOOT_COMPLETED` + receiver khôi phục lịch sau khi khởi động lại máy (theo docs chính thức `flutter_local_notifications`).
  - **KHÔNG** khai báo `SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM` — dùng `AndroidScheduleMode.inexactAllowWhileIdle` để an toàn tuyệt đối khi xét duyệt Google Play!
- **Chiến lược xin quyền thân thiện:** Không bật popup xin quyền ngay lúc vừa mở app lần đầu; chỉ gọi `requestNotificationsPermission()` khi người dùng lưu lịch thi đầu tiên có bật nhắc lịch (hoặc bật công tắc nhắc lịch). Nếu user từ chối, vẫn lưu lịch thi bình thường và hiển thị banner gợi ý bật lại quyền trong Cài đặt.
- **Lên lịch 3 mốc nhắc cho mỗi `ExamSchedule`:**
  - Mốc 1: `examDateTime - 3 ngày` (*"Còn 3 ngày nữa thi `<Tên môn>` — phòng `<Phòng>`!"*)
  - Mốc 2: `examDateTime - 1 ngày` (*"Ngày mai thi `<Tên môn>` lúc `<Giờ>` tại `<Phòng>`!"*)
  - Mốc 3: `examDateTime - 2 giờ` (*"Sắp tới giờ G! 2 tiếng nữa thi `<Tên môn>` — `<Phòng>`"*)
  - Chỉ schedule các mốc còn ở tương lai (`scheduledTime.isAfter(now)`).
  - Sinh notification ID xác định duy nhất, lưu mảng ID vào cột `notificationIdsJson` của bảng `exam_schedules` để tự động **hủy sạch** khi tắt công tắc nhắc lịch, đánh dấu hoàn thành, sửa giờ thi hoặc xóa lịch thi.
- **Acceptance Criteria:** Test thực tế tạo 1 lịch thi cách hiện tại 2 giờ 2 phút (hoặc nút debug test notification) → thông báo hiển thị đúng tiếng Việt; xóa hoặc tick hoàn thành sự kiện sẽ hủy pending notification tương ứng (`pendingNotificationRequests()`).

### `[x]` T06.4 — Giao Diện Chọn 5 Preset Thang Điểm & Ma Trận Quy Đổi 3×3
- Xây dựng `GradingScaleSection` khớp [screen4_light_exam_scale.html](../ui_preview/screen4_light_exam_scale.html):
  - Header: `🎓 Thang Điểm Quy Đổi Chuẩn Theo Trường` + badge quy chế hiện hành (hoặc badge `Chưa chọn` nếu `activeScaleId == null`).
  - Dãy chip cuộn ngang gồm **6 lựa chọn bình đẳng (không gắn nhãn mặc định cho trường nào)**:
    1. `HUTECH (Điều 15)`
    2. `IUH / HUIT / VLU`
    3. `HCMUTE / VNU (Có A+)`
    4. `UEH (Qua môn ≥ 5.0)`
    5. `ĐHQG-HCM / TDTU`
    6. `⚙️ Tùy chỉnh` (nếu đã có Custom Scale thì kích hoạt ngay + hiện nút `Chỉnh sửa`; nếu chưa có thì mở thẳng `CustomScaleEditorSheet`).
  - **Lưới 3×3 (GridView shrinkWrap):**
    - Khi đã chọn thang điểm (`activeScale != null`): Hiển thị toàn bộ các bậc điểm của thang đang chọn (`A (4.0) / 8.5 – 10.0`, `D+ (1.5) ⚠️ / ...`, `F (0.0) ❌ / ...`) với màu chữ phân biệt rõ Đạt / Đạt có ĐK / Không đạt.
    - Khi chưa chọn thang điểm (`activeScale == null`): Hiển thị trạng thái trống rõ ràng *"Chưa chọn thang điểm trường — Hãy chạm vào 1 Preset phía trên hoặc bấm ⚙️ Tùy chỉnh"*.
  - **Công tắc làm tròn `0.5`:** *"Làm tròn điểm thành phần đến 0.5 (áp dụng cho trường có quy chế làm tròn 0.5)"* đồng bộ ngay vào `gradingSettingsProvider`.
- **Acceptance Criteria:** Khi mới mở app chưa chọn trường thì không có chip nào active sẵn; bấm chọn bất kỳ 1 trong 5 Preset hoặc Custom sẽ cập nhật tức thì ma trận 3×3 và đồng bộ real-time sang Tab 1 (tổ hợp điểm) và Tab 2 (quy đổi điểm môn học).

### `[x]` T06.5 — Trình Chỉnh Sửa Thang Điểm Tùy Chỉnh (Preset 6 – Custom Scale Editor)
- Xây dựng `CustomScaleEditorSheet` (full-screen modal / page) dễ dùng trên điện thoại:
  - **Tên thang điểm** (ví dụ *"Thang điểm trường tôi"*) + **Tỷ lệ QT/CK mặc định** + **Công tắc làm tròn `0.5`**.
  - **Nút "Khởi tạo nhanh từ Preset có sẵn":** Dropdown chọn 1 trong 5 Preset để copy toàn bộ bậc điểm làm mẫu rồi chỉ cần sửa vài mốc khác biệt (giảm 90% công gõ cho sinh viên!).
  - **Danh sách các bậc điểm có thể chỉnh sửa:**
    - Mỗi dòng cho sửa: `Điểm chữ` (vd `A+`, `B+`), `Từ` (`minScore10`), `Đến` (`maxScore10`), `Hệ 4` (`0.0 – 4.0`), `Trạng thái` (`Đạt` / `Đạt có ĐK` / `Không đạt`), và nút xóa bậc (giữ tối thiểu 2 bậc).
    - Nút `+ Thêm bậc điểm` & nút **"Tự nối khoảng điểm liên tục"** (helper tự cập nhật `max` của bậc dưới = `min - 0.1` của bậc trên để tránh lỗi nhập nhầm khe hở!).
  - **Real-time Validation (gọi `GradingScaleEngine.validateCustomScale`):**
    - Nếu có lỗi (hở khoảng giữa `7.7` và `7.9`, chồng khoảng, không phủ đủ `0.0 – 10.0`, điểm hệ 4 không giảm dần, trùng điểm chữ), hiển thị hộp lỗi màu đỏ chỉ rõ dòng bị lỗi và disable nút **`Lưu & Áp dụng`**.
  - Khi hợp lệ và bấm **`Lưu & Áp dụng`**: lưu vào bảng `custom_grade_scales` & `custom_grade_tiers` trong Drift, chuyển `activeScaleId = 'custom'`, đóng editor.
- **Acceptance Criteria:** Tạo thành công Custom Scale (vd đổi mốc `A` từ `8.5` thành `8.8` hoặc thêm `A+ = 4.0, A = 3.8`), lưu vào Drift, khởi động lại app vẫn giữ đúng Custom Scale và tính chính xác ở Tab 1 & Tab 2.

---

## 4. Edge Cases & Validation Cần Xử Lý

- **Lịch thi đặt giờ trong quá khứ:** Chặn hoặc cảnh báo trong `AddEditExamSheet` khi tạo lịch mới ở thời điểm đã qua.
- **Đồng hồ đếm ngược chạm `00:00:00`:** Tự chuyển sang sự kiện sắp tới kế tiếp mà không hiện số âm (`-01 NGÀY`).
- **Tất cả lịch thi đã qua hoặc hoàn thành:** Hero Countdown Card tự chuyển về trạng thái "Bạn đã hoàn thành hết lịch thi sắp tới 🎉" thay vì hiển thị sự kiện quá khứ.
- **Custom Scale có 10 bậc (vd thêm A+, F+):** Lưới 3×3 tự mở rộng thành 4 hàng không bị cắt hay overflow.

---

## 5. Verification Gate (Chạy trước khi sang T07)

```powershell
flutter analyze
flutter test
```

- [x] Test thủ công trên Emulator/Device ở cả **Light Mode** và **Dark Mode**:
  - Đổi 3 chế độ giao diện (`Sáng / Tối / Hệ thống`) → hoạt động chính xác.
  - Thêm 3 lịch thi khác ngày → Hero Countdown luôn hiển thị lịch gần nhất; đánh dấu hoàn thành lịch gần nhất → Hero tự nhảy sang lịch thứ 2.
  - Cấp quyền thông báo → kiểm tra pending notifications khớp số mốc còn lại ở tương lai; xóa lịch thi → pending notifications bị hủy sạch.
  - Chuyển đủ 5 Preset → kiểm tra ma trận điểm khớp [Product Spec §2](../flexgpa_product_spec.md).
  - Mở Custom Scale Editor → nhân bản từ HUTECH, thử cố tình tạo khoảng hở (`7.6` và `7.8`) → báo lỗi chặn lưu; sửa lại hợp lệ và lưu → quay sang Tab 2 xác nhận quy đổi đúng theo thang Custom vừa tạo.
- [x] Commit: `feat(T06): implement exam schedule CRUD, local notifications and 5+1 custom grading scale editor`.
