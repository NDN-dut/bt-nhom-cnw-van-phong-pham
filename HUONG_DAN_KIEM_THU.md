# Hướng Dẫn Kiểm Thử Thủ Công & Chụp Ảnh Báo Cáo

Hướng dẫn ngắn gọn theo đúng thứ tự thao tác từ đầu đến cuối trên 1 trình duyệt duy nhất. Bạn chỉ cần đi lần lượt từ **Bước 1 -> Bước 11** là vừa test sạch toàn bộ chức năng, vừa chụp đủ ảnh đẹp để đưa vào báo cáo đồ án.

> **Chuẩn bị:**
> - Mở XAMPP Control Panel -> bật **MySQL** (và chạy Tomcat 8.5 bằng `.\scripts\deploy-xampp-tomcat.ps1` nếu chưa bật).
> - Mở trình duyệt vào: `http://localhost:8080/van-phong-pham/` (bấm `Ctrl + F5` lần đầu để đảm bảo tải CSS mới nhất).
> - Tài khoản có sẵn:
>   - Khách hàng: `khachhang` / `123456`
>   - Quản trị viên: `admin` / `admin123`

---

## Phần A — Kiểm thử phía Khách hàng

### Bước 1: Trang chủ & Xem sản phẩm theo danh mục
- **Thao tác**: Mở `http://localhost:8080/van-phong-pham/` -> bấm thử 1 danh mục trên thanh menu (VD: **Bút viết**).
- **Kiểm tra**: Hiển thị đầy đủ banner, 6 danh mục, sản phẩm nổi bật, hàng mới, tiếng Việt rõ nét không lỗi dấu.
- **Chụp ảnh báo cáo**: *Ảnh 1 — Trang chủ*.

### Bước 2: Tìm kiếm, lọc khoảng giá & sắp xếp
- **Thao tác**: Vào **Tất cả sản phẩm** (`/products`), gõ `"Thiên Long"` vào ô tìm kiếm hoặc nhập khoảng giá `30000` – `100000` -> chọn **Giá tăng dần** -> thử chuyển sang **Trang 2** khi xem tất cả sản phẩm.
- **Kiểm tra**: Kết quả lọc đúng điều kiện, giá tăng dần chính xác.
- **Chụp ảnh báo cáo**: *Ảnh 2 — Danh sách & Lọc/Tìm kiếm sản phẩm*.

### Bước 3: Chi tiết sản phẩm & Thêm vào giỏ hàng
- **Thao tác**: Bấm vào **Hộp 20 Bút Bi Thiên Long TL-027** (`id=1`), ghi nhớ số tồn kho (mặc định `65`), chỉnh số lượng thành `2` -> bấm **+ Thêm vào giỏ hàng**.
- **Kiểm tra**: Hiện thông báo xanh thành công, số trên biểu tượng **Giỏ hàng** trên góc phải tăng thành `2`.
- **Chụp ảnh báo cáo**: *Ảnh 3 — Chi tiết sản phẩm*.

### Bước 4: Đăng ký & Đăng nhập tài khoản khách
- **Thao tác**:
  1. Bấm **Đăng ký** -> tạo thử 1 tài khoản mới (VD: `testuser` / `123456`) -> hệ thống tự đăng nhập vào trang chủ.
  2. Bấm **Đăng xuất** -> vào **Đăng nhập** -> đăng nhập bằng tài khoản mẫu `khachhang` / `123456`.
  3. *(Kiểm tra nhanh Hồ sơ)*: Bấm vào tên **Trần Minh Thư** trên header -> cập nhật số điện thoại/địa chỉ -> Lưu thay đổi.
- **Chụp ảnh báo cáo**: *Ảnh 4 — Đăng nhập / Đăng ký* (và *Ảnh 5 — Hồ sơ cá nhân* nếu muốn đưa vào báo cáo).

### Bước 5: Giỏ hàng & Đặt hàng (trừ tồn kho)
- **Thao tác**:
  1. Thêm `2` hộp **Bút Bi Thiên Long TL-027** vào giỏ -> mở **Giỏ hàng** (`/cart`), thử sửa số lượng thành `3` rồi bấm **Cập nhật** (thành tiền = `285.000 đ`).
  2. Bấm **Tiến hành đặt hàng** (`/checkout`) -> chọn **Thanh toán khi nhận hàng (COD)** hoặc **Chuyển khoản** -> bấm **Xác nhận đặt hàng**.
- **Kiểm tra**:
  - Chuyển sang trang chi tiết đơn mới tạo (trạng thái **Chờ xác nhận**), giỏ hàng trở về `0`.
  - Mở lại sản phẩm **Bút Bi Thiên Long TL-027**: tồn kho giảm đúng `3` (từ `65` -> `62`).
- **Chụp ảnh báo cáo**: *Ảnh 6 — Giỏ hàng*, *Ảnh 7 — Thanh toán & Chi tiết đơn vừa đặt*.

### Bước 6: Lịch sử đơn hàng & Khách hủy đơn (hoàn tồn kho)
- **Thao tác**: Bấm **Đơn hàng** (`/orders`) -> mở chi tiết đơn vừa đặt ở Bước 5 -> bấm **Hủy đơn hàng** -> xác nhận.
- **Kiểm tra**:
  - Trạng thái đơn đổi thành **Đã hủy**, nút hủy biến mất.
  - Kiểm tra lại sản phẩm **Bút Bi Thiên Long TL-027**: tồn kho tự cộng trả lại `65`.
- **Chụp ảnh báo cáo**: *Ảnh 8 — Lịch sử đơn hàng của khách*.

---

## Phần B — Kiểm thử phân quyền & phía Quản trị (Admin)

### Bước 7: Kiểm tra phân quyền & Đăng nhập Admin
- **Thao tác**:
  1. Đang đăng nhập bằng `khachhang`, gõ thẳng `/admin/dashboard` -> **Kiểm tra**: bị chặn và đẩy về trang chủ kèm thông báo đỏ.
  2. Bấm **Đăng xuất** -> đăng nhập `admin` / `admin123` -> tự chuyển thẳng vào **Dashboard** (`/admin/dashboard`).
- **Kiểm tra**: Thấy 4 thẻ thống kê (Doanh thu `319.000 đ`, Tổng đơn hàng, Tổng sản phẩm, Khách hàng), bảng đơn mới nhất và cảnh báo tồn kho thấp.
- **Chụp ảnh báo cáo**: *Ảnh 9 — Trang tổng quan Admin (Dashboard)*.

### Bước 8: Quản lý danh mục (CRUD)
- **Thao tác**: Vào **Quản lý danh mục** (`/admin/categories`):
  1. Thêm 1 danh mục mới (VD: `Bút vẽ mỹ thuật`) -> bấm **+ Thêm danh mục**.
  2. Bấm **Sửa** danh mục vừa tạo -> đổi tên -> Lưu.
  3. Bấm **Xóa** danh mục vừa tạo -> xóa thành công. *(Thử bấm Xóa danh mục **Bút viết** đang có SP -> hệ thống chặn xóa và báo rõ số SP còn lại.)*
- **Chụp ảnh báo cáo**: *Ảnh 10 — Quản lý danh mục*.

### Bước 9: Quản lý sản phẩm (CRUD + Upload ảnh)
- **Thao tác**: Vào **Quản lý sản phẩm** (`/admin/products`):
  1. Bấm **+ Thêm sản phẩm mới** -> nhập SKU `TEST-01`, chọn danh mục, nhập tên, giá `50000`, tồn kho `20`, thử chọn 1 ảnh `.png`/`.jpg` từ máy (thấy ảnh xem trước hiện ngay) -> bấm **Tạo sản phẩm mới**.
  2. Tìm `TEST-01` -> bấm **Sửa** đổi giá thành `55000` -> Lưu -> sau đó bấm **Xóa** `TEST-01` -> xóa thành công.
  3. *(Kiểm tra ràng buộc)*: Thử bấm **Xóa** `BV-TL027` (đã có trong đơn hàng mẫu) -> hệ thống báo đỏ *"Không thể xóa sản phẩm này vì đã có trong đơn hàng..."* (không lỗi 500).
- **Chụp ảnh báo cáo**: *Ảnh 11 — Danh sách sản phẩm Admin* và *Ảnh 12 — Form Thêm/Sửa sản phẩm*.

### Bước 10: Quản lý đơn hàng (Duyệt hoàn thành -> tăng doanh thu)
- **Thao tác**: Vào **Quản lý đơn hàng** (`/admin/orders`):
  1. Bấm lọc trạng thái **Chờ xác nhận** -> chọn đơn `VPP20261208-002` (`775.000 đ`) -> chọn **Hoàn thành** -> bấm **Lưu**.
  2. Quay lại **Tổng quan (Dashboard)**: kiểm tra **Doanh thu đã hoàn thành** tự động tăng từ `319.000 đ` lên `1.094.000 đ`.
  3. Bấm **Chi tiết** 1 đơn bất kỳ để xem hóa đơn chi tiết.
- **Chụp ảnh báo cáo**: *Ảnh 13 — Quản lý đơn hàng Admin*.

### Bước 11: Quản lý tài khoản
- **Thao tác**: Vào **Quản lý tài khoản** (`/admin/users`) -> thử chuyển `nguyenvana` sang **Khóa** -> Lưu -> sau đó chuyển lại **Hoạt động** -> Lưu.
- **Kiểm tra**: Khi bị khóa sẽ hiện nhãn đỏ **Bị khóa** (không đăng nhập được); dòng `admin` đang đăng nhập được bảo vệ không cho tự khóa.
- **Chụp ảnh báo cáo**: *Ảnh 14 — Quản lý tài khoản Admin*.

---

> **Mẹo khôi phục dữ liệu sạch sau khi test xong:** Nếu bạn muốn đưa toàn bộ dữ liệu về lại trạng thái mẫu ban đầu trước khi demo/bảo vệ, chỉ cần mở phpMyAdmin -> **Import** lại file `database/schema.sql`.
