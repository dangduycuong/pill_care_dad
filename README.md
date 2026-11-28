# pill_care_dad
# 💊 Ứng Dụng Nhắc Uống Thuốc Cho Bố (Android)

Ứng dụng Flutter cá nhân được thiết kế tối giản, chữ lớn, dành riêng cho bố sử dụng hàng ngày để theo dõi việc uống thuốc điều trị định kỳ (cấp phát theo tháng).

---

## 🎯 Mục tiêu cốt lõi
1. **Nhắc nhở đúng giờ:** Đổ chuông báo thức hàng ngày vào khung giờ cố định, không bị hệ thống Android tắt ngầm.
2. **Xác thực trực quan:** Bắt buộc chụp ảnh viên thuốc lúc chuẩn bị uống để xác nhận, tránh trường hợp người lớn tuổi quên hoặc uống nhầm/uống đúp.
3. **Lưu trữ & Theo dõi từ xa:** Đồng bộ ngày giờ uống, liều lượng và hình ảnh lên **Firebase** để người thân có thể kiểm tra lại bất cứ lúc nào.

---

## 📱 Cấu trúc 3 màn hình chính

### 1. Màn hình Trang chủ (Home)
* Hiển thị thông tin thuốc hiện tại: **Tên thuốc**, **Liều lượng**, **Giờ uống**, **Số viên còn lại trong tháng**.
* **Trạng thái chưa uống:** Nút bấm kích thước lớn *"CHỤP ẢNH & XÁC NHẬN UỐNG"*.
* **Trạng thái đã uống:** Khóa nút xác nhận, hiển thị giờ đã uống hôm nay và ảnh chụp viên thuốc vừa xác nhận.

### 2. Màn hình Lịch sử (History)
* Danh sách các lần đã uống xếp theo ngày mới nhất.
* Mỗi bản ghi hiển thị: Ngày giờ chính xác, Tên thuốc, Liều lượng và ảnh chụp thu nhỏ (bấm vào để phóng to).

### 3. Màn hình Cài đặt thuốc tháng mới (Settings - Dành cho người thân)
* Nhập/cập nhật thông tin sau mỗi lần đi khám định kỳ hàng tháng:
  * Tên thuốc
  * Liều lượng (VD: 1 viên)
  * Tổng số viên mới nhận (VD: 30 viên)
  * Giờ báo thức nhắc nhở hàng ngày

---

## 🛠️ Công nghệ & Thư viện sử dụng
* **Framework:** Flutter (Android)
* **Backend & Database:**
  * **Cloud Firestore:** Lưu thông tin cấu hình thuốc và lịch sử uống (`med_name`, `dosage`, `taken_at`, `image_url`).
  * **Firebase Storage:** Lưu trữ hình ảnh chụp viên thuốc.
* **Thư viện chính (Packages):**
  * `flutter_local_notifications` & `timezone`: Đặt lịch báo thức chính xác hàng ngày.
  * `image_picker`: Mở nhanh camera chụp ảnh thuốc.
  * `intl`: Định dạng ngày giờ tiếng Việt.

---

## 🚀 Lộ trình thực hiện (Checklist)
- [x] Khởi tạo Repository trên GitHub và viết tài liệu ý tưởng (`README.md`).
- [ ] Tạo project Flutter mới trên máy tính và đẩy commit đầu tiên.
- [ ] Thiết kế giao diện tĩnh (UI) cho 3 màn hình với cỡ chữ lớn, dễ nhìn.
- [ ] Tích hợp tính năng mở Camera chụp ảnh thuốc.
- [ ] Cấu hình báo thức nhắc nhở hàng ngày trên Android (`Exact Alarm`).
- [ ] Kết nối Firebase (Firestore + Storage) để lưu dữ liệu & ảnh lên mây.
- [ ] Build file `.apk`, cài đặt lên điện thoại của bố và cấu hình pin không hạn chế.
