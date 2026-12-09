# AGENTS.md — Hướng Dẫn Quy Trình & Công Cụ Cho AI Agent (FlexGPA)

Tài liệu này định nghĩa các quy tắc bất biến, kiến trúc, công cụ môi trường và quy trình thực thi cho mọi phiên AI Agent làm việc trên dự án **FlexGPA**.

---

## 1. Tổng Quan Dự Án & Tài Liệu Nguồn (Source of Truth)

**FlexGPA** là ứng dụng Flutter (**Offline-first**, hỗ trợ Android & iOS) giúp sinh viên đại học tại Việt Nam tính GPA nhanh trong 10 giây, lập chiến lược điểm kỳ tới, tối ưu học cải thiện (`D / D+`), quản lý lịch thi và tạo thẻ điểm viral qua **FlexGPA Studio**.

Luôn đọc tài liệu liên quan trước khi code:
- **Đặc tả sản phẩm:** `docs/flexgpa_product_spec.md`
- **Thiết kế giao diện & Design System:** `docs/ui_design_preview.md`, `docs/ui_preview/DESIGN_SYSTEM.md` và các bản HTML/PNG trong `docs/ui_preview/`
- **Tổng quan kế hoạch Phase 1:** `docs/tasks/phase1_overview.md`
- **Chi tiết 7 Epic Phase 1:** `docs/tasks/T01_*.md` → `docs/tasks/T07_*.md`

---

## 2. Quy Tắc Bất Biến (Product & Google Play Compliance Invariants)

1. **KHÔNG gắn mặc định trường học / HUTECH:**
   - Lần đầu mở app, `active_scale_id = null`, `default_process_weight = null`, `round_component_to_half = false`, `universityDisplayName = ''`.
   - Onboarding hiển thị **5 Preset đại học + Preset 6 Custom Scale** bình đẳng, **không chọn sẵn / không highlight sẵn trường nào**; có nút phụ *"Để sau"*.
   - Khi `activeScale == null`, mọi màn hình (Tab 1, 2, 3, 4) phải guard an toàn và hiển thị trạng thái trống mời người dùng chọn trường/thang điểm — **tuyệt đối không fallback ngầm sang HUTECH** và **không hardcode tên HUTECH** lên thẻ Studio.
2. **100% Offline-first & Không Đăng Nhập:**
   - Không có màn hình đăng nhập/đăng ký tài khoản.
   - Font `Plus Jakarta Sans` phải được **bundle `.ttf` cục bộ** trong `assets/fonts/` (không tải runtime qua mạng) để chạy tốt khi tắt Wi-Fi và xuất ảnh `RepaintBoundary` không lỗi font.
3. **Hệ Thống Giao Diện Kép (Dual Theme):**
   - Mặc định là **Light Mode (`ThemeMode.light` — Fresh Gen-Z Academic Light)**; hỗ trợ chuyển tức thì sang **Dark Mode (`ThemeMode.dark` — Cyber Neon Academic)** và `ThemeMode.system`.
   - Mọi màn hình mới tạo phải kiểm tra hiển thị tốt trên cả Light Mode và Dark Mode (đạt tương phản WCAG AA, không overflow ở `360dp` và font scale `1.3x`).
4. **Tuân Thủ Nghiêm Ngặt Chính Sách Google Play:**
   - **KHÔNG** khai báo các quyền nhạy cảm không cần thiết: `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO`, `READ_EXTERNAL_STORAGE`, `SCHEDULE_EXACT_ALARM`, `USE_EXACT_ALARM`, `CAMERA`, Location.
   - Lưu ảnh Studio qua `gal` (MediaStore API), chia sẻ qua `share_plus`.
   - Đặt nhắc lịch cục bộ bằng `flutter_local_notifications` với `AndroidScheduleMode.inexactAllowWhileIdle`; chỉ xin `POST_NOTIFICATIONS` đúng ngữ cảnh khi người dùng bật nhắc lịch thi.
5. **Chống Scope Creep trong Phase 1 (`T01 → T07`):**
   - **KHÔNG** triển khai và **KHÔNG** hiển thị nút chết cho các tính năng thuộc Phase 2: tab `🖼️ Ảnh` (*Android Photo Picker*) trong Studio, Mẫu thẻ thứ 4 (*Sớ / Bùa Hộ Mệnh*), *Home Screen Widget* (`home_widget`), và *Đồng bộ Apple / Google Calendar*.

---

## 3. Kiến Trúc & Tech Stack Đã Chốt

- **SDK:** Flutter `3.50.0` (stable) / Dart `3.14.0` • Android `minSdk = 24`, `targetSdk = 36`, `compileSdk = 37`.
- **State Management:** `flutter_riverpod`
- **Local Storage:** `drift` + `drift_flutter` + `sqlite3_flutter_libs` (SQLite) và `shared_preferences`
- **Routing:** `go_router` (`StatefulShellRoute.indexedStack` cho 4 tab Bottom Navigation)
- **Studio & Export:** `RepaintBoundary` + `gal` + `share_plus` + `path_provider` + `barcode_widget`
- **Notifications:** `flutter_local_notifications` + `timezone`
- **Testing:** `flutter_test`, `mocktail`, Drift in-memory (`NativeDatabase.memory()`)

Cấu trúc phân lớp bắt buộc trong `lib/`:
- `lib/core/` — `constants/`, `router/`, `theme/` (`AppTheme` + `FlexThemeExtension`), `utils/`, `widgets/`
- `lib/data/` — `database/` (Drift tables & DAOs), `preferences/` (`AppSettingsRepository`), `repositories/`
- `lib/domain/` — `models/` (immutable), `engines/` (**100% Pure Dart**, không import `package:flutter/...`, bắt buộc phủ unit test)
- `lib/features/` — `onboarding/`, `home_strategy/`, `hot_calc_retake/`, `flex_studio/`, `exam_schedule/`, `grading_scale/`

---

## 4. Công Cụ & Môi Trường Phát Triển (Windows)

| Công cụ | Đường dẫn / Cấu hình trên máy | Mục đích sử dụng |
| :--- | :--- | :--- |
| **Shell** | PowerShell (Working dir: `e:\MobileApp\FlexGPA`) | Thực thi toàn bộ lệnh CLI |
| **Flutter & Dart** | `flutter` / `dart` (SDK tại `E:\dev\flutter`) | Khởi tạo, build, analyze, test, run |
| **Android SDK & ADB** | `ANDROID_HOME=E:\dev\android-sdk` (`adb`, `android`) | Kiểm tra thiết bị, quản lý AVD/SDK, cài đặt APK |
| **Java JDK 21** | `JAVA_HOME=C:\Program Files\Eclipse Adoptium\jdk-21.0.11.10-hotspot\` | Gradle build & ký số keystore (`"$env:JAVA_HOME\bin\keytool.exe"`) |
| **Thiết bị test thật** | Samsung `SM A566B` • ID: `R5GYB384RRM` • Android 17 (API 37, `android-arm64`) | Chạy thử UI, Gallery export (`gal`), Share Sheet & Notifications |
| **Codegen** | `dart run build_runner build --delete-conflicting-outputs` | Sinh mã Drift database (`*.g.dart`) |

### Kỹ Năng & Agent Hỗ Trợ (Ưu Tiên Sử Dụng Khi Phù Hợp)
- Kiến trúc & định tuyến: `flutter-apply-architecture-best-practices`, `flutter-setup-declarative-routing`
- Sửa lỗi layout / runtime: `flutter-fix-layout-issues`, `dart-run-static-analysis`
- Viết test & kiểm định UI: `dart-add-unit-test`, `flutter-add-widget-test`, `flutter_a11y_agent`
- Thao tác thiết bị Android: `android-cli`, `android-device-hub`

---

## 5. Quy Trình Thực Thi Tuyến Tính Cho Agent (`T01 → T07`)

Mỗi phiên làm việc chỉ tập trung vào **1 Epic duy nhất** theo thứ tự `T01 → T02 → T03 → T04 → T05 → T06 → T07`:

### Bước 1: Nạp Ngữ Cảnh
- Đọc `docs/tasks/phase1_overview.md` và file Epic được giao (`docs/tasks/T0x_*.md`).
- Nếu Epic có giao diện UI (`T03`–`T06`), đọc thêm file HTML preview tương ứng trong `docs/ui_preview/` và `docs/ui_preview/DESIGN_SYSTEM.md`.

### Bước 2: Triển Khai Lần Lượt Từng Sub-task (`T0x.1 → T0x.N`)
- Hoàn thành dứt điểm từng sub-task theo đúng Acceptance Criteria và Edge Cases đã ghi.
- Giữ code sạch theo `analysis_options.yaml` (`prefer_const_constructors`, `prefer_final_locals`, `avoid_print`, `unawaited_futures`).
- Không hardcode dữ liệu mẫu đè lên dữ liệu thật của người dùng; không để `print()` debug trong mã nguồn.

### Bước 3: Chạy Verification Gate Bắt Buộc
Trước khi báo hoàn thành Epic, agent **bắt buộc** chạy và đảm bảo pass 100%:

```powershell
# 1. Sinh code nếu có thay đổi Drift/codegen
dart run build_runner build --delete-conflicting-outputs

# 2. Phân tích tĩnh (bắt buộc 0 errors, 0 warnings)
flutter analyze

# 3. Chạy toàn bộ Unit Tests & Widget Tests (bắt buộc 100% pass)
flutter test
```

Lệnh build & chạy thực tế theo giai đoạn:
- **Từ `T01` trở đi (kiểm tra build):** `flutter build apk --debug`
- **Chạy trên điện thoại thật (`T01`, `T03`–`T07`):**
  ```powershell
  flutter devices
  flutter run -d R5GYB384RRM
  ```
- **Giai đoạn Release (`T07`):**
  ```powershell
  flutter build appbundle --release
  flutter build apk --release
  ```

### Bước 4: Cập Nhật Tiến Độ & An Toàn Git
- Đánh dấu `[x]` cho các sub-task đã hoàn thành trong `docs/tasks/T0x_*.md` và cập nhật trạng thái Epic trong `docs/tasks/phase1_overview.md`.
- Kiểm tra `git status` để chắc chắn **không lộ file nhạy cảm** (`android/key.properties`, `*.jks`, `*.keystore`, `.env`).
- Chỉ commit khi người dùng yêu cầu hoặc chốt mốc cuối Epic theo định dạng:
  - `feat(T0x): <mô tả ngắn gọn bằng tiếng Anh>` (hoặc `chore(T07): ...`).
