# Bản Đặc Tả Ý Tưởng & Kịch Bản Tính Năng: Ứng Dụng FlexGPA (Flutter)

> **Học phần:** Lập trình trên thiết bị di động  
> **Nền tảng & Công nghệ:** Flutter (Android / iOS) – Kiến trúc Offline-first  
> **Giao diện chủ đạo (Theme):** **Light Mode – Fresh Gen-Z Academic Light (Mặc định)**, hỗ trợ chuyển đổi 1 chạm sang **Dark Mode – Cyber Neon Academic** hoặc theo cài đặt hệ thống.  
> **Mục tiêu đánh giá:**  
> - **Mốc 8 điểm (An toàn tuyệt đối):** Phát hành thành công (Published) trên Google Play Store nhờ kiến trúc **Offline-first**, không bắt buộc đăng nhập, tuân thủ chặt chẽ chính sách quyền riêng tư (dùng *Android Photo Picker*) và vượt qua vòng *14 ngày Closed Testing* đúng hạn.  
> - **Mốc 10 điểm (Đột phá >1.000 lượt tải):** Giải quyết triệt để sự "lười nhập liệu" bằng **Chế độ Nhập nhanh 4 chỉ số**, tích hợp sẵn thang điểm chuẩn các trường đại học lớn tại Việt Nam, đồng thời lấy **FlexGPA Studio (Xưởng chế thẻ điểm & Meme viral)** làm tính năng chủ chốt tạo hiệu ứng lan truyền tự nhiên trên Story Facebook, Instagram, TikTok, Threads.

---

## 1. Bài Toán Thực Tế & Định Vị Sản Phẩm

### 1.1. Bài toán thực tế
Sinh viên đại học/cao đẳng học theo hệ thống tín chỉ mỗi kỳ đều gặp 3 nhu cầu lớn:
1. **Muốn biết nhanh cục diện GPA:** Kỳ tới cần đạt bao nhiêu điểm để giữ học bổng/bằng Giỏi? Kỳ này trường mới trả điểm lẻ tẻ (chưa tổng kết trên hệ thống) thì GPA thực tế hiện tại là bao nhiêu? Nếu đang dính các môn điểm `D`, `D+` thì nên học cải thiện môn nào lời nhất?
2. **Ngại nhập liệu rườm rà:** Các app tính GPA hiện có bắt nhập từng môn từ năm nhất khiến sinh viên bỏ cuộc ngay từ phút đầu tiên.
3. **Nhu cầu "Flex" hoặc "Tự trào" cuối kỳ:** Khi có điểm, sinh viên rất thích đăng Story chia sẻ thành tích hoặc chế meme hài hước ("qua môn hú hồn", "còn thở là còn gỡ"), nhưng hiện tại chỉ có thể chụp màn hình cổng thông tin khô khan, thiếu thẩm mỹ.

### 1.2. Định vị khác biệt của FlexGPA
Không làm một "bảng tính Excel trên điện thoại" nhàm chán, **FlexGPA** định vị là **"Trợ lý Chiến lược GPA & Xưởng Chế Thẻ Điểm Viral cho Sinh viên"**:
* **Tính toán trong 10 giây** (không ép nhập toàn bộ lịch sử môn học).
* **Nhập điểm học phần linh hoạt 2 chế độ:** Hỗ trợ cả **Nhập điểm thành phần & tỷ lệ** lẫn **Nhập thẳng điểm tổng kết cuối học phần (hệ 10)**.
* **Cá nhân hóa chiến lược điểm:** Gợi ý tổ hợp điểm kỳ tới & xếp hạng môn học cải thiện `D / D+ / C` hiệu quả nhất.
* **Biến điểm số thành nội dung mạng xã hội cực chất:** Nhiều layout nghệ thuật, đa dạng chủ đề meme và footer thương hiệu tinh tế.

---

## 2. Hệ Thống Thang Điểm Quy Đổi Đa Trường & Cơ Chế Tính Điểm Học Phần

Ứng dụng tích hợp sẵn **5 bộ thang điểm chuẩn (Presets)** phổ biến nhất tại các trường Đại học Việt Nam, cho phép chọn 1 chạm khi mở app và hỗ trợ tùy chỉnh tự do:

### 2.1. Preset 1: Đại học Công nghệ TP.HCM (HUTECH)

* **Chế độ nhập điểm học phần linh hoạt (Người dùng tự do chuyển đổi trên từng môn hoặc toàn học kỳ):**
  1. **Chế độ Điểm thành phần & Tỷ lệ trọng số:**
     * Sinh viên nhập **Điểm quá trình (50%)** và **Điểm thi kết thúc học phần (50%)**.
     * Hỗ trợ đổi nhanh tỷ lệ trọng số cho các môn đặc thù: `50% - 50%` (phổ biến tại HUTECH), `30% - 70%`, `40% - 60%`, hoặc tùy chỉnh tỷ lệ `%`.
     * **Quy tắc làm tròn chuẩn Điều 15 HUTECH:** Điểm đánh giá quá trình, điểm thi kết thúc học phần, thực hành, đồ án được chấm theo thang điểm 10 (từ `0` đến `10`), làm tròn đến `0.5` (có công tắc bật/tắt linh hoạt).
     * Công thức tính điểm tổng kết học phần hệ 10:
       $$D_{10} = D_{\text{QT}} \times w_{\text{QT}} + D_{\text{CK}} \times w_{\text{CK}}$$
       *(Ví dụ với tỷ lệ của HUTECH $w_{\text{QT}} = 0.5, w_{\text{CK}} = 0.5$)*.
  2. **Chế độ Nhập thẳng Điểm cuối học phần (Tổng kết hệ 10):**
     * Dành cho sinh viên đã biết sẵn điểm tổng kết môn hệ 10 trên cổng đào tạo, chỉ cần gõ 1 con số duy nhất để quy đổi tức thì sang điểm chữ và hệ 4.0.

* **Bảng quy đổi chính thức Điều 15 HUTECH:**

| Trạng thái | Xếp loại | Thang điểm 10 | Điểm chữ | Thang điểm 4 | Ghi chú học vụ trong App |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **Đạt** | **Giỏi** | `8.5 – 10.0` | **A** | **4.0** | Đạt chuẩn Giỏi / Xuất sắc |
| **Đạt** | **Khá** | `7.8 – 8.4` | **B+** | **3.5** | Đạt chuẩn Khá giỏi |
| **Đạt** | **Khá** | `7.0 – 7.7` | **B** | **3.0** | Đạt chuẩn Khá |
| **Đạt** | **Trung bình** | `6.3 – 6.9` | **C+** | **2.5** | Đạt chuẩn Trung bình khá |
| **Đạt** | **Trung bình** | `5.5 – 6.2` | **C** | **2.0** | Đạt chuẩn Trung bình |
| **Đạt (Có ĐK)** | **Trung bình yếu** | `4.8 – 5.4` | **D+** | **1.5** | *Đạt có điều kiện – Gợi ý ưu tiên học cải thiện* |
| **Đạt (Có ĐK)** | **Trung bình yếu** | `4.0 – 4.7` | **D** | **1.0** | *Đạt có điều kiện – Gợi ý ưu tiên học cải thiện* |
| **Không đạt** | **Kém** | `3.0 – 3.9` | **F+** | **0.5** | *Không đạt – Bắt buộc học lại* |
| **Không đạt** | **Kém** | `0.0 – 2.9` | **F** | **0.0** | *Không đạt – Bắt buộc học lại* |

* **Quy tắc đặc thù tích hợp sẵn cho HUTECH:**
  * Các môn đạt điểm `D` (`1.0`) và `D+` (`1.5`) được tự động gắn cờ **"Đạt có điều kiện (Cần cải thiện)"** để thuật toán *GPA Simulator* ưu tiên đề xuất học lại kéo điểm trung bình chung tích lũy.

### 2.2. Các Preset Trường Đại Học Phổ Biến Khác Tại Việt Nam

| Nhóm Preset | Các trường đại học tiêu biểu áp dụng | Khác biệt cốt lõi về mốc điểm hệ 10 → hệ 4 |
| :--- | :--- | :--- |
| **Preset 2: Nhóm Thang Cộng Chuẩn (8.0 / 6.5 / 5.0)** | **IUH** (ĐH Công nghiệp TP.HCM), **HUIT** (ĐH Công Thương), **VLU** (ĐH Văn Lang), **HUST** (ĐH Bách Khoa HN), **NEU** (KTQD), **PTIT** (Bưu chính Viễn thông) | `A` (8.5–10 = 4.0) • `B+` (**8.0–8.4** = 3.5) • `B` (7.0–7.9 = 3.0) • `C+` (**6.5–6.9** = 2.5) • `C` (5.5–6.4 = 2.0) • `D+` (**5.0–5.4** = 1.5) • `D` (4.0–4.9 = 1.0) • `F` (<4.0 = 0.0) |
| **Preset 3: Nhóm Có Điểm A+ & A = 3.7/3.8** | **HCMUTE** (ĐH Sư phạm Kỹ thuật TP.HCM), **VNU** (ĐHQG Hà Nội), **CTU** (ĐH Cần Thơ) | `A+` (**9.0–10.0** = 4.0) • `A` (**8.5–8.9** = **3.7**) • `B+` (8.0–8.4 = 3.5) • `B` (7.0–7.9 = 3.0) • `C+` (6.5–6.9 = 2.5) • `C` (5.5–6.4 = 2.0) • `D+` (5.0–5.4 = 1.5) • `D` (4.0–4.9 = 1.0) • `F` (<4.0 = 0.0) |
| **Preset 4: Nhóm Kinh Tế Mở Rộng (Điểm qua môn ≥ 5.0)** | **UEH** (ĐH Kinh tế TP.HCM – Khóa mới) | Điểm qua môn tối thiểu từ `5.0` (`D+` = 1.5 hoặc `C`); có mốc `F+` (3.0–3.9 = 0.5) nhưng vẫn tính là không đạt. |
| **Preset 5: Khung 5 Mức Cơ Bản Bộ GD&ĐT (Không dấu +)** | **ĐHQG TP.HCM** (Bách Khoa HCMUT, KHTN HCMUS, CNTT UIT...), **TDTU** (ĐH Tôn Đức Thắng – quy đổi hệ 4 cơ bản) | Chỉ gồm 5 mức: `A` (8.5–10 = 4.0) • `B` (7.0–8.4 = 3.0) • `C` (5.5–6.9 = 2.0) • `D` (4.0–5.4 = 1.0) • `F` (<4.0 = 0.0). |
| **Preset 6: Tùy Chỉnh Tự Do (Custom)** | Mọi trường ĐH/CĐ khác trên toàn quốc | Cho phép người dùng tự chỉnh sửa cận dưới/cận trên hệ 10, hệ số hệ 4 và tỷ lệ điểm thành phần mặc định. |

### 2.3. Bảng Xếp Loại Học Lực Toàn Khóa (Chuẩn Tín Chỉ)
* **Xuất sắc (Excellent):** GPA từ `3.60` đến `4.00`
* **Giỏi (Very Good):** GPA từ `3.20` đến `3.59`
* **Khá (Good):** GPA từ `2.50` đến `3.19`
* **Trung bình (Average):** GPA từ `2.00` đến `2.49`
* **Yếu (Below Average - Nguy cơ cảnh báo học vụ):** GPA từ `1.00` đến `1.99`

---

## 3. Sơ Đồ Luồng Trải Nghiệm Người Dùng (User Flow Tổng Thể)

```mermaid
flowchart TD
    Start(["Mở ứng dụng FlexGPA (Light Mode Mặc định • Không cần đăng nhập)"]) --> Setup["Chọn Trường Đại Học / Thang Điểm<br/>(Để trống — Người dùng tự chọn Preset hoặc Tùy chỉnh)"]
    Setup --> ModeSelect{"Chọn chế độ sử dụng"}

    %% Nhánh 1: Đa số người dùng (Fast-Track)
    ModeSelect -->|"Đa số chọn (80%): Nhập nhanh"| QuickInput["Nhập 4 chỉ số cơ bản:<br/>1. Tổng tín chỉ toàn khóa<br/>2. Số tín chỉ đã học<br/>3. GPA tích lũy hiện tại<br/>4. Số tín chỉ kỳ hiện tại / kỳ tới"]

    QuickInput --> QuickAction{"Chọn kịch bản tính toán"}
    QuickAction -->|"Kịch bản A: Lên kế hoạch kỳ tới"| TargetSim["Đề xuất Chiến lược Điểm kỳ tới<br/>(Kéo thanh GPA mục tiêu -> Gợi ý tổ hợp A, B+, B)"]
    QuickAction -->|"Kịch bản B: Trường chưa cập nhật GPA"| CurrentCalc["Tính điểm Kỳ hiện tại & Tổng mới<br/>(Chọn Nhập điểm thành phần hoặc Nhập thẳng điểm cuối kỳ)"]

    %% Nhánh 2: Chuyên sâu (Deep-Track)
    ModeSelect -->|"Chuyên sâu (20%): Chi tiết & Học lại"| DetailInput["Quản lý chi tiết Môn học / Học kỳ<br/>(Hoặc chỉ nhập các môn điểm thấp D, D+, C, C+)"]
    DetailInput --> RetakeSim["Đề xuất Môn Học Cải Thiện Hiệu Quả Cao<br/>(Ưu tiên lọc môn D, D+ đạt có điều kiện có độ bật GPA cao nhất)"]

    %% Hội tụ về Tính năng chủ chốt: FlexGPA Studio (Kế thừa ngữ cảnh & dữ liệu)
    TargetSim -->|"Truyền GPA mục tiêu & Tổ hợp điểm"| Studio["FLEXGPA STUDIO (Tính năng chủ chốt)<br/>Tự động gợi ý Layout thẻ + Meme/Sticker theo ngữ cảnh & kết quả"]
    CurrentCalc -->|"Truyền Bảng điểm kỳ & GPA mới"| Studio
    RetakeSim -->|"Truyền Lộ trình học cải thiện & +GPA"| Studio

    Studio --> Export["Xuất ảnh 9:16 (Story) / 1:1 (Post)<br/>Kèm Footer thương hiệu tinh tế -> Chia sẻ 1 chạm"]
```

---

## 4. Kịch Bản Chi Tiết 4 Nhóm Tính Năng

### Nhóm 1 & 2: Hệ thống Tính GPA & Dự báo Chiến lược Đa Trường Hợp

Ứng dụng được thiết kế theo **2 cấp độ linh hoạt**, mặc định hướng người dùng vào luồng đơn giản nhất:

#### 🔹 Trường hợp 1 (Luồng chính - 80% người dùng): Chế độ Tổng quan & Chiến lược nhanh
Người dùng chỉ cần nhập **4 con số nền tảng** (chỉ mất 10 giây):
1. **Tổng số tín chỉ toàn khóa** (ví dụ: `135` tín chỉ).
2. **Tổng số tín chỉ đã tích lũy** (ví dụ: `85` tín chỉ).
3. **GPA tích lũy hiện tại** (ví dụ: `3.15` / 4.0).
4. **Số tín chỉ của học kỳ hiện tại hoặc học kỳ tới** (ví dụ: `18` tín chỉ).

Từ 4 chỉ số này, người dùng có ngay **2 lựa chọn kịch bản giá trị cao**:
* **Lựa chọn 1.1 – Đề xuất chiến lược điểm kỳ tới (GPA Target Simulator):**
  * **Tình huống:** Đầu học kỳ hoặc trước kỳ thi, sinh viên muốn biết kỳ tới phải học thế nào để kéo GPA lên mức Giỏi (`3.20+`) hoặc Xuất sắc (`3.60+`).
  * **Xử lý của App:** Tự động tính điểm GPA trung bình tối thiểu cần đạt trong kỳ tới và dịch ra **Kịch bản tổ hợp điểm chữ cụ thể**:
    * *Phương án 1 (Cân bằng & An toàn):* Cần đạt **4 môn điểm A** (12 tín) + **2 môn điểm B+** (6 tín) → GPA kỳ `3.75` (`+0.08` tích lũy).
    * *Phương án 2 (Bứt phá toàn diện):* Cần đạt **5 môn điểm A** (15 tín) + **1 môn B** (3 tín) → GPA kỳ `3.83` (`+0.12` tích lũy).
  * **Chuyển sang FlexGPA Studio:** Dẫn thẳng sang nút **"Tạo thẻ Mục tiêu & Bùa hộ mệnh kỳ tới!"**, tự động truyền dữ liệu *GPA mục tiêu, GPA kỳ cần đạt và tổ hợp điểm chữ* sang Studio để gợi ý các mẫu thẻ mang sắc thái **Manifest / Quyết tâm / Bùa hộ mệnh** (ví dụ: *Bùa hộ mệnh kỳ sau full A*, *Cam kết săn học bổng*).
* **Lựa chọn 1.2 – Tính nóng GPA kỳ hiện tại & Tổng tích lũy mới (Hỗ trợ nhập thành phần 50/50 hoặc nhập thẳng điểm cuối kỳ):**
  * **Tình huống:** Cuối kỳ, giảng viên đã công bố điểm từng môn (hoặc sinh viên đã có điểm quá trình 50% và vừa thi xong cuối kỳ 50%), nhưng cổng đào tạo của trường chưa chốt GPA tổng kết.
  * **Xử lý của App:** Sinh viên thêm nhanh các môn của **riêng kỳ hiện tại** với 2 tùy chọn nhập điểm:
    * **Tùy chọn A – Nhập điểm thành phần & Tỷ lệ:** Nhập *Điểm quá trình* + *Điểm thi cuối kỳ* (hoặc chọn tỷ lệ `30/70`, `40/60`). Nếu mới có Điểm quá trình, app còn gợi ý luôn *"Bạn cần thi cuối kỳ tối thiểu bao nhiêu điểm để đạt A hoặc B+"*!
    * **Tùy chọn B – Nhập thẳng Điểm cuối học phần:** Nhập trực tiếp điểm tổng kết hệ 10 (ví dụ `8.8` → tự động quy đổi ra `A = 4.0`).
  * **Chuyển sang FlexGPA Studio:** App lập tức tính **GPA Học kỳ hiện tại**, gộp thẳng vào *(Số tín chỉ đã học + GPA cũ)* để báo ngay **GPA Tích lũy mới nhất** và dẫn thẳng sang nút **"Tạo thẻ Flex kết quả kỳ này ngay!"**, truyền kèm *danh sách môn học, tỷ lệ 50/50, điểm chữ, GPA kỳ và GPA tích lũy mới* để tạo thẻ tổng kết (Hóa đơn Receiptify, GPA Wrapped, Thẻ bài Gacha...).

#### 🔹 Trường hợp 2 (Luồng chuyên sâu - 20% người dùng): Quản lý Chi tiết & Tối ưu Học Cải Thiện (Đặc trị điểm D, D+)
* **Tình huống:** Nếu các môn điểm `D` (`4.0 – 4.7` → `1.0`) và `D+` (`4.8 – 5.4` → `1.5`) là **điểm đạt có điều kiện**, sinh viên cần học cải thiện để kéo GPA tích lũy.
* **Thiết kế thông minh:** Sinh viên chỉ cần nhập thông tin tổng quan + liệt kê **danh sách các môn đang bị điểm thấp (`D`, `D+`, `C`, `C+`)** (Tên môn, Số tín chỉ, Điểm hiện tại).
* **Xử lý của App (Thuật toán ROI Học cải thiện):**
  * Công thức độ bật GPA khi cải thiện môn $i$ có số tín chỉ $c_i$ từ điểm cũ $g_{\text{old}}$ lên điểm kỳ vọng $g_{\text{new}}$ trên tổng số tín chỉ tích lũy $C_{\text{total}}$:
    $$\Delta \text{GPA}_i = \frac{c_i \times (g_{\text{new}} - g_{\text{old}})}{C_{\text{total}}}$$
  * Xếp hạng ưu tiên trực quan theo mức tăng GPA cao nhất.
* **Chuyển sang FlexGPA Studio:** Dẫn thẳng sang nút **"Tạo thẻ Chiến dịch Gỡ điểm & Lội ngược dòng!"**, tự động truyền dữ liệu *top môn ưu tiên học cải thiện, điểm cũ → điểm mục tiêu và mức bật `+ΔGPA` dự kiến* sang Studio để dựng các mẫu thẻ mang sắc thái **Comeback / Tự trào hài hước / Lộ trình lội ngược dòng** (ví dụ: *"Còn thở là còn gỡ"*, *"Kế hoạch tẩy trắng bảng điểm D/D+"*, thẻ Before → After).

---

### Nhóm 3 (Tính năng Chủ chốt - Vũ khí Viral): FlexGPA Studio – Xưởng Chế Ảnh & Meme Điểm Số

#### 1. Cơ Chế Kế Thừa Ngữ Cảnh & Biến Hóa Phong Cách Theo Nguồn Dữ Liệu (Context-Aware Studio)
Cả **3 nhánh tính toán** ở Nhóm 1 & 2 đều đi thẳng vào **FlexGPA Studio**. Dựa trên **loại tính năng nguồn** và **dữ liệu thực tế vừa tính được** (mức GPA, độ khó mục tiêu, danh sách môn học hay độ bật `+ΔGPA`), Studio sẽ tự động điền sẵn nội dung (auto-fill) và ưu tiên đề xuất phong cách thẻ + bộ meme/sticker phù hợp nhất (người dùng vẫn tự do chuyển đổi giữa tất cả các mẫu):

| Nguồn chuyển sang Studio | Dữ liệu truyền vào (Payload) | Phong cách ảnh & Layout ưu tiên gợi ý | Tông cảm xúc & Bộ Meme/Sticker tự động khớp |
| :--- | :--- | :--- | :--- |
| **Nhánh 1.1: Chiến lược điểm kỳ tới** | GPA hiện tại → GPA mục tiêu, GPA kỳ cần đạt, tổ hợp điểm chữ (`4A + 2B+`...), mức độ khả thi | **Bùa Hộ Mệnh / Manifest Card**, **Giấy Cam Kết Kỳ Mới**, **Thẻ Nhiệm Vụ Game (Quest Card)** | *Hệ Manifest & Quyết tâm:* "Bùa hộ mệnh kỳ sau full A", "GPA 3.60 tới đây", "Chế độ ôn thi bật max công suất" (nếu mục tiêu sát nút/khó: tự gợi ý meme hài hước *"Chỉ còn nước cầu cứu tổ tiên"*). |
| **Nhánh 1.2: Tính nóng GPA kỳ này** | Danh sách môn trong kỳ, điểm thành phần `50/50` hoặc tổng kết, điểm chữ, GPA kỳ & GPA tích lũy mới | **Receiptify GPA (Hóa đơn nhân phẩm)**, **GPA Wrapped**, **Thẻ Bài Gacha (SSR / SR / R / N)** | *Tự đổi theo ngưỡng GPA tính được:*<br/>• **GPA ≥ 3.60 (SSR) / ≥ 3.20 (SR):** Hệ Flex tinh tế (*"Chiến thần săn học bổng"*, *"50% Quá trình gánh 50% Cuối kỳ"*).<br/>• **GPA 2.00 – 3.19 (R) / < 2.00 (N):** Hệ Tự trào & Sinh tồn (*"Qua môn là thắng đời 1-0"*, *"Học tài thi phận"*, meme mèo khóc). |
| **Trường hợp 2: Tối ưu Học cải thiện** | Top môn `D / D+ / C` ưu tiên học lại, điểm cũ → kỳ vọng, độ bật `+ΔGPA` & GPA sau cải thiện | **Thẻ Comeback Before → After**, **Sớ Truy Nã Môn Học Lại (Wanted Poster)**, **Bảng Chiến Dịch Gỡ Điểm** | *Hệ Lội ngược dòng & Tự trào:* "Còn thở là còn gỡ", "Chiến dịch tẩy trắng bảng điểm D/D+", "Đầu tư 3 tín chỉ – Lãi ngay +0.12 GPA". |

#### 2. Đa dạng Mẫu Biểu Diễn Điểm (Card Layouts - Hỗ trợ cả Nền Sáng Pastel & Nền Tối Cyber)
* **Mẫu 1 – Receiptify GPA (Hóa đơn nhân phẩm học kỳ):** Biến các môn học trong kỳ và điểm GPA thành tờ hóa đơn in nhiệt cực chất (hiển thị rõ tỷ lệ `50/50`, điểm chữ, tổng tín chỉ, hạng SSR và mã vạch).
* **Mẫu 2 – GPA Wrapped (Cảm hứng Spotify Wrapped):** Bố cục Typography lớn, màu Gradient rực rỡ, tổng kết danh hiệu học kỳ hoặc chênh lệch GPA *Before → After*.
* **Mẫu 3 – Thẻ Bài Gacha / Quest Game (SSR / SR / R / N):** Tự động đổi khung viền theo phân hạng GPA (kết quả kỳ này) hoặc hiển thị dạng *Thẻ Nhiệm Vụ* (mục tiêu kỳ tới / chiến dịch học cải thiện).
* **Mẫu 4 – Giấy Chứng Nhận / Sớ Tổng Kết / Bùa Hộ Mệnh:** Phong cách bằng khen hài hước, "Sớ truy nã môn học cải thiện" hoặc "Bùa hộ mệnh kỳ sau full A".

#### 3. Kho Chủ Đề Trang Trí & Meme Viral
* **Tự động gợi ý theo ngữ cảnh & kết quả điểm:**
  * *Hệ Flex Tinh Tế (GPA cao):* Meme "Chiến thần săn học bổng", "50% Quá trình gánh 50% Cuối kỳ", "Áp lực tạo kim cương".
  * *Hệ Tự Trào & Sinh Tồn (GPA trung bình/thấp):* Meme mèo khóc, "Qua môn là thắng đời 1-0", "Học tài thi phận", "4.0 là chân ái".
  * *Hệ Manifest & Lội Ngược Dòng (Mục tiêu kỳ tới / Học cải thiện):* "Bùa hộ mệnh full A", "Còn thở là còn gỡ", "Kế hoạch tẩy trắng D/D+".
* **Công cụ tùy biến Canvas mượt mà trên Flutter:**
  * Kéo, thả, xoay, phóng to/thu nhỏ nhiều lớp Sticker & Text.
  * Chèn ảnh cá nhân qua **Android Photo Picker** (không cần xin quyền `READ_MEDIA_IMAGES`).
  * Xuất ảnh độ phân giải cao thông qua `RepaintBoundary` với 2 tỉ lệ chuẩn: **Story (9:16 - 1080x1920)** và **Post (1:1 - 1080x1080)**.

#### 4. Thiết kế Footer Thương Hiệu Tinh Tế (Subtle Brand Footer)
* Thiết kế dải Footer mỏng, hiện đại ở cạnh đáy thẻ:
  * Bên trái: Icon **FlexGPA Studio** + Tagline *"Tính & Flex GPA chuẩn tín chỉ"*.
  * Bên phải: Mã vạch Barcode tinh tế + Badge *"Google Play"* hòa hợp hoàn toàn với bảng màu của thẻ.

---

### Nhóm 4 (Tính năng Giữ chân người dùng): Chiến Trường Lịch Thi, Điểm Mục Tiêu & Đếm Ngược

* **Liên kết Lịch thi ↔ Môn học kỳ này (Tab 2):** Cho phép chọn nhanh môn học đã nhập ở Tab 2 khi tạo lịch thi (tự điền tên môn, mã HP, tín chỉ, trọng số). Tự động đọc điểm quá trình từ Tab 2 để hiển thị **Điểm thi cuối kỳ tối thiểu cần đạt** ngay trên thẻ lịch thi và Hero Countdown (*ví dụ: "Đã có QT 8.5 → Cần thi CK ≥ 8.5 để đạt A"*), kèm checklist ôn thi nhanh 3–5 mục.
* **Xuất 1 chạm sang Lịch điện thoại (Calendar Intent):** Thay vì cố thay thế ứng dụng lịch mặc định, cung cấp nút **"Thêm vào Lịch điện thoại"** mở thẳng Google Calendar / Apple Calendar điền sẵn tên môn, giờ thi, phòng thi và ghi chú điểm CK mục tiêu (dùng hệ thống Intent / `.ics`, **không xin quyền `READ_CALENDAR` / `WRITE_CALENDAR`**).
* **Hệ thống Nhắc lịch cục bộ (`flutter_local_notifications`):** Tự động nhắc trước kỳ thi/deadline (3 ngày, 1 ngày, và 2 tiếng trước giờ thi) theo chuẩn `inexactAllowWhileIdle`.
* **Home Screen Widget (`home_widget`):** Widget đặt ngoài màn hình chính điện thoại hiển thị môn thi gần nhất, số ngày/giờ đếm ngược, phòng thi và **điểm CK mục tiêu cần đạt**, nhấn vào mở thẳng Tab Lịch thi.

---

## 5. Hệ Thống Giao Diện Kép (Dual Theme: Light Mode Mặc Định & Dark Mode)

* **Theme Mặc định – Fresh Gen-Z Academic Light (`ThemeMode.light`):**
  * Nền chính: Snow Alabaster (`#F8FAFC`), Thẻ nổi: Pure White (`#FFFFFF`) viền mảnh `#E2E8F0` và đổ bóng mềm.
  * Màu nhấn: Academic Indigo (`#6366F1`), Fresh Emerald/Teal (`#10B981` / `#0D9488`), Warm Amber (`#F59E0B`).
  * Ưu điểm: Tối ưu độ rõ nét khi sinh viên sử dụng trên giảng đường, ngoài trời hoặc chụp màn hình báo cáo đồ án.
* **Theme Tùy chọn – Cyber Neon Academic Dark (`ThemeMode.dark`):**
  * Nền chính: Deep Nocturnal Navy (`#0B1326`), Thẻ Glassmorphism (`#131B2E`), màu nhấn Electric Violet (`#8B5CF6`) & Neon Cyan (`#06B6D4`).
  * Người dùng chuyển đổi tức thì bằng nút **`Sáng | Tối`** ngay trên thanh Header hoặc trong phần Cấu hình.

---

## 6. Kiến Trúc Kỹ Thuật Flutter & Lộ Trình Phát Triển 3 Giai Đoạn

### 6.1. Kiến trúc & Thư viện Flutter đề xuất
* **State Management & Theme Switching:** `flutter_riverpod` hoặc `provider` (quản lý trạng thái `ThemeMode`, thang điểm trường, tỷ lệ `50/50` và công thức GPA).
* **Local Database (Offline-first):** `drift` (SQLite) hoặc `hive_ce` / `shared_preferences`.
* **Canvas & Xuất ảnh:** `RepaintBoundary` + `share_plus` + `image_picker` (Android Photo Picker) + `gal`.
* **Thông báo & Widget:** `flutter_local_notifications` + `timezone` + `home_widget`.

### 6.2. Lộ trình 3 giai đoạn vượt ải Google Play & Đạt 1.000 lượt tải

| Giai đoạn | Mục tiêu trọng tâm | Phạm vi tính năng (Scope) | Hành động trên Google Play & Marketing |
| :--- | :--- | :--- | :--- |
| **Phase 1: Core MVP (Tuần 1 – Tuần 2.5)** | Có bản build hoàn chỉnh, không lỗi để **bắt đầu đếm ngược 14 ngày Closed Testing** sớm nhất có thể. | - Giao diện Light Mode (mặc định) & Dark Mode.<br/>- Chọn thang điểm (**để trống lúc mới mở để người dùng tự chọn 1 trong 5 Preset hoặc Custom Scale**).<br/>- Chế độ Nhập nhanh 4 chỉ số (Chiến lược kỳ tới & Tính điểm kỳ hiện tại với 2 chế độ: Điểm thành phần & Nhập thẳng).<br/>- Đề xuất môn học cải thiện (`D`, `D+`).<br/>- Lịch thi & Local Notification cơ bản.<br/>- **FlexGPA Studio v1:** 3 mẫu thẻ cốt lõi + 15 sticker + xuất/chia sẻ ảnh. | - Tạo ứng dụng trên Google Play Console.<br/>- Upload bản `.aab` lên kênh **Closed Testing**.<br/>- Mời đủ **20–25 testers** (thành viên nhóm + bạn cùng lớp) cài đặt để kích hoạt đồng hồ 14 ngày. |
| **Phase 2 – Chặng 1 (`v1.1.0`): Nâng Cấp Lịch Thi & Widget (Trong 14 ngày Closed Testing)** | Giải quyết trực diện feedback tester về Lịch thi và tăng độ gắn bó hằng ngày mà vẫn giữ an toàn tuyệt đối cho đợt xét duyệt Google Play. | - **`T08` Liên kết Lịch thi ↔ Môn học Tab 2 & Xuất Lịch điện thoại:** Chọn môn từ Tab 2, tự hiển thị điểm thi CK tối thiểu cần đạt ngay trên Hero Countdown & thẻ lịch thi, checklist ôn thi gọn, và nút 1 chạm đẩy sang Lịch điện thoại (Calendar Intent, không xin quyền Calendar).<br/>- **`T09` Home Screen Widget Đếm ngược (`home_widget`):** Android AppWidget (Light/Dark) hiển thị môn thi gần nhất + đếm ngược + điểm CK mục tiêu, chạm mở thẳng Tab 4. | - Đẩy bản cập nhật `v1.1.0` lên kênh **Closed Testing** trong tuần 2.<br/>- Mời nhóm bạn học tester trải nghiệm lại và ghi nhận cải thiện làm bằng chứng thuyết phục cho bảng hỏi **Production Access** của Google Play. |
| **Phase 2 – Chặng 2 (`v1.2.0`): Giữ Chân Đa Học Kỳ & Studio v2 (Ngay sau khi duyệt Production)** | Biến người dùng vãng lai thành người dùng gắn bó xuyên suốt 4 năm đại học và tăng độ phủ viral trên mạng xã hội. | - **Chốt sổ học kỳ & Biểu đồ Hành trình GPA:** Lưu lịch sử các kỳ, tự cộng dồn GPA tích lũy, vẽ biểu đồ tiến độ qua từng kỳ & dự báo Trần/Sàn loại bằng tốt nghiệp.<br/>- **FlexGPA Studio v2:** Bổ sung Mẫu thẻ 4 (*Sớ / Bùa Hộ Mệnh*), *Thẻ Khoe Lịch Thi Dày Đặc*, *Thẻ Glow-up Before → After*, và chèn ảnh cá nhân qua **Android Photo Picker**.<br/>- **Học phí học lại & Học bổng:** Ước tính chi phí học cải thiện (`VNĐ / +ΔGPA`) và thẻ kiểm tra điều kiện học bổng khuyến khích học tập. | - Hoàn thiện Store Listing (Screenshots Light & Dark Mode mới nhất).<br/>- Phát hành bản `v1.2.0` lên kênh **Production** để tối ưu retention ngay khi đón lượt tải mới. |
| **Phase 3: Bùng Nổ Viral & Cập Nhật Theo Mùa (Sau `v1.2.0`)** | Kích hoạt chiến dịch lan truyền tự nhiên đạt **>1.000 lượt tải (10 điểm)**. | - Cập nhật **Pack Sticker/Meme theo mùa** (Mùa ôn thi, Mùa trả điểm, Mùa đăng ký học phần).<br/>- Mở rộng preset thang điểm các trường ĐH theo đóng góp cộng đồng. | - Tung loạt bài seeding ảnh thẻ điểm / thẻ khoe lịch thi / meme xuất từ FlexGPA vào các Group/Confessions/Threads sinh viên các trường ĐH tại TP.HCM và toàn quốc. |
