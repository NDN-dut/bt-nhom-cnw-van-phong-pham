# Website Kinh Doanh Văn Phòng Phẩm (JSP / Servlet MVC)

Đồ án nhóm môn **Công nghệ Web** xây dựng bằng **Java JSP / Servlet (`javax.servlet`, Servlet 3.1 / JSP 2.3 / JSTL 1.2)** theo mô hình **MVC chuẩn phân lớp** kết hợp **MySQL / MariaDB** và **Maven**.

---

## 1. Kiến trúc dự án (MVC)

Dự án tuân thủ chặt chẽ cấu trúc phân lớp từ tài liệu môn học:

```text
van-phong-pham/
├── pom.xml                          # Quản lý thư viện Maven (biên dịch bytecode Java 8)
├── database/
│   └── schema.sql                   # Khởi tạo CSDL van_phong_pham + dữ liệu mẫu
├── HUONG_DAN_KIEM_THU.md            # Kịch bản kiểm thử thủ công các nghiệp vụ phức tạp
├── scripts/
│   └── deploy-xampp-tomcat.ps1      # Script build & deploy nhanh vào XAMPP Tomcat (Windows)
└── src/main/
    ├── java/
    │   ├── controller/              # Các Servlet khách hàng (+ controller.admin cho Admin)
    │   ├── filter/                  # CharacterEncodingFilter (UTF-8), AdminAuthFilter
    │   ├── model/
    │   │   ├── bean/                # Các lớp đối tượng dữ liệu (User, Category, Product, Order...)
    │   │   ├── bo/                  # Business Object — xử lý nghiệp vụ & kiểm tra hợp lệ
    │   │   └── dao/                 # Data Access Object — toàn bộ câu lệnh SQL + Transaction
    │   └── util/                    # ValidationUtil, UploadUtil
    ├── resources/
    │   ├── db.properties            # Cấu hình mặc định cho XAMPP (localhost:3306, root, rỗng)
    │   └── db.local.properties.example # Mẫu cấu hình riêng cho máy cá nhân (đã .gitignore)
    └── webapp/
        ├── WEB-INF/
        │   ├── web.xml
        │   └── views/               # Toàn bộ trang JSP (common, customer, admin, error)
        └── assets/                  # CSS, JS và bộ ảnh sản phẩm thật (JPG, dung lượng nhẹ)
```

---

## 2. Chức năng chính

### Khách hàng (`/home`, `/products`, `/cart`, `/checkout`, `/orders`, `/profile`)
- **Trang chủ**: Banner giới thiệu, danh mục sản phẩm và sản phẩm nổi bật.
- **Danh sách & tìm kiếm sản phẩm**: Lọc theo danh mục, tìm kiếm theo tên/SKU/thương hiệu, lọc khoảng giá, sắp xếp (mới nhất, giá tăng/giảm, tên A-Z) và phân trang.
- **Chi tiết sản phẩm**: Xem ảnh, SKU, thương hiệu, tồn kho thực tế, chọn số lượng, thêm vào giỏ hoặc mua ngay, sản phẩm cùng danh mục.
- **Tài khoản**: Đăng ký, đăng nhập (mật khẩu lưu dạng plain text để thuận tiện kiểm thử bài tập), đăng xuất, cập nhật hồ sơ cá nhân, đổi mật khẩu.
- **Giỏ hàng & Đặt hàng**: Lưu giỏ hàng trên `HttpSession`, kiểm tra tồn kho khi thêm/đặt hàng, lưu đơn hàng & trừ tồn kho (hỗ trợ COD và Chuyển khoản).
- **Lịch sử đơn hàng**: Theo dõi chi tiết & trạng thái đơn (`Chờ xác nhận` / `Hoàn thành` / `Đã hủy`); tự hủy đơn khi đang *Chờ xác nhận* (hoàn lại tồn kho).

### Quản trị viên (`/admin/*` — bảo vệ bằng `AdminAuthFilter`)
- **Dashboard (`/admin/dashboard`)**: Doanh thu đơn hoàn thành, tổng đơn & đơn chờ xử lý, tổng sản phẩm, cảnh báo sản phẩm sắp hết hàng, đơn hàng mới nhất.
- **Quản lý danh mục (`/admin/categories`)**: Thêm, sửa, xóa danh mục (chặn xóa nếu còn sản phẩm thuộc danh mục).
- **Quản lý sản phẩm (`/admin/products`)**: Tìm kiếm, lọc, phân trang, thêm/sửa/xóa sản phẩm (chặn xóa nếu sản phẩm đã có trong đơn hàng), hỗ trợ **upload ảnh sản phẩm** trực tiếp (`@MultipartConfig`).
- **Quản lý đơn hàng (`/admin/orders`)**: Lọc theo 3 trạng thái (`Chờ xác nhận`, `Hoàn thành`, `Đã hủy`), tìm kiếm, xem chi tiết, duyệt hoàn thành hoặc hủy đơn (tự hoàn tồn kho).
- **Quản lý tài khoản (`/admin/users`)**: Tìm kiếm, đổi vai trò (`CUSTOMER`/`ADMIN`), khóa/mở khóa tài khoản (chặn tự khóa chính mình).

---

## 3. Tài khoản demo có sẵn (trong `database/schema.sql`)

| Vai trò | Tên đăng nhập | Mật khẩu |
| :--- | :--- | :--- |
| **Quản trị viên (Admin)** | `admin` | `admin123` |
| **Khách hàng** | `khachhang` | `123456` |
| **Khách hàng** | `nguyenvana` | `123456` |

---

## 4. Hướng dẫn cài đặt & chạy local (cho các thành viên nhóm)

### Yêu cầu môi trường
- **JDK**: Java 8 trở lên (khuyến nghị JDK 8 / 11 / 17 / 21 / 24; Maven tự biên dịch ra bytecode Java 8).
- **Apache Maven**: 3.8+ (`mvn -version`).
- **Web Server**: **Apache Tomcat 8.5** hoặc **Apache Tomcat 9** (bắt buộc bản hỗ trợ `javax.servlet.*`, **không** dùng Tomcat 10/11 vì Tomcat 10+ đổi sang `jakarta.servlet.*`).
  > **Lưu ý quan trọng khi dùng Tomcat 8.5 đi kèm XAMPP:**
  > Tomcat 8.5 dùng trình biên dịch JSP cũ (`ecj-4.6.3`) nên chỉ chạy ổn định với **JRE/JDK 8** (hoặc JDK 11). Nếu máy bạn đặt `JAVA_HOME` là JDK 17/21/24:
  > - Hoặc đặt `JRE_HOME=C:\Program Files\Java\jre1.8.0_xxx` khi chạy Tomcat 8.5 XAMPP (script `scripts/deploy-xampp-tomcat.ps1` đã tự hỗ trợ việc này),
  > - Hoặc cài **Apache Tomcat 9.0.x** (chạy tốt trên cả JDK 17/21/24).
- **Cơ sở dữ liệu**: MySQL / MariaDB (XAMPP, cổng `3306`).

### Bước 1: Tạo cơ sở dữ liệu
1. Mở **XAMPP Control Panel** và bấm **Start** ở dòng **MySQL** (và **Apache** nếu dùng phpMyAdmin).
2. Mở trình duyệt vào `http://localhost/phpmyadmin` -> chọn tab **Import** -> chọn file `database/schema.sql` -> bấm **Import**.
   *(Hoặc chạy bằng dòng lệnh: `mysql -u root < database/schema.sql`)*

Nếu đã có database từ phiên bản trước, chọn schema `van_phong_pham` và chạy `database/admin_management.sql` để thêm lịch sử kho và lý do hủy đơn vào dữ liệu hiện có. Có thể chạy lại file nâng cấp. File `schema.sql` dùng để khởi tạo mới và sẽ xóa database cũ nếu import lại.

Để nâng cấp phần ảnh danh mục trên database hiện có, sao lưu dữ liệu rồi chạy `database/category_images.sql` trước khi triển khai WAR. Trong **Quản trị → Danh mục**, chọn ảnh JPG hoặc PNG (tối đa 5 MB) khi tạo hoặc sửa. Để trống ô ảnh để giữ ảnh cũ, hoặc chọn **Gỡ ảnh hiện tại** để về ảnh mặc định. Khi triển khai lâu dài, cấu hình `-Dvpp.upload.dir` trỏ tới thư mục lưu trữ bên ngoài `target` và sao lưu thư mục này cùng database.

### Bước 2: Cấu hình kết nối CSDL (nếu máy bạn khác mật khẩu XAMPP mặc định)
- Mặc định file `src/main/resources/db.properties` kết nối tới `localhost:3306`, database `van_phong_pham`, user `root`, mật khẩu rỗng.
- Nếu máy bạn có đặt mật khẩu MySQL khác:
  1. Copy `src/main/resources/db.local.properties.example` thành `src/main/resources/db.local.properties`.
  2. Điền thông tin MySQL của máy bạn vào `db.local.properties`.
  3. File này đã nằm trong `.gitignore`, nên **không bao giờ gây xung đột Git** với các thành viên khác.

### Bước 3: Build file `.war` và chạy trên Tomcat

#### Cách A: Dùng script PowerShell nhanh cho XAMPP Tomcat (Windows)
```powershell
.\scripts\deploy-xampp-tomcat.ps1
```
Sau đó mở trình duyệt tại: `http://localhost:8080/van-phong-pham/`

#### Cách B: Thủ công bằng Maven + Tomcat 8.5 / 9
```bash
mvn clean package
```
Copy file `target/van-phong-pham.war` vào thư mục `<TOMCAT_HOME>/webapps/`, khởi động Tomcat, và truy cập:
- Trang khách hàng: `http://localhost:8080/van-phong-pham/`
- Trang quản trị: `http://localhost:8080/van-phong-pham/admin/dashboard`

#### Cách C: Chạy trực tiếp trên IntelliJ IDEA / Eclipse
- **IntelliJ IDEA**: `File -> Open` chọn file `pom.xml` -> cấu hình Run Configuration kiểu **Tomcat Server (Local)** trỏ tới Tomcat 8.5/9 -> tab Deployment chọn artifact `van-phong-pham:war exploded` với Application context `/van-phong-pham`.
- **Eclipse**: `File -> Import -> Existing Maven Projects` -> chọn thư mục `van-phong-pham` -> chuột phải dự án -> `Run As -> Run on Server` (chọn Tomcat 8.5/9).

---

## 5. Quy trình làm việc nhóm với Git & GitHub

### Đẩy dự án lần đầu lên GitHub
```bash
git remote add origin https://github.com/<ten-tai-khoan>/<ten-repo>.git
git push -u origin main
```

### Quy ước cho các thành viên khi kéo code và phát triển tính năng
1. Kéo code mới nhất về trước khi làm:
   ```bash
   git checkout main
   git pull origin main
   ```
2. Tạo nhánh riêng cho mỗi tính năng (ví dụ `feature/voucher`, `feature/product-review`):
   ```bash
   git checkout -b feature/ten-tinh-nang
   ```
3. Commit gọn gàng, chạy `mvn clean package` kiểm tra không lỗi biên dịch rồi đẩy nhánh lên GitHub và tạo **Pull Request** để nhóm review trước khi merge vào `main`:
   ```bash
   git add .
   git commit -m "feat: mo ta ngan gon tinh nang"
   git push -u origin feature/ten-tinh-nang
   ```
4. **Không** commit các thư mục/file sau (đã chặn sẵn trong `.gitignore`): `target/`, `.idea/`, `.settings/`, `.vscode/`, `*.war`, `src/main/resources/db.local.properties`.

## Bài viết, thông tin cửa hàng và liên hệ

- Tạo mới database bằng database/schema.sql. File này đặt lại database và chứa toàn bộ cấu trúc, dữ liệu mẫu.
- Với database hiện có, chọn van_phong_pham, chạy database/admin_management.sql, database/category_images.sql, rồi database/content_support.sql. Các script có thể chạy lại.
- Thông tin liên hệ dùng chung nằm trong src/main/resources/store.properties.
- Trang khách gồm /about, /shopping-guide, /shipping-returns, /faq, /blogs, /contact. /buy-now dẫn tới danh sách sản phẩm.
- Admin quản lý bài viết tại /admin/posts và xử lý liên hệ tại /admin/contacts.
- Bài viết hỗ trợ văn bản nhiều đoạn và ảnh bìa JPG/PNG tối đa 5 MB. Chọn trạng thái Nháp để ẩn bài. Ba bài viết mẫu được thêm khi khởi tạo hoặc nâng cấp.
- Trang chi tiết có ảnh bìa ngang, tác giả/ngày đăng và cột nội dung riêng. Trong nội dung, viết mỗi đoạn trên một dòng; dùng `## ` ở đầu dòng cho tiêu đề mục. Nội dung luôn được hiển thị dưới dạng văn bản an toàn.
- Ba bài mẫu đã được viết mở rộng và có ảnh bìa minh họa tạo bằng AI, lưu tại `src/main/webapp/assets/images/blog/`. Bản khởi tạo đầy đủ nằm trong `database/schema.sql`. Với database đã có ba bài cũ, chạy `database/sample_articles.sql` để cập nhật phần mô tả, nội dung và ảnh của đúng ba slug mẫu, giữ ngày đăng và trạng thái; sao lưu bài mẫu đã tự chỉnh trước khi chạy.
- Gửi liên hệ được lưu trong MySQL, có mã yêu cầu và giới hạn một yêu cầu mới mỗi 30 giây trong một phiên trình duyệt. Admin lưu ghi chú nội bộ và trạng thái xử lý.
- Checkout dùng mã yêu cầu duy nhất để chống tạo đơn trùng khi gửi lại biểu mẫu.
