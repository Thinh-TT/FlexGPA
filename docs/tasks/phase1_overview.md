# FlexGPA — Kế Hoạch Triển Khai Phase 1: Core MVP (Tuần 1 – Tuần 2.5)

> **Mục tiêu cốt lõi:** Hoàn thiện bản build `.aab` ổn định, không lỗi, tuân thủ chặt chính sách Google Play để **upload lên kênh Closed Testing và mời 20–25 testers** kích hoạt mốc **14 ngày Closed Testing** sớm nhất có thể.  
> **Mô hình thực thi:** Tuyến tính cho **1 người + AI coding agent** (hoàn thành, chạy test gate và commit từng Epic theo đúng thứ tự `T01 → T07`).  
> **Thời lượng dự kiến:** **17 ngày** (2.5 tuần).  
> **Tài liệu gốc:** [Product Spec](../flexgpa_product_spec.md) • [UI Design Preview](../ui_design_preview.md) • [Design System](../ui_preview/DESIGN_SYSTEM.md)

---

## 1. Kiến Trúc & Tech Stack Đã Chốt

| Hạng mục | Lựa chọn đã chốt | Ghi chú kỹ thuật & Google Play Compliance |
| :--- | :--- | :--- |
| **SDK** | Flutter `3.50.0` (stable) / Dart `3.14.0` | Android `minSdk = 24`, `targetSdk = 36`, `compileSdk = 37`, hỗ trợ cả iOS. |
| **State Management** | `flutter_riverpod` (`^2.6.x`) | Quản lý reactive state cho Theme, Grading Scale, Profile, Courses, Studio, Exams. |
| **Local Database** | `drift` + `drift_flutter` + `sqlite3_flutter_libs` | Offline-first SQLite có type-safety, dễ viết unit test in-memory (`NativeDatabase.memory()`). |
| **Key-Value Storage** | `shared_preferences` | Lưu ThemeMode, Active Scale ID (**để trống `null` lúc mới mở để user tự chọn**), 4 chỉ số nền tảng, cờ Onboarding, cấu hình làm tròn `0.5`. |
| **Navigation** | `go_router` | `StatefulShellRoute.indexedStack` cho 4 tab Bottom Nav giữ state mượt. |
| **Typography** | `Plus Jakarta Sans` (Bundle `.ttf` local) | **Không** tải font runtime qua mạng → đảm bảo 100% offline & export `RepaintBoundary` không vỡ chữ. |
| **Studio & Export** | `RepaintBoundary` + `gal` + `share_plus` + `path_provider` + `barcode_widget` | Lưu ảnh qua MediaStore (`gal`), **không xin** `READ_MEDIA_IMAGES` / `READ_EXTERNAL_STORAGE`. |
| **Local Notification** | `flutter_local_notifications` + `timezone` | Dùng `AndroidScheduleMode.inexactAllowWhileIdle`, **không xin** `SCHEDULE_EXACT_ALARM`. |
| **Testing & Tooling** | `flutter_test`, `mocktail`, `drift_dev`, `build_runner`, `flutter_lints` | Bắt buộc pass `flutter analyze` + `flutter test` cuối mỗi Epic. |
| **Application ID** | `com.flexgpa.app` *(placeholder — cập nhật trước khi tạo App trên Play Console nếu dùng domain riêng)* | `versionName: 1.0.0`, `versionCode: 2`. |

---

## 2. Cấu Trúc Thư Mục Mã Nguồn Dự Kiến (`lib/`)

```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/        # App constants, default values, GPA classification cutoffs
│   ├── router/           # GoRouter config & route paths
│   ├── theme/            # Light/Dark ThemeData, FlexThemeExtension, Typography
│   ├── utils/            # Formatters, validators, haptic helpers
│   └── widgets/          # FlexCard, ThemeTogglePill, GradeBadge, PrimaryGradientButton
├── data/
│   ├── database/         # Drift AppDatabase, tables/, daos/
│   ├── preferences/      # AppSettingsRepository (SharedPreferences wrapper)
│   └── repositories/     # CourseRepository, RetakeRepository, ExamRepository, ScaleRepository
├── domain/
│   ├── models/           # Immutable models: GradingScale, GradeTier, QuickProfile, StudioPayload...
│   └── engines/          # Pure Dart engines: GradingScaleEngine, GpaStrategyEngine, HotCalcEngine, RetakeRoiEngine
└── features/
    ├── onboarding/       # First-launch 1-tap University Picker (không đăng nhập)
    ├── home_strategy/    # Tab 1: Nhập nhanh 4 chỉ số & Chiến lược điểm kỳ tới
    ├── hot_calc_retake/  # Tab 2: Tính nóng GPA kỳ này (Thành phần & Nhập thẳng) + Học cải thiện (D/D+)
    ├── flex_studio/      # Tab 3: FlexGPA Studio v1 (3 templates, 15 stickers, Canvas, Export)
    ├── exam_schedule/    # Tab 4 (phần trên): In-app Countdown, CRUD Lịch thi & NotificationService
    └── grading_scale/    # Tab 4 (phần dưới): 5 Presets + Preset 6 Custom Scale Editor
```

---

## 3. Lộ Trình Thực Thi Tuyến Tính (T01 → T07)

```mermaid
flowchart TD
    T01["T01: Setup, Dual Theme & Shell (Ngày 1-2 • 5 sub-tasks)"] --> T02["T02: Drift DB, Prefs & Core Engines (Ngày 3-4 • 6 sub-tasks)"]
    T02 --> T03["T03: Onboarding & Màn 1 Chiến lược (Ngày 5-6 • 5 sub-tasks)"]
    T03 --> T04["T04: Màn 2 Tính nóng & Học cải thiện (Ngày 7-9 • 5 sub-tasks)"]
    T04 --> T05["T05: Màn 3 FlexGPA Studio v1 (Ngày 10-12 • 5 sub-tasks)"]
    T05 --> T06["T06: Màn 4 Lịch thi, Notif & Thang điểm (Ngày 13-14 • 5 sub-tasks)"]
    T06 --> T07["T07: QA, Polish, Build AAB & Closed Testing (Ngày 15-17 • 5 sub-tasks)"]
```

### Bảng Theo Dõi Tiến Độ Phase 1 (Tổng: 7 Epics / 36 Sub-tasks)

| Trạng thái | Mã Epic | Tài liệu chi tiết | Phạm vi chính | Sub-tasks |
| :---: | :---: | :--- | :--- | :---: |
| `[x]` | **T01** | [T01_project_setup_and_theme.md](./T01_project_setup_and_theme.md) | Flutter setup, bundle font offline, Dual Theme (Light mặc định / Dark Cyber), GoRouter 4-tab Shell | 5 |
| `[x]` | **T02** | [T02_data_layer_and_grading_engine.md](./T02_data_layer_and_grading_engine.md) | SharedPreferences, Drift 5 bảng, 5 Preset + Custom Scale Engine, GPA Strategy & Retake ROI Engines + Unit Tests | 6 |
| `[x]` | **T03** | [T03_home_quick_strategy.md](./T03_home_quick_strategy.md) | Chọn trường 1 chạm, Hero GPA Gauge, Nhập nhanh 4 chỉ số, Slider mục tiêu + 2 phương án tổ hợp điểm, Handoff Studio | 5 |
| `[x]` | **T04** | [T04_hot_calc_retake.md](./T04_hot_calc_retake.md) | Tính nóng GPA kỳ này (Thành phần & Nhập thẳng), tính ngược điểm thi CK tối thiểu, ROI học cải thiện D/D+, Handoff Studio | 5 |
| `[x]` | **T05** | [T05_flex_studio_v1.md](./T05_flex_studio_v1.md) | Context-aware Auto-fill, 3 mẫu thẻ cốt lõi + Footer thương hiệu, 15 sticker kéo-thả-xoay-zoom, Export 9:16 & 1:1 + Share | 5 |
| `[x]` | **T06** | [T06_exam_schedule_and_settings.md](./T06_exam_schedule_and_settings.md) | Chuyển Theme 3 chế độ, In-app Countdown, CRUD Lịch thi, Local Notification (3 ngày / 1 ngày / 2 giờ), 5 Presets + Custom Scale Editor | 5 |
| `[x]` | **T07** | [T07_qa_polish_and_closed_testing.md](./T07_qa_polish_and_closed_testing.md) | Widget tests hồi quy, kiểm thử Responsive & Dual Theme, App Icon/Splash, Keystore, Build `.aab`, Play Console 20–25 testers | 5 |

---

## 4. Ranh Giới Phạm Vi: Phase 1 vs. Phase 2 (Chống Scope Creep)

> Chi tiết kế hoạch triển khai Phase 2 (chia làm **Chặng 1 `v1.1.0`** và **Chặng 2 `v1.2.0`**) xem tại [phase2_overview.md](./phase2_overview.md).

| Tính năng | Phase 1 (Core MVP `v1.0.0`) | Phase 2 – Chặng 1 (`v1.1.0` • Closed Testing) | Phase 2 – Chặng 2 (`v1.2.0` • Post-Production) |
| :--- | :---: | :---: | :---: |
| Giao diện kép Light Mode (mặc định) & Dark Mode (Cyber Neon) | **Có** | Đồng bộ cho Widget & UI mới | Polish theo feedback thực tế |
| 5 Preset thang điểm đại học + Preset 6 Custom Scale (**để trống lúc mới mở**) | **Có** | — | Mở rộng preset theo góp ý |
| Nhập nhanh 4 chỉ số + Chiến lược tổ hợp điểm kỳ tới | **Có** | — | Dự báo Trần/Sàn loại bằng tốt nghiệp |
| Tính nóng GPA kỳ này (Thành phần & Nhập thẳng + gợi ý điểm CK tối thiểu) | **Có** | Lối tắt liên kết Lịch thi trên thẻ môn (`T08`) | Chốt sổ học kỳ & Biểu đồ hành trình GPA |
| Đề xuất học cải thiện (đặc trị `D`, `D+`, ROI `ΔGPA`) | **Có** | — | Ước tính học phí học lại (`VNĐ / +ΔGPA`) & kiểm tra học bổng |
| FlexGPA Studio v1: 3 mẫu thẻ + 15 sticker + Export 9:16 & 1:1 | **Có** | — | Studio v2: Mẫu 4 (*Sớ / Bùa Hộ Mệnh*), *Thẻ Khoe Lịch Thi*, *Glow-up*, **Android Photo Picker** |
| Lịch thi CRUD + In-app Countdown + Local Notification (`3d / 1d / 2h`) | **Có** | **Liên kết môn Tab 2 (hiện điểm CK cần đạt) + Checklist ôn thi + Xuất 1 chạm Lịch điện thoại (`T08`)** | — |
| **Home Screen Widget** (`home_widget`) đếm ngược kèm điểm mục tiêu | **Không** | **Có (`T09` — Android AppWidget Light/Dark)** | Mở rộng iOS WidgetKit (khi build macOS) |

---

## 5. Quy Trình Làm Việc Chuẩn Cho 1 Người + AI Coding Agent

Để giữ tốc độ cao và tránh phát sinh bug dây chuyền trong 2.5 tuần, áp dụng quy trình cố định cho từng Epic:

1. **Mở phiên làm việc theo đúng 1 Epic** (ví dụ: *"Thực hiện các sub-task trong `docs/tasks/T02_data_layer_and_grading_engine.md`"*).
2. **Làm lần lượt từng sub-task (`T0x.1 → T0x.N`)**, tích dấu `[x]` ngay trong file Epic sau khi hoàn thành và kiểm chứng sub-task đó.
3. **Chạy Verification Gate cuối Epic:**
   ```powershell
   dart run build_runner build --delete-conflicting-outputs   # Khi có thay đổi Drift/codegen
   flutter analyze
   flutter test
   ```
4. **Kiểm tra trực quan (từ T03 trở đi):** Chạy app trên Android Emulator/Device, kiểm tra cả **Light Mode** và **Dark Mode** trước khi chuyển Epic.
5. **Git Commit sạch sau mỗi Epic:** `feat(T0x): <mô tả ngắn>` và cập nhật bảng tiến độ trong file này.
