# T10 — Tinh Gọn Giao Diện, Luồng Mở Đầu & Hướng Dẫn Ngữ Cảnh (`v1.1.1`)

> **Epic:** `T10` (Phase 2 – Chặng 1 • `v1.1.1+4` Closed Testing) | **Trạng thái:** `[x] Hoàn thành (Đã kiểm chứng bản Release v1.1.1+4 trên máy thật; sẵn sàng upload Closed Testing)`  
> **Prerequisites:** Hoàn thành [T08](./T08_exam_course_link_and_calendar_export.md) & [T09](./T09_home_screen_widget_countdown.md).  
> **Tài liệu tham chiếu:** [Product Spec](../flexgpa_product_spec.md) • [Phase 2 Overview](./phase2_overview.md)

---

## 1. Mục Tiêu & Bài Toán Giải Quyết

Giải quyết trực diện góp ý từ nhóm tester bạn học trong đợt **Google Play Closed Testing**: *giao diện hiện tại còn khá rối và nhiều chữ giải thích rải rác gây mất tập trung, khó làm quen ở lần đầu mở app*.

`T10` thực hiện đợt tinh gọn UI/UX toàn diện với 3 trụ cột cốt lõi:
1. **Luồng mở đầu mới (Splash → Welcome → Chọn trường Full-screen):**
   - Mỗi lần mở app: Splash logo thương hiệu ngắn (`~0.8s`), tôn trọng deep-link `flexgpa://exams` từ Home Screen Widget (`T09`).
   - Riêng lần đầu tiên (`!hasCompletedQuickSetup`): màn **Welcome 1 trang** giới thiệu 3 điểm giá trị cốt lõi + nút **`Bắt đầu`** → màn **Chọn trường Full-screen** (6 lựa chọn bình đẳng, **không chọn sẵn trường nào**, nút **`Để sau`** ở góc trên phải).
2. **Tinh gọn chữ & Dọn nhiễu cả 4 Tab (Minimalist & Scannable):**
   - Đổi bộ nhãn Bottom Navigation ngắn gọn: **`Tổng quan`** | **`Học phần`** | **`Studio`** | **`Lịch thi`**.
   - Chuẩn hóa Header 1 dòng thống nhất trên cả 4 tab: Tiêu đề ngắn + Icon đổi Sáng/Tối gọn (`36×36`) + Nút **`(?)`**.
   - **Tab 1 (`Tổng quan`):** Bỏ tagline 2 dòng và dải 3 pill ngang trùng Bottom Nav; giữ số liệu mẫu `3.15` (`85/135 TC`) kèm tag tạm thời **`Số mẫu • Chạm để sửa`** (tự ẩn vĩnh viễn sau khi user sửa chỉ số); tinh gọn Mục tiêu & Banner Studio.
   - **Tab 2 (`Học phần`):** Tách **`Kỳ này`** | **`Cải thiện`** thành 2 sub-tab hiển thị độc lập thực sự; xóa nút thêm môn bị lặp khi danh sách cải thiện trống; gom nhắc chọn thang điểm về 1 banner gọn đầu trang.
   - **Tab 3 (`Studio`):** Gộp Toolbar 2 tầng thành 1 thanh công cụ gọn duy nhất; bố cục responsive giúp vừa mở Studio là thấy đồng thời thẻ điểm và Editor Dock; sửa lỗi lặp emoji trên nút `Tải ảnh HD`.
   - **Tab 4 (`Lịch thi`):** Tách thành 2 sub-tab **`Lịch thi`** | **`Cài đặt`**; đưa Đếm ngược & Danh sách Lịch thi lên ngay đầu trang (sửa lỗi `+ + Thêm lịch` thành `+ Thêm`); gom Thang điểm 5+1, Làm tròn 0.5, Giao diện, Tỷ lệ thành phần và Ghim Widget gọn vào sub-tab `Cài đặt`.
3. **Hệ thống nút `(?)` Giới thiệu & Hướng dẫn theo ngữ cảnh:**
   - Đặt đồng nhất ở góc trên phải của cả 4 tab, tự nhận diện đúng sub-tab đang mở (6 chủ đề: Tổng quan, Tính điểm kỳ này, Học cải thiện, Flex Studio, Lịch thi, Cài đặt).
   - Mở Bottom Sheet hướng dẫn gọn 3 phần: *Mục đích màn hình* → *3 bước nhanh* → *Mẹo hay*.

---

## 2. Quy Tắc Bất Biến & An Toàn Upgrade (`v1.1.0 → v1.1.1`)

- **KHÔNG chọn sẵn / fallback ngầm HUTECH** trên màn Chọn trường hay bất kỳ tab nào khi `activeScale == null`.
- **100% Offline-first, không đăng nhập, không thêm quyền nhạy cảm Google Play.**
- **An toàn upgrade dữ liệu tester:** Không đổi Drift schema (giữ `schemaVersion = 2`); nếu tester bản cũ đã sửa `QuickProfile` khác giá trị mẫu mặc định, tự coi `hasCustomizedProfile = true` để không hiện nhầm tag *"Số mẫu"* lên điểm thật của họ.
- **Tôn trọng Deep-link Widget (`T09`):** Khi bấm Widget ngoài màn hình chính (`flexgpa://exams`), Splash không được ghi đè điều hướng sang `/home`.

---

## 3. Danh Sách Sub-task Chi Tiết (`T10.1 → T10.7`)

### `[x]` T10.1 — Tài Liệu, Route Constants & Cờ Nhận Diện Số Mẫu
- Tạo `docs/tasks/T10_ui_simplification_onboarding_and_help.md` và cập nhật `docs/tasks/phase2_overview.md`.
- Thêm `routeSplash`, `routeWelcome`, `routeSchoolSetup` và `prefHasCustomizedProfile` trong `AppConstants`.
- Cập nhật `AppSettingsRepository` & `QuickProfileNotifier` tự động đánh dấu `hasCustomizedProfile = true` khi user chỉnh 4 chỉ số / mục tiêu (có logic nhận diện an toàn cho dữ liệu nâng cấp từ `v1.1.0`).

### `[x]` T10.2 — Compact Header, Theme Icon Gọn & Hệ Thống Nút `(?)` Hướng Dẫn
- Mở rộng `ThemeTogglePill` hỗ trợ chế độ `compact = true` dạng nút tròn gọn `36×36`.
- Tạo `lib/core/widgets/screen_help_sheet.dart` gồm `HelpTopic` (6 chủ đề), `ScreenHelpButton` và `showScreenHelpSheet`.
- Tạo `lib/core/widgets/compact_screen_header.dart` dùng thống nhất trên các tab.

### `[x]` T10.3 — Luồng Mở Đầu: Splash → Welcome → Chọn Trường Full-Screen & Bottom Nav Mới
- Tạo `SplashScreen` (timer ~`0.8s`, hỗ trợ `splashDurationProvider` để test sạch, guard deep-link).
- Tạo `WelcomeScreen` (1 trang ngắn gọn 3 lợi ích + nút `Bắt đầu`).
- Tạo `SchoolSetupScreen` Full-screen (6 lựa chọn bình đẳng, 2 dòng/thẻ, không chọn sẵn, nút `Để sau` góc trên phải).
- Tinh gọn thẻ trường trong `QuickUniversitySetupSheet` cho đồng bộ khi đổi trường trong app.
- Cập nhật `AppRouter`: thêm 3 top-level route ngoài shell và cập nhật 4 nhãn Bottom Nav (`Tổng quan`, `Học phần`, `Studio`, `Lịch thi`).

### `[x]` T10.4 — Tinh Gọn Tab 1 (`Tổng quan`)
- Header 1 dòng + nút `(?)` + pill chọn trường ngắn không cắt chữ; gỡ `ModeSwitcherPills` khỏi Tab 1.
- Thêm tag tạm thời **`Số mẫu • Chạm để sửa`** trên `GpaGaugeHeroCard` khi `!hasCustomizedProfile`.
- Rút gọn `TargetSimulatorCard` (bỏ hàng tick lặp, bỏ đoạn tư vấn dài 3 dòng) và `StudioCtaBanner` (1–2 dòng gọn).

### `[x]` T10.5 — Tinh Gọn Tab 2 (`Học phần` — Sub-tab `Kỳ này | Cải thiện`)
- Tách `Kỳ này` và `Cải thiện (D/D+)` thành 2 sub-tab hiển thị độc lập thực sự; nút `(?)` tự khớp theo sub-tab.
- Rút gọn `LiveSemesterSummaryCard`, `InputModeAndRatioBar` (1 hàng chip tỷ lệ, bỏ đoạn giải thích 2 dòng), `TermCourseCard`, `RetakeSectionHeader` (sửa lỗi lặp 2 nút thêm môn khi trống).

### `[x]` T10.6 — Tinh Gọn Tab 3 (`Studio` Fit Màn Hình)
- Header 1 dòng + nút `(?)`; gộp `StudioTopToolbar` 2 tầng xuống còn 1 thanh công cụ gọn duy nhất (bỏ badge `STUDIO 4K`).
- Bố cục responsive fit màn hình trên `FlexStudioScreen` & `StudioCanvasStage` để vừa mở Tab 3 là thấy cả thẻ lẫn Dock chọn Mẫu/Màu/Meme + nút Chia sẻ / Tải ảnh HD (bỏ emoji `⬇️` thừa), có fallback cuộn an toàn ở màn hình thấp.

### `[x]` T10.7 — Tinh Gọn Tab 4 (`Lịch thi | Cài đặt`), Tests, Release `v1.1.1+4` & Kiểm Chứng Máy Thật
- Tách Tab 4 thành 2 sub-tab `Lịch thi` | `Cài đặt`; sửa `+ + Thêm lịch` thành `+ Thêm`; đưa Đếm ngược & Danh sách Lịch thi lên đầu; gom Thang điểm 5+1, Giao diện, Tỷ lệ và Ghim Widget vào `Cài đặt`; hỗ trợ deep-link `?section=scale`.
- Cập nhật `pubspec.yaml` lên `1.1.1+4`.
- Cập nhật & bổ sung widget tests hồi quy (Splash/Welcome/SchoolSetup, tag số mẫu, nút `(?)`, sub-tab Tab 2 & Tab 4, responsive `360dp` + `1.3x` Light/Dark).
- Chạy Verification Gate (`flutter analyze`, `flutter test`, build debug & release `.aab`/`.apk`) và cài kiểm chứng trực tiếp + chụp ảnh đối chiếu trên Samsung `SM A566B` (`R5GYB384RRM`).

---

## 4. Verification Gate (`T10`)

```powershell
flutter analyze
flutter test
flutter build apk --release
flutter build appbundle --release
```

- [x] `flutter analyze`: 0 errors, 0 warnings.
- [x] `flutter test`: 100% pass (98/98 unit tests + widget tests).
- [x] Build `v1.1.1+4` release (`app-release.apk` 63.7MB & `app-release.aab` 63.0MB) thành công; merged release `AndroidManifest.xml` sạch quyền nhạy cảm.
- [x] Smoke test nâng cấp tại chỗ trên Samsung `SM A566B` (`R5GYB384RRM`) ở cả Light & Dark Mode: xác minh Splash → Welcome → SchoolSetup, giữ nguyên dữ liệu cũ, kiểm chứng 4 tab mới, nút `(?)` trên toàn bộ 4 tab + 6 popup/màn phụ (`useRootNavigator: true`, không cắt label).
- [x] Commit & Tag: `feat(T10): simplify 4-tab UI, add Splash/Welcome onboarding, contextual (?) help sheets and v1.1.1 release` + `git tag v1.1.1-closed-testing`.
