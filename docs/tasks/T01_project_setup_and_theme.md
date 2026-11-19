# T01 — Khởi Tạo Dự Án Flutter, Hệ Thống Dual Theme & App Shell

> **Epic:** `T01` | **Lịch trình:** Ngày 1 – 2 | **Trạng thái:** `[ ] Chưa bắt đầu`  
> **Prerequisites:** Máy đã cài Flutter `3.50.0` (Dart `3.14.0`) và Android SDK.  
> **Tài liệu tham chiếu:** [Product Spec §5–6](../flexgpa_product_spec.md) • [UI Design Preview](../ui_design_preview.md) • [Design System](../ui_preview/DESIGN_SYSTEM.md)

---

## 1. Mục Tiêu Epic

Thiết lập bộ khung dự án Flutter chuẩn Clean Layered architecture, cài đặt đủ dependencies Phase 1, tích hợp font `Plus Jakarta Sans` offline, xây dựng hoàn chỉnh **Dual Theme** (*Fresh Gen-Z Academic Light* mặc định & *Cyber Neon Academic Dark*) và bộ khung điều hướng 4 tab Bottom Navigation với `go_router`.

---

## 2. Cấu Trúc File Tạo Mới Trong Epic Này

```text
pubspec.yaml
analysis_options.yaml
assets/fonts/PlusJakartaSans-*.ttf
android/app/build.gradle.kts
android/app/src/main/AndroidManifest.xml
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/app_constants.dart
│   ├── router/app_router.dart
│   ├── theme/
│   │   ├── app_colors.dart
│   │   ├── app_typography.dart
│   │   ├── flex_theme_extension.dart
│   │   ├── app_theme.dart
│   │   └── theme_provider.dart
│   └── widgets/
│       ├── flex_card.dart
│       ├── theme_toggle_pill.dart
│       ├── grade_badge.dart
│       └── primary_gradient_button.dart
└── features/
    ├── home_strategy/presentation/home_strategy_screen.dart       # Placeholder shell
    ├── hot_calc_retake/presentation/hot_calc_retake_screen.dart   # Placeholder shell
    ├── flex_studio/presentation/flex_studio_screen.dart           # Placeholder shell
    └── exam_schedule/presentation/exam_schedule_screen.dart       # Placeholder shell
```

---

## 3. Danh Sách Sub-task Chi Tiết

### `[ ]` T01.1 — Khởi tạo dự án Flutter & Cấu hình Android/iOS chuẩn Google Play 2026
- Chạy khởi tạo dự án Flutter ngay trong thư mục repo `e:\MobileApp\FlexGPA` (giữ nguyên thư mục `docs/` và `.git/`):
  - Organization: `com.flexgpa`, Project name: `flexgpa`, `applicationId`: `com.flexgpa.app`.
  - Platforms: `android`, `ios`.
- Cấu hình `android/app/build.gradle.kts`:
  - `minSdk = 24` (Android 7.0+ — tương thích `gal`, `flutter_local_notifications`, `sqlite3`).
  - `targetSdk = 35`, `compileSdk = 35`.
  - Bật `coreLibraryDesugaringEnabled = true` và thêm `desugar_jdk_libs` (bắt buộc cho `flutter_local_notifications` + `timezone`).
- Cập nhật `analysis_options.yaml`: bật `flutter_lints`, kích hoạt thêm các rule an toàn (`prefer_const_constructors`, `prefer_final_locals`, `avoid_print`, `unawaited_futures`).
- **Acceptance Criteria:** `flutter create` không ghi đè mất thư mục `docs/`; `flutter build apk --debug` biên dịch thành công ngay từ khung trắng.

### `[ ]` T01.2 — Cài đặt Dependencies Phase 1 & Bundle Font `Plus Jakarta Sans` Offline
- Khai báo trong `pubspec.yaml`:
  - **Runtime dependencies:** `flutter_riverpod`, `drift`, `drift_flutter`, `sqlite3_flutter_libs`, `shared_preferences`, `go_router`, `flutter_local_notifications`, `timezone`, `share_plus`, `gal`, `path_provider`, `intl`, `uuid`, `barcode_widget`.
  - **Dev dependencies:** `drift_dev`, `build_runner`, `flutter_lints`, `mocktail`.
- Tải 5 file font `Plus Jakarta Sans` (Regular `400`, Medium `500`, SemiBold `600`, Bold `700`, ExtraBold `800` — bản hỗ trợ đầy đủ tiếng Việt) đặt vào `assets/fonts/` và khai báo trong mục `fonts:` của `pubspec.yaml`.
- **Acceptance Criteria:** `flutter pub get` thành công không xung đột version; font `Plus Jakarta Sans` hiển thị sắc nét đầy đủ dấu tiếng Việt (`Ă, Â, Đ, Ê, Ô, Ơ, Ư`) ngay cả khi tắt Wi-Fi / bật Airplane Mode.

### `[ ]` T01.3 — Tạo cấu trúc thư mục phân lớp & Riverpod Bootstrap
- Tạo đầy đủ cây thư mục `lib/core/`, `lib/data/`, `lib/domain/`, `lib/features/`.
- Trong `lib/main.dart`:
  - Gọi `WidgetsFlutterBinding.ensureInitialized()`.
  - Khởi tạo trước `SharedPreferences.getInstance()` và inject qua `ProviderScope(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)])` để mọi provider đọc settings đồng bộ (không bị nháy màn hình sai Theme lúc khởi động!).
- **Acceptance Criteria:** App khởi động không bị flash màn hình trắng/đen lệch theme; `ProviderScope` sẵn sàng cho toàn bộ app.

### `[ ]` T01.4 — Xây dựng Hệ thống Dual Theme & `FlexThemeExtension`
- Bám sát token màu & typography từ [Product Spec §5](../flexgpa_product_spec.md) và [DESIGN_SYSTEM.md](../ui_preview/DESIGN_SYSTEM.md):
  - **Light Mode — `Fresh Gen-Z Academic Light` (Mặc định `ThemeMode.light`):**
    - Background / Surface: `#F8FAFC` (Snow Alabaster), Card: `#FFFFFF` với viền `#E2E8F0` & shadow mềm.
    - Primary: `#6366F1` / `#4F46E5` (Academic Indigo), Secondary: `#10B981` / `#0D9488` (Emerald/Teal), Tertiary: `#F59E0B` (Warm Amber), Error: `#F43F5E`.
    - Text: `#0F172A` (onSurface), `#64748B` (onSurfaceVariant).
  - **Dark Mode — `Cyber Neon Academic` (`ThemeMode.dark`):**
    - Surface: `#0B1326`, Container Low: `#131B2E`, Container: `#171F33`, Container High: `#222A3D`, Outline Variant: `#494454`.
    - Primary: `#8B5CF6` / `#D0BCFF` (Electric Violet), Secondary: `#06B6D4` / `#4CD7F6` (Neon Cyan), Tertiary: `#F59E0B` / `#FFB95F` (Radiant Amber), Accent Magenta: `#EC4899`, Error: `#FFB4AB`.
    - Text: `#DAE2FD` (onSurface), `#CBC3D7` (onSurfaceVariant).
- Tạo `FlexThemeExtension extends ThemeExtension<FlexThemeExtension>` chứa các semantic tokens không có trong Material `ColorScheme`:
  - `cardSurface`, `cardBorder`, `subtleSurface`, `glassBlur`, `neonGlowColor`, `heroGradient`, `ctaGradient`, `gradeSafeColor`, `gradeWarningColor`, `gradeDangerColor`.
- Tạo `themeModeProvider` (`NotifierProvider<ThemeModeNotifier, ThemeMode>`) đọc/ghi `SharedPreferences` với giá trị mặc định **`ThemeMode.light`** và hỗ trợ cả 3 giá trị (`light`, `dark`, `system`).
- **Acceptance Criteria:** Chuyển đổi Light ↔ Dark diễn ra tức thì toàn app; khởi động lại app vẫn giữ nguyên ThemeMode đã chọn; độ tương phản text đạt WCAG AA trên cả 2 theme.

### `[ ]` T01.5 — Thiết lập `go_router` 4-Tab Shell & Shared UI Primitives
- Cấu hình `GoRouter` dùng `StatefulShellRoute.indexedStack` gồm 4 nhánh tương ứng 4 màn hình thiết kế:
  1. `/home` — **Tính GPA** (icon `calculate_outlined` / `calculate`)
  2. `/calc-retake` — **Cải thiện** (icon `trending_up`)
  3. `/studio` — **Flex Studio** (icon `auto_awesome` + badge nhỏ **`HOT`** màu Gradient Amber-Rose)
  4. `/exams` — **Lịch thi** (icon `calendar_month_outlined` / `calendar_month`)
- Xây dựng 4 shared widgets cốt lõi (hỗ trợ chuẩn cả Light & Dark thông qua `FlexThemeExtension`):
  - `FlexCard`: thẻ bo tròn `24px`, tự chuyển giữa nền trắng viền mảnh `#E2E8F0` (Light) và nền `#131B2E` viền mờ translucent (Dark).
  - `ThemeTogglePill`: nút chuyển đổi 1 chạm **`☀️ Sáng | 🌙`** đặt ở Header các màn hình chính.
  - `GradeBadge`: pill hiển thị điểm chữ (`A`, `B+`, `D+ ⚠️`, `F ❌`) tự đổi màu theo phân loại đạt/cảnh báo/rớt.
  - `PrimaryGradientButton`: nút CTA bo tròn `full` có hiệu ứng `scale(0.97)` khi nhấn.
- **Acceptance Criteria:** Chuyển qua lại giữa 4 tab mượt mà, giữ nguyên scroll/state của từng tab; bấm `ThemeTogglePill` trên Header đổi theme toàn bộ 4 tab lập tức.

---

## 4. Edge Cases & Lưu Ý Kỹ Thuật

- **Safe Area & Navigation Bar (Android 15 Edge-to-Edge):** Bọc Bottom Navigation Bar trong `SafeArea(top: false)` để không bị đè lên thanh điều hướng cử chỉ của Android 15 (`targetSdk = 35`).
- **Offline Font Loading:** Tuyệt đối không dùng `google_fonts` tải mạng khi mở app; kiểm tra `pubspec.yaml` map đúng từng `weight` cho `PlusJakartaSans`.
- **Android Manifest sạch ngay từ đầu:** Không thêm quyền thừa (`INTERNET` chỉ cần ở `debug`/`profile` manifest mặc định của Flutter cho hot reload, không khai báo quyền đọc ảnh/vị trí).

---

## 5. Verification Gate (Chạy trước khi sang T02)

```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

- [ ] `flutter analyze` trả về **0 errors, 0 warnings**.
- [ ] Chạy app trên Emulator/Device: 4 tab hoạt động, badge `HOT` hiển thị rõ ở tab Flex Studio, nút `☀️ Sáng | 🌙` đổi giao diện mượt mà và lưu lại sau khi restart app.
- [ ] Commit: `feat(T01): initialize Flutter project, offline fonts, dual theme and 4-tab shell`.
