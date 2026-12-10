# Hướng Dẫn Kiểm Thử Thủ Công Các Nghiệp Vụ Phức Tạp

Tài liệu này mô tả cơ chế xử lý và từng bước kiểm thử thủ công (Manual Testing) các nghiệp vụ quan trọng của **Website Kinh Doanh Văn Phòng Phẩm**, giúp nhóm tự kiểm tra lỗi và chuẩn bị kịch bản demo khi bảo vệ đồ án.

> **Lưu ý nhanh trước khi test:**
> - Mở **XAMPP Control Panel** -> bật **MySQL** (và **Apache** nếu muốn mở phpMyAdmin xem trực tiếp dữ liệu tại `http://localhost/phpmyadmin`).
> - Chạy Tomcat và mở trình duyệt tại `http://localhost:8080/van-phong-pham/`.
> - Tài khoản mặc định (mật khẩu lưu plain text trong bảng `users`):
>   - Admin: `admin` / `admin123`
>   - Khách hàng 1: `khachhang` / `123456`
>   - Khách hàng 2: `nguyenvana` / `123456`
> - Nên mở **2 trình duyệt** (hoặc 1 cửa sổ thường + 1 cửa sổ Ẩn danh/Incognito): một bên đăng nhập **Khách hàng**, một bên đăng nhập **Admin** để test các tình huống tương tác qua lại dễ nhất.

---

## 1. Đặt hàng với JDBC Transaction & Kiểm tra tồn kho nguyên tử

**Cơ chế kỹ thuật**: `CheckoutServlet` -> `OrderBO.placeOrder()` -> `OrderDAO.createOrder()` mở transaction (`setAutoCommit(false)`), khóa dòng sản phẩm bằng `SELECT ... FOR UPDATE`, kiểm tra trạng thái `active = 1` và `stock >= quantity`, trừ tồn kho, tạo `orders` + `order_items`, rồi mới `commit()`. Nếu bất kỳ sản phẩm nào trong giỏ không đủ hàng -> `rollback()` toàn bộ.

### Kịch bản 1A: Đặt hàng thành công & chống tạo trùng đơn khi bấm F5 (PRG)
1. Đăng nhập tài khoản `khachhang` / `123456`.
2. Mở chi tiết sản phẩm **Hộp 20 Bút Bi Thiên Long TL-027** (`id=1`), ghi nhớ số lượng tồn kho hiện tại (mặc định `65`).
3. Chọn số lượng `3`, bấm **Thêm vào giỏ hàng** -> mở `/cart` kiểm tra thành tiền = `285.000 đ`.
4. Bấm **Tiến hành đặt hàng** -> chọn phương thức **Chuyển khoản ngân hàng** -> bấm **Xác nhận đặt hàng**.
5. **Kết quả kỳ vọng**:
   - Chuyển sang trang chi tiết đơn mới có thông báo xanh *"Đặt hàng thành công!"* kèm khung hướng dẫn chuyển khoản có mã đơn hàng.
   - Bấm **F5 (Refresh)** trang kết quả: **không** phát sinh đơn hàng trùng lặp (nhờ Post-Redirect-Get).
   - Giỏ hàng trên thanh header trở về `0`.
   - Quay lại trang sản phẩm `id=1` (hoặc kiểm tra bảng `products` trong phpMyAdmin): `stock` giảm đúng `3` (từ `65` xuống `62`).

### Kịch bản 1B: Rollback toàn bộ khi tồn kho thay đổi ngay lúc đang thanh toán
1. Bên trình duyệt **Khách hàng**: thêm 2 sản phẩm vào giỏ — VD: `BV-TL027` (số lượng `2`) và `BV-MAY01` (**Bút Máy Hồng Hà**, tồn kho mặc định `8`, chọn số lượng `5`), rồi vào trang `/checkout` (chưa bấm xác nhận).
2. Bên trình duyệt **Admin**: vào **Quản lý sản phẩm** -> sửa sản phẩm `BV-MAY01` giảm tồn kho xuống còn `2` -> Lưu.
3. Quay lại trình duyệt **Khách hàng** đang mở sẵn `/checkout`, bấm **Xác nhận đặt hàng**.
4. **Kết quả kỳ vọng**:
   - Hệ thống báo lỗi đỏ: *"Sản phẩm 'Bút Máy Luyện Chữ Cao Cấp Hồng Hà...' chỉ còn 2 sản phẩm trong kho."*
   - Kiểm tra tồn kho của `BV-TL027` trong DB/Admin: **KHÔNG bị trừ** (chứng minh transaction đã `rollback` trọn vẹn cả 2 món, không bị trừ lẻ 1 món).
   - Giỏ hàng tự cập nhật lại số lượng `BV-MAY01` tối đa bằng `2` theo kho thực tế.

---

## 2. Hủy đơn hàng & Tự động hoàn tồn kho (Khách hàng & Admin)

**Cơ chế kỹ thuật**: `OrderDAO.cancelByCustomer()` và `OrderDAO.updateStatus()` chạy trong transaction: chỉ cho phép chuyển sang `CANCELLED` khi đơn chưa chốt, sau đó cộng trả `products.stock = stock + quantity` cho từng dòng trong `order_items`.

### Kịch bản 2A: Khách hàng tự hủy đơn ở trạng thái "Chờ xác nhận" (`PENDING`)
1. Dùng đơn hàng vừa tạo ở Kịch bản 1A (đang ở trạng thái `Chờ xác nhận`).
2. Vào **Đơn hàng** (`/orders`) -> mở chi tiết đơn đó -> bấm nút **Hủy đơn hàng** -> xác nhận hộp thoại.
3. **Kết quả kỳ vọng**:
   - Trạng thái đơn đổi thành **Đã hủy** (`CANCELLED`), nút **Hủy đơn hàng** biến mất.
   - Kiểm tra lại tồn kho sản phẩm `BV-TL027`: tăng trở lại đúng `+3` (từ `62` về `65`).

### Kịch bản 2B: Khách không thể hủy khi Admin đã xác nhận / đang giao
1. Bên **Admin**: vào `/admin/orders`, chuyển một đơn `PENDING` (VD `VPP20261210-003`) sang **Đã xác nhận** (`CONFIRMED`) hoặc **Đang giao** (`SHIPPING`).
2. Bên **Khách hàng** (`khachhang`): mở chi tiết đơn đó.
3. **Kết quả kỳ vọng**:
   - Nút **Hủy đơn hàng** không còn hiển thị (kể cả gửi POST trực tiếp lên `/orders` với `action=cancel` vẫn bị `OrderDAO` chặn và báo lỗi).

### Kịch bản 2C: Admin hủy đơn đang xử lý & Khóa trạng thái đơn đã chốt
1. Bên **Admin**: mở một đơn đang ở `CONFIRMED` hoặc `SHIPPING` -> đổi trạng thái thành **Hủy đơn** -> Lưu.
2. **Kết quả kỳ vọng**:
   - Tồn kho các sản phẩm trong đơn được cộng trả chính xác.
   - Sau khi đơn chuyển sang `CANCELLED` hoặc `COMPLETED`, cột cập nhật hiện **"Đã chốt"** (không cho sửa trạng thái lại để tránh hoàn tồn kho 2 lần hoặc làm sai lệch doanh thu).

---

## 3. Đồng bộ giỏ hàng & Snapshot giá trong hóa đơn cũ

**Cơ chế kỹ thuật**: Khi tải `/cart` hoặc `/checkout`, `CartBO.refreshCart()` truy vấn lại giá/tồn kho/trạng thái `active` mới nhất từ DB; còn bảng `order_items` lưu bản sao `product_name` và `unit_price` lúc mua.

### Kịch bản 3A: Đồng bộ giá & ẩn sản phẩm trong giỏ
1. **Khách hàng**: thêm sản phẩm `BV-GEL05` (giá `48.000 đ`) vào giỏ hàng.
2. **Admin**: sửa giá `BV-GEL05` thành `55.000 đ` -> Lưu.
3. **Khách hàng**: tải lại trang `/cart`.
4. **Kết quả kỳ vọng**: Đơn giá và tổng tiền trong giỏ tự động cập nhật thành `55.000 đ`. Nếu Admin bỏ tick **"Đang mở bán"**, sản phẩm đó tự động được gỡ khỏi giỏ hàng của khách.

### Kịch bản 3B: Hóa đơn cũ giữ nguyên giá tại thời điểm mua
1. Xem chi tiết đơn hàng mẫu `VPP20261205-001` (sản phẩm `BV-TL027` mua với đơn giá `95.000 đ`).
2. **Admin**: sửa giá `BV-TL027` lên `120.000 đ` -> Lưu.
3. Mở lại chi tiết đơn `VPP20261205-001` (ở cả phía Khách và Admin).
4. **Kết quả kỳ vọng**: Đơn cũ vẫn hiển thị đúng `95.000 đ` và tổng tiền `319.000 đ` không bị biến đổi. *(Nhớ sửa giá về lại `95.000 đ` sau khi test xong.)*

---

## 4. Phân quyền (`AdminAuthFilter`) & Quản lý tài khoản

**Cơ chế kỹ thuật**: `AdminAuthFilter` chặn mọi URL `/admin/*`, kiểm tra `session.getAttribute("currentUser")`, quyền `ADMIN` và trạng thái `active = 1`.

### Kịch bản 4A: Chặn truy cập trái phép & tự quay lại trang cũ sau khi đăng nhập
1. Mở trình duyệt chưa đăng nhập -> gõ thẳng `http://localhost:8080/van-phong-pham/admin/products`.
2. **Kết quả kỳ vọng**: Tự động chuyển về `/login` kèm thông báo yêu cầu đăng nhập quản trị.
3. Nhập `admin` / `admin123` -> bấm Đăng nhập -> hệ thống tự chuyển thẳng về đúng trang `/admin/products` ban đầu.

### Kịch bản 4B: Tài khoản Khách hàng không vào được `/admin/*`
1. Đăng nhập tài khoản `khachhang` / `123456`.
2. Gõ thẳng trên thanh địa chỉ: `http://localhost:8080/van-phong-pham/admin/dashboard`.
3. **Kết quả kỳ vọng**: Bị đẩy về `/home` kèm thông báo đỏ *"Bạn không có quyền truy cập khu vực quản trị."*

### Kịch bản 4C: Khóa tài khoản & chặn Admin tự khóa mình
1. Đăng nhập `admin` -> vào **Quản lý tài khoản** (`/admin/users`).
2. Quan sát dòng `admin`: không có form khóa/hạ quyền (tầng `UserBO` cũng chặn ở backend).
3. Chuyển tài khoản `nguyenvana` sang trạng thái **Khóa** -> Lưu.
4. Sang trình duyệt ẩn danh, thử đăng nhập `nguyenvana` / `123456`.
5. **Kết quả kỳ vọng**: Đăng nhập bị từ chối với thông báo *"Tài khoản của bạn hiện đang bị khóa..."*. Sau đó Admin mở khóa lại -> đăng nhập bình thường.

---

## 5. Toàn vẹn dữ liệu khi Xóa Danh mục & Xóa Sản phẩm

**Cơ chế kỹ thuật**:
- `CategoryBO.delete()` kiểm tra `countProductsInCategory` trước khi `DELETE`.
- `ProductDAO.deleteOrDeactivate()` kiểm tra `order_items`: nếu sản phẩm đã từng được mua sẽ tự chuyển sang ẩn (`active = 0`) thay vì xóa cứng gây lỗi khóa ngoại.

### Kịch bản 5A: Xóa danh mục còn sản phẩm vs danh mục trống
1. Vào `/admin/categories` -> thử bấm **Xóa** danh mục **Bút viết** (đang có 4 SP).
   - **Kỳ vọng**: Bị chặn + báo lỗi *"Không thể xóa danh mục này vì vẫn còn 4 sản phẩm thuộc danh mục."*
2. Thêm mới 1 danh mục tên `"Test danh mục tạm"` -> bấm **Xóa** danh mục vừa tạo.
   - **Kỳ vọng**: Xóa thành công khỏi DB.

### Kịch bản 5B: Xóa sản phẩm đã có đơn hàng vs sản phẩm mới chưa có đơn
1. Vào `/admin/products` -> thử bấm **Xóa** sản phẩm `BV-TL027` (đã nằm trong đơn hàng mẫu #1 và #2).
   - **Kỳ vọng**: Không lỗi 500; hiện thông báo *"Sản phẩm đã có trong đơn hàng nên đã được chuyển sang trạng thái Ẩn (Ngừng bán)."*, nhãn đổi sang **Đang ẩn**, trang khách hàng không còn thấy sản phẩm này nhưng chi tiết đơn cũ vẫn nguyên vẹn. *(Sau khi test có thể vào Sửa -> tick lại "Đang mở bán".)*
2. Tạo mới 1 sản phẩm thử nghiệm (chưa ai đặt mua) -> bấm **Xóa**.
   - **Kỳ vọng**: Xóa vĩnh viễn khỏi bảng `products` + thông báo *"Đã xóa sản phẩm khỏi hệ thống."*

---

## 6. Upload ảnh sản phẩm (`@MultipartConfig`) & Kiểm tra định dạng file

**Cơ chế kỹ thuật**: `AdminProductServlet` nhận file qua `Part`, `UploadUtil` chỉ cho phép `.jpg, .jpeg, .png, .webp, .gif, .svg` (tối đa 5MB), lưu ra thư mục bền vững `${catalina.base}/vpp-uploads/products/` và phục vụ ảnh qua `UploadedFileServlet` (`/uploads/*`) có chống path traversal.

### Kịch bản 6:
1. Vào `/admin/products?action=create` -> chọn 1 ảnh `.png` hoặc `.jpg` trên máy tính:
   - **Kỳ vọng**: Ảnh xem trước (preview) hiện ngay trên form trước khi bấm Lưu; sau khi lưu, sản phẩm hiển thị ảnh thật ở cả danh sách Admin và trang Khách hàng (URL ảnh dạng `/van-phong-pham/uploads/products/<uuid>.png`).
2. Thử sửa sản phẩm và chọn 1 file không phải ảnh (VD `.txt` hoặc `.pdf`):
   - **Kỳ vọng**: Bị từ chối + báo lỗi *"Định dạng ảnh không hợp lệ..."*, dữ liệu form vẫn được giữ lại.

---

## 7. Doanh thu Dashboard & Lọc/Phân trang kết hợp

### Kịch bản 7A: Doanh thu Dashboard cập nhật theo trạng thái `COMPLETED`
1. Vào `/admin/dashboard`, ghi lại số **Doanh thu đã hoàn thành** (mặc định `319.000 đ` từ đơn #1).
2. Vào `/admin/orders`, chuyển đơn #2 (`VPP20261208-002`, giá trị `775.000 đ`, đang `SHIPPING`) sang **Hoàn thành** (`COMPLETED`).
3. Quay lại `/admin/dashboard`:
   - **Kỳ vọng**: Doanh thu tự động tăng lên `1.094.000 đ` (`319.000 + 775.000`).

### Kịch bản 7B: Lọc đa điều kiện & Phân trang giữ nguyên bộ lọc
1. Ở trang `/products`, kết hợp đồng thời: chọn danh mục hoặc nhập từ khóa `"Thiên Long"` + lọc khoảng giá `30000` đến `100000` + chọn sắp xếp **Giá tăng dần**.
2. Kiểm tra thứ tự giá trả về đúng tăng dần và số lượng sản phẩm khớp với tiêu đề.
3. Khi xem **Tất cả sản phẩm** (16 SP, 9 SP/trang -> có 2 trang), bấm sang **Trang 2** trong khi đang chọn sắp xếp **Giá giảm dần**:
   - **Kỳ vọng**: Tham số `sort=price_desc` vẫn được giữ nguyên trên URL trang 2 và sản phẩm trang 2 tiếp nối đúng thứ tự giảm dần từ trang 1.
