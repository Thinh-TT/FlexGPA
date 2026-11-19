# Thiết Kế Giao Diện UI/UX Preview: Ứng Dụng FlexGPA (Light Mode Mặc Định & Dark Mode)

> **Stitch Project ID:** `1319215289605259264`  
> **Theme Chính (Mặc định):** `Fresh Gen-Z Academic Light` (Light Mode – Nền sáng `#F8FAFC`, Thẻ trắng `#FFFFFF`, Indigo `#6366F1`, Emerald `#10B981`, Amber `#F59E0B`)  
> **Theme Tùy chọn (Chuyển đổi 1 chạm):** `Cyber Neon Academic` (Dark Mode – Nền tối `#0B1326`, Electric Violet `#8B5CF6`, Neon Cyan `#06B6D4`) – Xem chi tiết token tại [DESIGN_SYSTEM.md](./ui_preview/DESIGN_SYSTEM.md)  
> **Font chữ chủ đạo:** `Plus Jakarta Sans`

---

> **Lưu ý triển khai:** Các ảnh UI Preview dưới đây đang minh họa dữ liệu mẫu sau khi người dùng đã chọn trường **HUTECH**. Khi cài đặt thực tế, ứng dụng **để trống trường/thang điểm lúc mới mở** để người dùng tự chọn 1 trong 5 Preset hoặc Tùy chỉnh (Custom).

## I. Bộ Giao Diện Chính: Light Mode (Theme Mặc Định)

Người dùng có thể chuyển đổi nhanh giữa **☀️ Sáng (Mặc định)** và **🌙 Tối** ngay trên thanh Header của ứng dụng hoặc trong màn hình Cấu hình.

### 1. Màn hình Trang chủ (Light Mode): Nhập Nhanh 4 Chỉ Số & Chiến Lược Điểm Kỳ Tới
* **Ảnh chụp giao diện:** [screen1_light_home_strategy.png](./ui_preview/screen1_light_home_strategy.png)
* **Mã HTML/CSS tham chiếu:** [screen1_light_home_strategy.html](./ui_preview/screen1_light_home_strategy.html)
* **Điểm nhấn thiết kế:**
  * Nút chuyển đổi giao diện **`☀️ Sáng | 🌙`** ngay góc trên bên phải Header.
  * Thanh chọn quy chế trường: **`🎓 HUTECH (Thang 4.0 • 50/50)`** kèm huy hiệu `Điều 15 Tín chỉ`.
  * Vòng đo GPA tích lũy (`3.15 / 4.00`) + Lưới **Nhập nhanh 4 chỉ số** (*Tổng TC khóa: 135 TC*, *TC đã tích lũy: 85 TC*, *GPA hiện tại: 3.15*, *ĐK kỳ tới: 18 TC*).
  * Thanh trượt **Mục tiêu ra trường** (`3.25 - Bằng Giỏi 🏆`) + Nhiệm vụ kỳ tới (`3.72`) + **2 Phương án tổ hợp điểm chữ chuẩn HUTECH**.

### 2. Màn hình Chủ chốt (Light Mode): FlexGPA Studio – Xưởng Chế Thẻ Điểm & Meme Viral
* **Ảnh chụp giao diện:** [screen2_light_flex_studio.png](./ui_preview/screen2_light_flex_studio.png)
* **Mã HTML/CSS tham chiếu:** [screen2_light_flex_studio.html](./ui_preview/screen2_light_flex_studio.html)
* **Điểm nhấn thiết kế:**
  * Không gian Canvas sáng sủa với mẫu thẻ **"HÓA ĐƠN NHÂN PHẨM HỌC KỲ • TRƯỜNG ĐH CÔNG NGHỆ TP.HCM"** trên nền giấy in nhiệt kem Pastel (`#FFFDF9`) có đường răng cưa xé giấy chân thực.
  * Các Sticker/Meme sinh viên kéo-thả-xoay trực quan: *"Qua môn là thắng đời 1-0 🔥"*, *"50% Quá trình gánh 50% Cuối kỳ 🏋️"*, *"Chiến thần săn học bổng 👑"*.
  * **Footer thương hiệu tinh tế** ở đáy thẻ kèm mã vạch Barcode sắc nét.

### 3. Màn hình Tính Điểm Học Phần (Chế độ 50/50 & Nhập Thẳng) & Đề Xuất Học Cải Thiện (Light Mode)
* **Ảnh chụp giao diện:** [screen3_light_hot_calc_5050.png](./ui_preview/screen3_light_hot_calc_5050.png)
* **Mã HTML/CSS tham chiếu:** [screen3_light_hot_calc_5050.html](./ui_preview/screen3_light_hot_calc_5050.html)
* **Điểm nhấn thiết kế:**
  * **Thanh chuyển đổi 2 chế độ nhập điểm học phần linh hoạt:**
    1. **`⚖️ Thành phần (50/50)` (ví dụ theo quy chế HUTECH trên ảnh mẫu):** Có dãy chip chọn nhanh tỷ lệ `50% - 50%`, `30% - 70%`, `40% - 60%`. Hiển thị 2 ô nhập song song (*Điểm Quá trình 50% - Làm tròn 0.5* và *Điểm Thi Cuối kỳ 50%*) → Tự động tính điểm tổng kết hệ 10 và quy đổi sang điểm chữ hệ 4.
    2. **`🎯 Nhập thẳng`:** Cho phép nhập trực tiếp 1 ô *Điểm tổng kết học phần (Thang điểm 10)* đối với các môn đã có điểm cuối cùng.
  * **Đề xuất Môn Học Cải Thiện (Đặc trị D / D+ HUTECH):** Tự động lọc các môn điểm `D` (`1.0`) và `D+` (`1.5`) đạt có điều kiện và xếp hạng ưu tiên môn học lại giúp tăng GPA tích lũy mạnh nhất (`+0.12`, `+0.07`).

### 4. Màn hình Lịch Thi, Widget Đếm Ngược & Cấu Hình Thang Điểm Trường (Light Mode)
* **Ảnh chụp giao diện:** [screen4_light_exam_scale.png](./ui_preview/screen4_light_exam_scale.png)
* **Mã HTML/CSS tham chiếu:** [screen4_light_exam_scale.html](./ui_preview/screen4_light_exam_scale.html)
* **Điểm nhấn thiết kế:**
  * Khối **Giao diện ứng dụng** cho phép chọn `☀️ Sáng (Mặc định)`, `🌙 Tối (Cyber Neon)`, hoặc `📱 Hệ thống`, kèm thông tin quy tắc mặc định `50% Quá trình - 50% Cuối kỳ`.
  * **Preview Widget Màn hình chính** đếm ngược giờ thi/báo cáo đồ án (*Khu E - Phòng E1.08.04*) + Công tắc nhắc lịch tự động.
  * Ma trận 9 mức điểm **Điều 15 HUTECH** (`A`, `B+`, `B`, `C+`, `C`, `D+`, `D`, `F+`, `F`) và công tắc *"Làm tròn điểm thành phần đến 0.5"*.

---

## II. Bộ Giao Diện Tùy Chọn: Dark Mode (Cyber Neon Academic)

Khi người dùng chuyển sang chế độ **🌙 Tối**, toàn bộ ứng dụng chuyển sang bảng màu **Cyber Neon Academic** bảo vệ mắt khi học đêm:

1. **Trang chủ & Chiến lược GPA (Dark Mode):** [screen1_home_strategy.png](./ui_preview/screen1_home_strategy.png) | [HTML](./ui_preview/screen1_home_strategy.html)
2. **FlexGPA Studio (Dark Mode):** [screen2_flex_studio.png](./ui_preview/screen2_flex_studio.png) | [HTML](./ui_preview/screen2_flex_studio.html)
3. **Tính nóng & Học cải thiện (Dark Mode):** [screen3_hot_calc_retake.png](./ui_preview/screen3_hot_calc_retake.png) | [HTML](./ui_preview/screen3_hot_calc_retake.html)
4. **Lịch thi & Thang điểm (Dark Mode):** [screen4_exam_scale.png](./ui_preview/screen4_exam_scale.png) | [HTML](./ui_preview/screen4_exam_scale.html)
