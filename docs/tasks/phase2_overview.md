# FlexGPA — Kế Hoạch Triển Khai Phase 2: Giữ Chân Người Dùng & Studio v2

> **Bối cảnh:** Bản `v1.0.0` (Phase 1 `T01 → T07`) đã lên kênh **Google Play Closed Testing (14 ngày)**. Dựa trên phản hồi thực tế từ nhóm tester (bạn học) — *(1) phần Lịch thi khó thay thế lịch mặc định của điện thoại, (2) tính GPA và chia sẻ xong thì thiếu lý do giữ app lâu dài* — Phase 2 được chia thành **2 Chặng** có kiểm soát rủi ro chặt chẽ.  
> **Tài liệu gốc:** [Product Spec](../flexgpa_product_spec.md) • [Phase 1 Overview](./phase1_overview.md)

---

## 1. Chiến Lược 2 Chặng (Chống Quá Tải & An Toàn Google Play)

```mermaid
flowchart TD
    P1["Phase 1: v1.0.0 (Closed Testing 14 ngày)"] --> T08["Chặng 1 • T08: Liên kết Lịch thi ↔ Tab 2,\nĐiểm CK mục tiêu & Xuất Lịch điện thoại"]
    T08 --> T09["Chặng 1 • T09: Home Screen Widget\nĐếm ngược kèm Điểm mục tiêu (home_widget)"]
    T09 --> T10["Chặng 1 • T10: Tinh gọn UI 4 Tab,\nSplash/Welcome/Chọn trường & Nút (?) (v1.1.1)"]
    T10 --> UIV2["Chặng 1 • v1.1.2+5: Nâng cấp UI/UX\nEditorial Paper & Campus Notebook"]
    UIV2 --> REL1["Phát hành v1.1.2+5 lên Closed Testing\n(Trả lời đầy đủ feedback tester → Apply Production)"]
    REL1 --> T11["Chặng 2 • T11: Chốt sổ Học kỳ,\nBiểu đồ Hành trình GPA & Trần/Sàn Loại Bằng"]
    T11 --> T12["Chặng 2 • T12: FlexGPA Studio v2\n(Bùa hộ mệnh, Thẻ Lịch Thi, Glow-up, Photo Picker)"]
    T12 --> T13["Chặng 2 • T13: Học phí Học cải thiện (VNĐ)\n& Kiểm tra Điều kiện Học bổng"]
    T13 --> REL2["Phát hành v1.2.0+6 lên Production"]
```

### Quy tắc bất biến trong toàn bộ Phase 2
1. **100% Offline-first, không đăng nhập**, không hardcode/fallback ngầm sang bất kỳ trường đại học nào khi `activeScale == null`.
2. **An toàn tuyệt đối với Google Play Policy:**
   - Xuất sang lịch điện thoại dùng **Calendar Intent / file `.ics`** — **KHÔNG** khai báo `READ_CALENDAR` hay `WRITE_CALENDAR`.
   - Home Screen Widget dùng `home_widget` + Android `AppWidgetProvider` (`updatePeriodMillis` + broadcast hệ thống) — **KHÔNG** khai báo `SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM` hay foreground service.
   - Chèn ảnh cá nhân ở Chặng 2 dùng **Android Photo Picker** (`image_picker`) — **KHÔNG** khai báo `READ_MEDIA_IMAGES` / `READ_EXTERNAL_STORAGE`.
3. **Migration dữ liệu an toàn (`AppDatabase`):** Mọi thay đổi bảng Drift phải có `MigrationStrategy.onUpgrade` và unit test migration từ schema cũ sang schema mới để **không làm mất dữ liệu** của tester khi cập nhật `v1.0.0 → v1.1.0 → v1.2.0`.

---

## 2. Chi Tiết 2 Chặng & Bảng Theo Dõi Tiến Độ

### Chặng 1 (`v1.1.0+3` → `v1.1.2+5`) — Thực hiện ngay trong 14 ngày Closed Testing
> **Mục tiêu:** Giải quyết trực diện 100% feedback về Lịch thi và độ gọn dễ làm quen của giao diện, tăng độ hiện diện của FlexGPA ngoài màn hình chính, tạo các bản cập nhật thực chất trên Closed Testing để ghi điểm mạnh khi nộp đơn **Apply for Production**.  
> *(Ghi chú phạm vi: Bỏ tính năng Bộ đếm buổi vắng / cấm thi khỏi Chặng 1 để giữ app gọn, nhẹ và ra mắt đúng nhịp 14 ngày).*

| Trạng thái | Mã Epic | Tài liệu chi tiết | Phạm vi chính | Sub-tasks |
| :---: | :---: | :--- | :--- | :---: |
| `[x]` | **T08** | [T08_exam_course_link_and_calendar_export.md](./T08_exam_course_link_and_calendar_export.md) | Drift schema v2 (`linkedCourseId`, `targetTierLetter`, `studyChecklistJson`), `ExamTargetResolver`, liên kết 2 chiều Tab 2 ↔ Tab 4, hiển thị điểm CK cần đạt & checklist ôn thi, xuất 1 chạm sang Lịch điện thoại (Calendar Intent + fallback `.ics`) | 6 |
| `[x]` | **T09** | [T09_home_screen_widget_countdown.md](./T09_home_screen_widget_countdown.md) | Tích hợp `home_widget`, `HomeWidgetSnapshotBuilder` + `HomeWidgetSyncService`, Android AppWidget Kotlin + XML (Light/Dark, hỗ trợ cỡ `4×2` & `2×2`), chạm mở thẳng Tab 4, nút ghim Widget trong app, ProGuard/R8 release test & build `v1.1.0+3` | 6 |
| `[x]` | **T10** | [T10_ui_simplification_onboarding_and_help.md](./T10_ui_simplification_onboarding_and_help.md) | Luồng mở đầu mới (Splash → Welcome → Chọn trường Full-screen), nhãn Bottom Nav gọn (`Tổng quan / Học phần / Studio / Lịch thi`), tinh gọn chữ trên cả 4 tab, tách sub-tab thực sự Tab 2 & Tab 4, Studio fit viewport, tag Số mẫu, nút `(?)` hướng dẫn theo ngữ cảnh & build `v1.1.1+4` | 7 |
| `[x]` | **v1.1.2** | [v1.1.2_editorial_paper_ui_redesign.md](../releases/v1.1.2_editorial_paper_ui_redesign.md) | Nâng cấp giao diện **Editorial Paper & Campus Notebook** (Light `#F6F3EC` / Dark `#141311`, Ink Navy, Sage, Terracotta), bundle font `Newsreader` + `JetBrains Mono` offline, Hero GPA kèm thước đo tuyến tính & lưới sổ cái `2×2`, dải sub-tab kẻ chỉ & build `.aab` `v1.1.2+5` | — |

---

### Chặng 2 (`v1.2.0+6`) — Thực hiện ngay sau khi duyệt Production
> **Mục tiêu:** Giữ chân người dùng xuyên suốt 4 năm đại học (tạo gắn bó dữ liệu qua nhiều kỳ) và mở rộng vũ khí viral của FlexGPA Studio cho chiến dịch seeding đạt >1.000 lượt tải.

| Trạng thái | Mã Epic | Phạm vi dự kiến (sẽ phân rã thành file `T11`–`T13` sau khi xong Chặng 1) |
| :---: | :---: | :--- |
| `[ ]` | **T11** | **Chốt sổ học kỳ & Biểu đồ Hành trình GPA:** Lưu snapshot từng học kỳ vào bảng `archived_semesters`, tự cộng dồn `accumulatedCredits` & `currentGpa`, vẽ biểu đồ đường GPA qua các kỳ và tính **Trần/Sàn loại bằng tốt nghiệp** dựa trên số tín chỉ còn lại. |
| `[ ]` | **T12** | **FlexGPA Studio v2:** Bổ sung Mẫu thẻ 4 (*Sớ / Bùa Hộ Mệnh*), *Thẻ Khoe Lịch Thi Dày Đặc* (lấy dữ liệu trực tiếp từ Tab 4), *Thẻ Glow-up So sánh 2 kỳ (`Before → After`)*, và tab `🖼️ Ảnh` dùng **Android Photo Picker** chèn ảnh cá nhân. |
| `[ ]` | **T13** | **Học phí Học cải thiện & Điều kiện Học bổng:** Cho tùy chọn nhập đơn giá/tín chỉ ở Tab 2 để tính chi phí học lại (`VNĐ`) và xếp hạng chỉ số `+ΔGPA / triệu đồng`; thêm thẻ kiểm tra nhanh điều kiện xét học bổng khuyến khích học tập (GPA kỳ, không môn dưới chuẩn, tín chỉ tối thiểu, điểm rèn luyện). |

---

## 3. Verification Gate Chung Cho Mỗi Bản Cập Nhật Phase 2

```powershell
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter build appbundle --release
flutter build apk --release
```

- Kiểm tra **upgrade tại chỗ (in-place upgrade)** trên thiết bị thật Samsung `SM A566B` (`R5GYB384RRM`): cài bản `v1.0.0`, nhập dữ liệu mẫu ở cả 4 tab, sau đó cài đè bản `v1.1.0` để xác nhận **Drift migration v1 → v2 giữ nguyên 100% dữ liệu cũ** và **R8 minify không làm lỗi AppWidget hoặc Calendar Intent**.
