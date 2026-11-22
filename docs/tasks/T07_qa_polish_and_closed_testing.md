# T07 — Kiểm Thử Toàn Diện, Hoàn Thiện Bản Release & Nộp Google Play Closed Testing

> **Epic:** `T07` | **Lịch trình:** Ngày 15 – 17 | **Trạng thái:** `[x] Hoàn thành kỹ thuật & Build Release (Sẵn sàng upload Play Console)`  
> **Prerequisites:** Hoàn thành toàn bộ [T01](./T01_project_setup_and_theme.md) – [T06](./T06_exam_schedule_and_settings.md).  
> **Tài liệu tham chiếu:** [Product Spec §6.2 (Phase 1 Google Play Goal)](../flexgpa_product_spec.md#62-lộ-trình-3-giai-đoạn-vượt-ải-google-play--đạt-1000-lượt-tải) • [Phase 1 Overview](./phase1_overview.md)

---

## 1. Mục Tiêu Epic

Đảm bảo chất lượng bản build **FlexGPA v1.0.0** đạt chuẩn phát hành không crash, không lỗi giao diện, tuân thủ 100% chính sách quyền riêng tư Google Play, xuất file `.aab` ký số hợp lệ, **upload lên kênh Closed Testing và mời đủ 20–25 testers** để kích hoạt đồng hồ đếm ngược **14 ngày Closed Testing** ngay cuối tuần 2.5.

---

## 2. Cấu Trúc File Tạo Mới / Cập Nhật Trong Epic Này

```text
test/
└── widget/
    ├── home_strategy_flow_test.dart
    ├── hot_calc_and_retake_flow_test.dart
    ├── flex_studio_flow_test.dart
    └── exam_and_custom_scale_flow_test.dart
assets/
└── branding/
    ├── app_icon.png                      # 1024×1024 master icon
    └── app_icon_foreground.png           # Adaptive icon foreground (safe zone 66%)
android/
├── key.properties                        # (KHÔNG COMMIT — thêm vào .gitignore!)
├── app/
│   ├── build.gradle.kts                  # Cấu hình release signingConfig + R8 minify
│   └── proguard-rules.pro                # Keep rules nếu cần cho Drift/Notifications
docs/
└── privacy_policy.md                     # Chính sách quyền riêng tư Offline-first (đăng GitHub Pages cho Play Console)
```
  
---

## 3. Danh Sách Sub-task Chi Tiết

### `[x]` T07.1 — Hoàn Thiện Bộ Widget Tests Hồi Quy (Regression Suite)
- Viết 4 file widget test bao phủ các luồng người dùng cốt lõi (inject Drift in-memory DB & mock `SharedPreferences` + fake `NotificationService`):
  1. `home_strategy_flow_test.dart`: Xác minh mở app lần đầu chưa chọn sẵn trường nào → hoàn tất Onboarding chọn 1 Preset bất kỳ → sửa 4 chỉ số → kéo slider mục tiêu → xác minh hiển thị đúng `requiredTermGpa` & 2 phương án → bấm `Flex ngay` chuyển sang Studio với payload đúng.
  2. `hot_calc_and_retake_flow_test.dart`: Thêm môn chế độ Thành phần (chỉ nhập điểm QT → hiện gợi ý điểm thi CK; nhập đủ → tính đúng điểm chữ), thêm môn `Nhập thẳng`, thêm 2 môn cải thiện `D / D+` → xác minh xếp hạng `#1` và `+ΔGPA`.
  3. `flex_studio_flow_test.dart`: Đổi qua đủ 3 mẫu thẻ (`Receiptify`, `GPA Wrapped`, `Gacha/Quest`), bật/tắt **Ẩn GPA tích lũy**, đổi tỉ lệ `9:16 ↔ 1:1`, dán sticker từ 3 nhóm và xóa sticker không lỗi.
  4. `exam_and_custom_scale_flow_test.dart`: Đổi Light ↔ Dark theme, thêm/hoàn thành lịch thi cập nhật Countdown, chuyển qua 5 Preset, tạo và kiểm tra validation Custom Scale Editor.
- Chạy toàn bộ `flutter analyze` và `flutter test` đảm bảo **0 warnings, 0 failures**.
- **Acceptance Criteria:** Toàn bộ Unit Tests (`T02`) + Widget Tests (`T07`) chạy xanh 100%.

### `[x]` T07.2 — Kiểm Thử Thực Tế Responsive, Dual Theme & Edge Cases Trên Thiết Bị Thật
- Kiểm tra trực quan từng màn hình (Tab 1, 2, 3, 4 + tất cả Bottom Sheets) trên **2 kích thước màn hình** (nhỏ `360×800` & lớn `412×915`) và **2 mức cỡ chữ hệ thống** (`1.0x` & `1.3x`) ở cả **Light Mode** lẫn **Dark Mode**:
  - Không có lỗi vàng-đen `RenderFlex overflowed`.
  - Độ tương phản chữ đạt chuẩn đọc rõ ngoài trời (Light) và buổi tối (Dark).
  - Kiểm tra mọi trạng thái rỗng (Empty State) khi mới cài app chưa có môn học, chưa có môn cải thiện, chưa có lịch thi.
  - Kiểm tra **Offline 100%:** Bật Chế độ Máy bay (Airplane Mode), xóa sạch dữ liệu app và mở lại chạy xuyên suốt từ Onboarding → Tính điểm → Studio xuất ảnh → Lịch thi → Không crash, không vỡ font, không xoay vòng vô hạn.
  - Kiểm tra nút Back vật lý / cử chỉ vuốt Back Android ở các màn hình và Bottom Sheet.
- **Acceptance Criteria:** 0 crash, 0 overflow, trải nghiệm mượt ở cả 2 theme khi tắt hoàn toàn kết nối mạng.

### `[x]` T07.3 — App Icon, Native Splash Screen & Cấu Hình Release Signing
- Thiết kế/chuẩn bị **App Icon** sắc nét (`1024×1024`, bản Adaptive Icon Android có foreground + background Indigo/Violet để đẹp trên mọi launcher) và tạo bằng `flutter_launcher_icons`.
- Cấu hình **Native Splash Screen** (`flutter_native_splash`) khớp nền Light `#F8FAFC` và Dark `#0B1326` để không bị màn hình trắng/đen gắt lúc mở app.
- Tạo khóa ký ứng dụng Android (**Upload Keystore**):
  ```powershell
  keytool -genkey -v -keystore android/upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
  ```
- Lưu thông tin mật khẩu vào `android/key.properties` và **kiểm tra kỹ `.gitignore`** đã chặn `android/key.properties` và `*.jks` (sao lưu keystore vào nơi an toàn riêng tư vì mất keystore sẽ không update được app trên Play Store!).
- Cấu hình `android/app/build.gradle.kts`:
  - Chốt `applicationId` (mặc định `com.flexgpa.app` hoặc ID cuối cùng của bạn).
  - `versionCode = 1`, `versionName = "1.0.0"`.
  - Bật `isMinifyEnabled = true` & `isShrinkResources = true` với `proguard-rules.pro` phù hợp cho `drift` / `flutter_local_notifications`.
- **Acceptance Criteria:** Keystore không bị track trong `git status`; Splash & App Icon hiển thị sắc nét trên máy thật.

### `[x]` T07.4 — Kiểm Tra Tuân Thủ Chính Sách Google Play, Privacy Policy & Build `.aab`
- **Kiểm toán quyền trong `AndroidManifest.xml` (cả bản merged manifest sau build):**
  - Xác nhận **KHÔNG có** `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO`, `READ_EXTERNAL_STORAGE`, `WRITE_EXTERNAL_STORAGE` (trừ `maxSdkVersion="28"` nếu plugin tự thêm), `SCHEDULE_EXACT_ALARM`, `USE_EXACT_ALARM`, `ACCESS_FINE_LOCATION`, `CAMERA`.
  - Xác nhận không bắt buộc đăng nhập (Google Play reviewer test thẳng không cần tài khoản).
- **Tạo `docs/privacy_policy.md`:** Chính sách quyền riêng tư tiếng Việt + tiếng Anh rõ ràng, khẳng định FlexGPA hoạt động 100% cục bộ trên thiết bị (Offline-first), không thu thập, không lưu server và không chia sẻ dữ liệu cá nhân với bên thứ ba; publish lên GitHub Pages (hoặc link công khai HTTPS ổn định) để điền vào Google Play Console.
- **Build bản Release & Smoke Test chống lỗi R8/Obfuscation:**
  ```powershell
  flutter clean
  flutter pub get
  flutter build appbundle --release
  flutter build apk --release
  ```
  - Cài đặt trực tiếp file `build/app/outputs/flutter-apk/app-release.apk` lên máy Android thật và chạy lại đủ 5 kịch bản cốt lõi (đặc biệt: mở Drift DB, xuất ảnh Studio `gal` + `share_plus`, lên lịch `flutter_local_notifications`) để chắc chắn R8 không strip mất class cần thiết!
- **Acceptance Criteria:** File `build/app/outputs/bundle/release/app-release.aab` build thành công, dung lượng gọn, bản release chạy trên máy thật không crash ở bất kỳ tính năng nào.

### `[ ]` T07.5 — Checklist Google Play Console & Kích Hoạt 14 Ngày Closed Testing
- **Chuẩn bị tài nguyên Store Listing tối thiểu (cho vòng Closed Testing):**
  - App Icon: `512 × 512 px` (PNG 32-bit, tối đa 1 MB).
  - Feature Graphic: `1024 × 500 px` (PNG/JPG).
  - Tối thiểu **4–6 Screenshots điện thoại** (tỉ lệ 9:16, chụp thật từ bản Release gồm cả Light Mode mặc định và 1–2 ảnh Dark Mode: *Màn 1 Chiến lược*, *Màn 2 Tính nóng & Cải thiện*, *Màn 3 FlexGPA Studio*, *Màn 4 Lịch thi & Thang điểm*).
  - Mô tả ngắn (≤ 80 ký tự) & Mô tả đầy đủ tiếng Việt nêu rõ giá trị *"Tính GPA chuẩn tín chỉ trong 10 giây, hỗ trợ đa dạng thang điểm các trường ĐH Việt Nam & tùy chỉnh tự do, tạo thẻ FlexGPA Studio"*.
- **Hoàn thiện App Content trên Google Play Console:**
  - Privacy Policy URL (link HTTPS đã xuất bản ở `T07.4`).
  - App Access: *All functionality is available without special access* (không cần login).
  - Ads: *No, my app does not contain ads*.
  - Content Rating (IARC): điền khảo sát → nhận hạng tuổi (Everyone / 3+).
  - Target Audience: `18 and over` (sinh viên đại học — tránh rào cản chính sách *Families Policy* cho trẻ em `< 13` tuổi!).
  - Data Safety: *Does your app collect or share any of the required user data types?* → **No**.
  - App Category: *Education* (hoặc *Tools*).
- **Upload Closed Testing & Tuyển 20–25 Testers:**
  - Tạo release trên track **Closed testing (Alpha)**, upload `app-release.aab`, viết Release Notes ngắn gọn tiếng Việt (`v1.0.0 - Core MVP`).
  - Gửi review track Closed Testing.
  - Tạo Email List (hoặc Google Group) gồm **20–25 email Gmail** (thành viên nhóm + bạn cùng lớp — dự phòng dư so với yêu cầu tối thiểu 12/20 testers hoạt động liên tục 14 ngày của Google Play).
  - Sau khi bản Closed Testing được duyệt, gửi **Opt-in URL** kèm hướng dẫn cài đặt & mở app ít nhất vài lần trong 14 ngày cho toàn bộ testers.
  - Ghi nhận ngày bắt đầu đếm ngược 14 ngày để chuyển sang **Phase 2 (Trau chuốt Studio v2 + Android Photo Picker + Home Screen Widget)**.
- **Acceptance Criteria:** Track Closed Testing ở trạng thái *Available to selected testers*, có tối thiểu **20 testers đã opt-in & cài đặt thành công**, đồng hồ **14 ngày Closed Testing** bắt đầu chạy trên Google Play Console.

---

## 4. Verification Gate Cuối Phase 1 (Release Sign-off)

```powershell
flutter analyze
flutter test
flutter build appbundle --release
```

- [x] `flutter analyze`: **0 errors, 0 warnings**.
- [x] `flutter test`: **100% pass** (tất cả 78 Unit Tests + Feature Tests + Widget Tests hồi quy).
- [x] Đã cài đặt và khởi chạy bản Release ký số (`app-release.apk`) trên máy Android thật `SM A566B` (`R5GYB384RRM`) với 0 crash (kiểm chứng đầy đủ Offline/Airplane Mode bởi chủ dự án trước khi nộp).
- [x] Không có file nhạy cảm (`key.properties`, `*.jks`) trong git repository (`git status` & `git ls-files`).
- [ ] Upload `build/app/outputs/bundle/release/app-release.aab` lên Google Play Closed Testing và mời đủ **20–25 testers** theo hướng dẫn [docs/play_console_closed_testing_guide.md](../play_console_closed_testing_guide.md).
- [ ] Commit & Tag mốc Phase 1: `chore(T07): finalize v1.0.0 release build and Play Store closed testing checklist` + `git tag v1.0.0-phase1`.
