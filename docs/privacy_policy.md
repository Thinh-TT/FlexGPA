# Chính Sách Quyền Riêng Tư (Privacy Policy) — FlexGPA

**Ngày có hiệu lực (Effective Date):** 22/11/2026  
**Ứng dụng (Application):** FlexGPA (`com.flexgpa.app`)  
**Nền tảng (Platform):** Android & iOS

---

## PHẦN 1: TIẾNG VIỆT

### 1. Cam Kết Cốt Lõi: 100% Cục Bộ Trên Thiết Bị (Offline-First & Zero Data Collection)
**FlexGPA** được thiết kế với triết lý **100% Offline-first** nhằm bảo vệ tuyệt đối quyền riêng tư của sinh viên:
- **Không yêu cầu tài khoản:** Bạn sử dụng toàn bộ tính năng của ứng dụng ngay lập tức mà không cần đăng ký, không cần đăng nhập email, số điện thoại hay tài khoản mạng xã hội.
- **Không thu thập dữ liệu cá nhân:** FlexGPA **không** thu thập, **không** truyền tải và **không** lưu trữ bất kỳ dữ liệu cá nhân hay điểm số nào của bạn trên máy chủ từ xa (server/cloud).
- **Không chia sẻ với bên thứ ba:** Ứng dụng **không** tích hợp SDK quảng cáo, **không** gắn công cụ theo dõi hành vi (analytics/trackers) và **không** chia sẻ dữ liệu với bất kỳ bên thứ ba nào.

### 2. Dữ Liệu Được Lưu Trữ Cục Bộ Trên Thiết Bị Của Bạn Như Thế Nào?
Mọi thông tin bạn nhập vào ứng dụng chỉ được lưu trữ duy nhất trong bộ nhớ nội bộ an toàn (App Sandbox) trên chính điện thoại của bạn thông qua cơ sở dữ liệu cục bộ **SQLite (`Drift`)** và **`SharedPreferences`**, bao gồm:
- Cấu hình thang điểm đại học đã chọn hoặc thang điểm tùy chỉnh.
- Các chỉ số GPA tích lũy, số tín chỉ, danh sách môn học kỳ hiện tại và danh sách môn dự kiến học cải thiện.
- Danh sách lịch thi, phòng thi và cấu hình nhắc lịch thi.
- Giao diện Sáng / Tối (`ThemeMode`).

Khi bạn xóa dữ liệu ứng dụng hoặc gỡ cài đặt **FlexGPA**, toàn bộ dữ liệu cục bộ này sẽ được xóa vĩnh viễn khỏi thiết bị.

### 3. Minh Bạch Về Quyền Truy Cập Thiết Bị (App Permissions)
FlexGPA tuân thủ nghiêm ngặt nguyên tắc tối thiểu hóa quyền trên Google Play. Ứng dụng **chỉ sử dụng 2 quyền hệ thống tiêu chuẩn** phục vụ tính năng nhắc lịch thi cục bộ:

| Quyền hệ thống | Mục đích sử dụng |
| :--- | :--- |
| `android.permission.POST_NOTIFICATIONS` | Hiển thị thông báo nhắc lịch thi cục bộ trên điện thoại (trước 3 ngày, 1 ngày và 2 giờ) khi và chỉ khi bạn chủ động bật tính năng nhắc lịch thi. |
| `android.permission.RECEIVE_BOOT_COMPLETED` | Khôi phục các lịch nhắc thi cục bộ đã đặt sau khi bạn khởi động lại điện thoại. |

**Các quyền nhạy cảm mà FlexGPA TUYỆT ĐỐI KHÔNG YÊU CẦU:**
- **Không** xin quyền đọc kho ảnh/video (`READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO`, `READ_EXTERNAL_STORAGE`). Khi bạn bấm *"Tải ảnh HD"* hoặc *"Chia sẻ"* trong **FlexGPA Studio**, ứng dụng chỉ ghi ảnh thẻ điểm mới tạo vào Thư viện qua **Android MediaStore API (`gal`)** hoặc chuyển qua **System Share Sheet (`share_plus`)** mà không truy cập ảnh cá nhân của bạn.
- **Không** xin quyền báo thức chính xác (`SCHEDULE_EXACT_ALARM`, `USE_EXACT_ALARM`), **không** xin quyền Camera, Micro, Danh bạ hay Vị trí (`ACCESS_FINE_LOCATION`).

### 4. Đối Tượng Sử Dụng
FlexGPA được xây dựng dành cho **sinh viên đại học và cao đẳng (từ 18 tuổi trở lên)**. Ứng dụng không hướng tới trẻ em dưới 13 tuổi.

### 5. Thay Đổi Chính Sách & Liên Hệ
Nếu có bất kỳ cập nhật nào đối với Chính sách quyền riêng tư này trong các phiên bản tương lai, chúng tôi sẽ công bố rõ ràng tại trang này và trong phần thông tin ứng dụng trên Google Play.
- **Email hỗ trợ:** `support@flexgpa.app` (hoặc qua trang GitHub chính thức của dự án).

---

## PART 2: ENGLISH VERSION

### 1. Core Commitment: 100% Offline-First & Zero Data Collection
**FlexGPA** (`com.flexgpa.app`) is built as a **100% Offline-first** utility for university students:
- **No Account or Login Required:** All features are immediately accessible without creating an account or providing your name, email address, phone number, or student ID.
- **Zero Personal Data Collection:** FlexGPA does **not** collect, transmit, or store any personal data, grades, or academic records on external servers.
- **Zero Third-Party Sharing, Ads, or Trackers:** FlexGPA contains **no** third-party advertising SDKs, **no** behavioral analytics trackers, and never sells or shares user data.

### 2. Local Data Storage on Your Device
All academic inputs (selected university grading scale, custom scale tiers, GPA calculations, course lists, retake plans, exam schedules, and Light/Dark theme preferences) are stored exclusively inside your device's private application sandbox using local **SQLite (`Drift`)** and **`SharedPreferences`**.
- You retain 100% control over your data. Clearing the app storage or uninstalling FlexGPA permanently removes all locally stored data from your device.

### 3. Permissions Transparency
FlexGPA follows Google Play's strict minimum-permission policy and requests **only** the following permissions:
- **`android.permission.POST_NOTIFICATIONS`**: Used solely to deliver local exam countdown reminders (3 days, 1 day, and 2 hours before an exam) when explicitly enabled by the user.
- **`android.permission.RECEIVE_BOOT_COMPLETED`**: Used solely to reschedule active local exam reminders after a device reboot.

**Permissions We Never Request:**
- We do **not** request `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO`, or `READ_EXTERNAL_STORAGE`. Saving FlexGPA Studio scorecards uses the scoped Android MediaStore API (`gal`) and Android's native Share Sheet (`share_plus`) without reading your photo library.
- We do **not** request `SCHEDULE_EXACT_ALARM`, `USE_EXACT_ALARM`, `CAMERA`, `RECORD_AUDIO`, `READ_CONTACTS`, or Location permissions.

### 4. Target Audience
FlexGPA is designed for **university and college students (aged 18 and older)** and is not directed at children under the age of 13.

### 5. Changes & Contact
Any future updates to this Privacy Policy will be published on this page with an updated effective date.
- **Contact:** `support@flexgpa.app`
