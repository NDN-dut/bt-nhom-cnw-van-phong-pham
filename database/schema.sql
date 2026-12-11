-- ============================================================================
-- DATABASE: Website Kinh Doanh Van Phong Pham
-- Tuong thich: MySQL 5.7+ / MySQL 8.x / MariaDB 10.4+ (XAMPP)
-- Ma hoa: UTF-8 (utf8mb4) ho tro day du tieng Viet co dau
-- Ban khoi tao day du: admin_management.sql, category_images.sql va content_support.sql.
-- Gom bai viet, lien he va ma chong dat don trung.
-- Bao gom anh danh muc, ly do huy don va lich su thay doi ton kho.
-- Chi can chay file nay khi tao moi database, cac bang va du lieu mau.
-- CANH BAO: Chay lai file se xoa toan bo database van_phong_pham hien co.
-- ============================================================================

DROP DATABASE IF EXISTS van_phong_pham;
CREATE DATABASE van_phong_pham
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE van_phong_pham;

-- ============================================================================
-- 1. Bang nguoi dung (Khach hang & Quan tri vien)
-- ============================================================================
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(100) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    phone VARCHAR(20) DEFAULT '',
    address VARCHAR(255) DEFAULT '',
    role ENUM('CUSTOMER', 'ADMIN') NOT NULL DEFAULT 'CUSTOMER',
    active TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 2. Bang danh muc san pham
-- ============================================================================
CREATE TABLE categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    slug VARCHAR(120) NOT NULL UNIQUE,
    description VARCHAR(255) DEFAULT '',
    image_path VARCHAR(255) NULL,
    display_order INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 3. Bang san pham van phong pham
-- ============================================================================
CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT NOT NULL,
    sku VARCHAR(40) NOT NULL UNIQUE,
    name VARCHAR(180) NOT NULL,
    brand VARCHAR(80) DEFAULT '',
    unit VARCHAR(40) NOT NULL DEFAULT 'Cái',
    price DECIMAL(12, 0) NOT NULL,
    stock INT NOT NULL DEFAULT 0,
    image_url VARCHAR(255) DEFAULT 'assets/images/products/default-stationery.svg',
    short_description VARCHAR(255) DEFAULT '',
    description TEXT,
    featured TINYINT(1) NOT NULL DEFAULT 0,
    active TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_products_category FOREIGN KEY (category_id)
        REFERENCES categories(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_products_category (category_id),
    INDEX idx_products_active_featured (active, featured)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 4. Bang don hang
-- ============================================================================
CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_code VARCHAR(30) NOT NULL UNIQUE,
    user_id INT NOT NULL,
    receiver_name VARCHAR(100) NOT NULL,
    receiver_phone VARCHAR(20) NOT NULL,
    shipping_address VARCHAR(255) NOT NULL,
    payment_method ENUM('COD', 'BANK_TRANSFER') NOT NULL DEFAULT 'COD',
    note VARCHAR(500) DEFAULT '',
    total_amount DECIMAL(14, 0) NOT NULL,
    status ENUM('PENDING', 'COMPLETED', 'CANCELLED') NOT NULL DEFAULT 'PENDING',
    cancellation_reason VARCHAR(255) NULL,
    checkout_request_id CHAR(36) NULL,
    UNIQUE KEY uq_orders_checkout_request (checkout_request_id),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_orders_user FOREIGN KEY (user_id)
        REFERENCES users(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_orders_user (user_id),
    INDEX idx_orders_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 5. Bang chi tiet don hang (luu snapshot ten & gia tai thoi diem mua)
-- ============================================================================
CREATE TABLE order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    product_name VARCHAR(180) NOT NULL,
    unit_price DECIMAL(12, 0) NOT NULL,
    quantity INT NOT NULL,
    line_total DECIMAL(14, 0) NOT NULL,
    CONSTRAINT fk_order_items_order FOREIGN KEY (order_id)
        REFERENCES orders(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_order_items_product FOREIGN KEY (product_id)
        REFERENCES products(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_order_items_order (order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- 6. Lich su ton kho (nhap kho, dieu chinh, dat hang va hoan kho khi huy don)
-- Luu ten/SKU de tra cuu sau khi san pham duoc doi ten hoac xoa.
-- request_id ngan ghi nhan trung khi gui lai bieu mau dieu chinh kho.
-- ============================================================================
CREATE TABLE IF NOT EXISTS stock_movements (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NULL,
    product_sku VARCHAR(40) NOT NULL,
    product_name VARCHAR(180) NOT NULL,
    actor_id INT NOT NULL,
    stock_before INT NOT NULL,
    stock_after INT NOT NULL,
    reason VARCHAR(255) NOT NULL,
    request_id CHAR(36) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_stock_movement_request (request_id),
    INDEX idx_stock_movements_product (product_id, id),
    CONSTRAINT fk_stock_movements_product FOREIGN KEY (product_id)
        REFERENCES products(id) ON DELETE SET NULL,
    CONSTRAINT fk_stock_movements_actor FOREIGN KEY (actor_id) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bai viet va yeu cau lien he
CREATE TABLE IF NOT EXISTS posts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(180) NOT NULL,
    slug VARCHAR(200) NOT NULL UNIQUE,
    summary VARCHAR(500) NOT NULL,
    content MEDIUMTEXT NOT NULL,
    cover_image VARCHAR(255) NOT NULL,
    author_id INT NOT NULL,
    status ENUM('DRAFT', 'PUBLISHED') NOT NULL DEFAULT 'DRAFT',
    published_at DATETIME NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_posts_public (status, published_at, id),
    CONSTRAINT fk_posts_author FOREIGN KEY (author_id) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS contact_requests (
    id INT AUTO_INCREMENT PRIMARY KEY,
    request_code VARCHAR(40) NOT NULL UNIQUE,
    request_id CHAR(36) NOT NULL UNIQUE,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL,
    phone VARCHAR(20) NOT NULL DEFAULT '',
    subject VARCHAR(180) NOT NULL,
    message TEXT NOT NULL,
    status ENUM('NEW', 'PROCESSING', 'RESOLVED') NOT NULL DEFAULT 'NEW',
    admin_note TEXT NULL,
    handled_by INT NULL,
    resolved_at DATETIME NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_contact_status (status, created_at),
    CONSTRAINT fk_contact_handler FOREIGN KEY (handled_by) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- DU LIEU MAU (SEED DATA)
-- Tai khoan mac dinh:
--   Admin     : admin / admin123
--   Khach hang: khachhang / 123456
--   Khach hang: nguyenvana / 123456
-- ============================================================================

INSERT INTO users (username, password, full_name, email, phone, address, role, active) VALUES
('admin', 'admin123', 'Quản Trị Viên', 'admin@vanphongpham.local', '0905123456', '54 Nguyễn Lương Bằng, Liên Chiểu, Đà Nẵng', 'ADMIN', 1),
('khachhang', '123456', 'Trần Minh Thư', 'minhthu@gmail.com', '0912345678', '128 Điện Biên Phủ, Thanh Khê, Đà Nẵng', 'CUSTOMER', 1),
('nguyenvana', '123456', 'Nguyễn Văn An', 'nguyenvana@gmail.com', '0987654321', '45 Lê Duẩn, Hải Châu, Đà Nẵng', 'CUSTOMER', 1);

INSERT INTO categories (id, name, slug, description, display_order, image_path) VALUES
(1, 'Bút viết', 'but-viet', 'Bút bi, bút gel, bút máy, bút chì và bút dạ quang chất lượng cao', 1, 'assets/images/products/but-gel-deli.jpg'),
(2, 'Sổ tay & Vở viết', 'so-tay-vo-viet', 'Sổ bìa da, vở kẻ ngang, sổ lò xo và giấy ghi chú học tập - văn phòng', 2, 'assets/images/categories/so-tay-vo-viet.jpg'),
(3, 'Giấy in & Giấy photo', 'giay-in-giay-photo', 'Giấy A4, A3 định lượng chuẩn cho máy in văn phòng và in ấn tài liệu', 3, 'assets/images/categories/giay-in-giay-photo.jpg'),
(4, 'Lưu trữ hồ sơ', 'luu-tru-ho-so', 'Bìa còng, bìa lá, bìa trình ký, kẹp hồ sơ và hộp đựng chứng từ', 4, 'assets/images/products/bia-cong-a4.jpg'),
(5, 'Dụng cụ văn phòng', 'dung-cu-van-phong', 'Bấm kim, kéo, kẹp giấy, băng keo và phụ kiện bàn làm việc', 5, 'assets/images/categories/dung-cu-van-phong.jpg'),
(6, 'Học tập & Thiết bị', 'hoc-tap-thiet-bi', 'Máy tính bỏ túi, thước kẻ, hộp bút, bảng trắng và dụng cụ kỹ thuật', 6, 'assets/images/products/may-tinh-casio.jpg');

INSERT INTO products (category_id, sku, name, brand, unit, price, stock, image_url, short_description, description, featured, active) VALUES
(1, 'BV-TL027', 'Hộp 20 Bút Bi Thiên Long TL-027 Mực Xanh', 'Thiên Long', 'Hộp', 95000, 65, 'assets/images/products/but-bi-thien-long.jpg',
 'Đầu bi 0.5mm viết êm trơn, mực khô nhanh không lem, tiết kiệm cho văn phòng.',
 'Hộp 20 cây bút bi Thiên Long TL-027 chính hãng với đầu bi 0.5mm sản xuất tại Thụy Sĩ. Mực ra đều, sắc nét, phù hợp ghi chép hằng ngày tại văn phòng và trường học. Thiết kế thân nhựa trong suốt dễ quan sát lượng mực.', 1, 1),

(1, 'BV-GEL05', 'Bộ 6 Bút Gel Mực Đen Deli S08 Ngòi 0.5mm', 'Deli', 'Bộ', 48000, 42, 'assets/images/products/but-gel-deli.jpg',
 'Bút gel mực đậm nét, đệm tay êm ái, chống mỏi khi viết lâu.',
 'Bộ 6 cây bút gel Deli S08 thiết kế tối giản hiện đại, đệm cao su mềm chống trượt. Mực gel khô nhanh, không thấm qua mặt sau giấy, lý tưởng cho ghi chú và ký tài liệu.', 1, 1),

(1, 'BV-HL04', 'Bộ 4 Bút Dạ Quang Pastel Thiên Long HL-09', 'Thiên Long', 'Bộ', 42000, 38, 'assets/images/products/but-da-quang.jpg',
 'Tông màu pastel dịu mắt giúp đánh dấu nội dung nổi bật mà không chói.',
 'Gồm 4 màu pastel nhẹ nhàng (vàng kem, xanh mint, hồng phấn, tím lavender). Đầu bút vát 2 kích cỡ nét 1mm - 4mm, mực an toàn không mùi, không làm nhòe mực in.', 0, 1),

(1, 'BV-MAY01', 'Bút Máy Luyện Chữ Cao Cấp Hồng Hà Nét Thanh Đậm', 'Hồng Hà', 'Cây', 115000, 8, 'assets/images/products/but-may-cao-cap.jpg',
 'Thân kim loại sơn tĩnh điện sang trọng, ngòi thép không gỉ viết thanh đậm mượt.',
 'Bút máy Hồng Hà thiết kế thanh lịch kèm ống bơm mực tiện dụng, cho nét chữ thanh đậm rõ ràng. Thích hợp làm quà tặng, ký kết hoặc luyện chữ đẹp.', 0, 1),

(2, 'ST-DA01', 'Sổ Tay Bìa Da Cao Cấp A5 200 Trang Khâu Chỉ', 'Klong', 'Cuốn', 135000, 30, 'assets/images/products/so-tay-bia-da.jpg',
 'Giấy kem 100gsm chống lóa, bìa da PU mềm có dây đánh dấu trang.',
 'Sổ tay A5 200 trang giấy định lượng 100gsm dày dặn, không lem mực bút gel hay bút máy. Bìa da PU vân mịn sang trọng, có dây cài gọn gàng phù hợp họp hành và lập kế hoạch.', 1, 1),

(2, 'ST-VO05', 'Lốc 5 Cuốn Vở Kẻ Ngang Campus 120 Trang', 'Campus', 'Lốc', 68000, 85, 'assets/images/products/vo-ke-ngang-campus.jpg',
 'Giấy trắng tự nhiên 70gsm, gáy dán keo bền chắc dễ mở phẳng 180 độ.',
 'Lốc 5 cuốn vở kẻ ngang Campus kích thước B5, mỗi cuốn 120 trang. Đường kẻ chấm thông minh hỗ trợ trình bày bảng biểu và sơ đồ học tập gọn gàng.', 1, 1),

(2, 'ST-NOTE', 'Tập Giấy Ghi Chú Sticky Note 5 Màu 400 Tờ', 'Pronoti', 'Xấp', 32000, 110, 'assets/images/products/giay-note-mau.jpg',
 'Keo dính chắc nhưng bóc ra không để lại vết, 5 màu phân loại công việc.',
 'Kích thước 76x76mm tiêu chuẩn, gồm 5 màu nổi bật giúp phân chia đầu việc nhanh chóng. Phù hợp dán màn hình, bảng kế hoạch, sách vở và hồ sơ.', 0, 1),

(3, 'GI-DA80', 'Ram Giấy In A4 Double A 80gsm (500 Tờ)', 'Double A', 'Ram', 89000, 120, 'assets/images/products/giay-in-a4.jpg',
 'Độ trắng sáng cao, bề mặt siêu mịn giúp chống kẹt giấy máy in hai mặt.',
 'Giấy photo A4 Double A định lượng 80gsm (500 tờ/ram) được ưa chuộng hàng đầu tại các doanh nghiệp. In hai mặt sắc nét, không bụi giấy, bảo vệ tuổi thọ trống máy in.', 1, 1),

(3, 'GI-PO70', 'Ram Giấy Photo A4 PaperOne 70gsm (500 Tờ)', 'PaperOne', 'Ram', 76000, 95, 'assets/images/products/giay-photo-a4.jpg',
 'Công nghệ ProDigi HD cho bản in màu và văn bản rõ nét, tiết kiệm chi phí.',
 'Giấy A4 PaperOne 70gsm đạt chứng nhận bảo vệ rừng bền vững PEFC. Thích hợp in ấn tài liệu nội bộ, giáo trình và bài tập số lượng lớn.', 0, 1),

(4, 'LT-BC07', 'Bìa Còng Bật KingJim A4 Gáy 7cm Bọc Simili', 'KingJim', 'Cái', 62000, 48, 'assets/images/products/bia-cong-a4.jpg',
 'Khóa còng thép mạ niken chịu lực, sức chứa lên đến 500 tờ A4.',
 'Bìa còng bật khổ A4 gáy 7cm có nhãn gáy tháo rời dễ phân loại chứng từ theo tháng/quý. Bọc simili bền đẹp chống ẩm nhẹ, lỗ xỏ ngón kim loại thuận tiện rút trên kệ.', 1, 1),

(4, 'LT-BL60', 'Bìa Lá Clear Book Plus 60 Lá Khổ A4', 'Plus', 'Cuốn', 58000, 34, 'assets/images/products/bia-la-clearbook.jpg',
 '60 túi lá PP trong suốt chống dính mực, lưu trữ hồ sơ gọn đẹp.',
 'Bìa trình bày 60 lá Plus làm từ nhựa PP dẻo bền, không ố vàng. Lý tưởng để lưu giữ hợp đồng, bản thiết kế, hồ sơ năng lực và tài liệu học tập.', 0, 1),

(5, 'DC-BK10', 'Bộ Bấm Kim Số 10 Deli E0222 Kèm 1000 Kim', 'Deli', 'Bộ', 45000, 52, 'assets/images/products/bam-kim-deli.jpg',
 'Thân thép bền bỉ, trợ lực bấm nhẹ tay, dập tối đa 15 tờ giấy A4.',
 'Bộ sản phẩm gồm 1 máy bấm kim số 10 kèm 1 hộp 1000 kim bấm tiêu chuẩn. Có thanh gỡ kim tích hợp ở đuôi máy, thiết kế nhỏ gọn vừa lòng bàn tay.', 1, 1),

(5, 'DC-KEO', 'Kéo Văn Phòng Thép Không Gỉ Deli 18cm', 'Deli', 'Cây', 36000, 60, 'assets/images/products/keo-van-phong.jpg',
 'Lưỡi thép sắc bén chống gỉ sét, tay cầm bọc nhựa mềm êm tay.',
 'Kéo văn phòng chiều dài 18cm cắt mượt giấy, bìa mỏng và băng keo. Tay cầm công thái học phù hợp cho cả tay trái và tay phải.', 0, 1),

(5, 'DC-KEP', 'Hộp Kẹp Bướm Đen 32mm (12 Cái) & Kẹp Giấy', 'Thiên Long', 'Hộp', 28000, 7, 'assets/images/products/kep-buom-van-phong.jpg',
 'Thép đàn hồi sơn tĩnh điện chống gỉ, kẹp chắc tập tài liệu dày.',
 'Hộp 12 kẹp bướm cỡ trung 32mm giữ chặt tới 120 tờ giấy A4 mà không làm rách mép giấy. Phù hợp phân loại hồ sơ bàn làm việc.', 0, 1),

(6, 'HT-FX580', 'Máy Tính Khoa Học Casio FX-580VN X Chính Hãng', 'Casio', 'Chiếc', 680000, 18, 'assets/images/products/may-tinh-casio.jpg',
 '521 tính năng, màn hình LCD độ phân giải cao, hỗ trợ tiếng Việt, được phép mang vào phòng thi.',
 'Casio FX-580VN X tốc độ xử lý nhanh gấp 4 lần thế hệ cũ, giải phương trình bậc 4, ma trận 4x4, thống kê và bảng tính chuyên sâu. Bảo hành chính hãng kèm nắp trượt bảo vệ.', 1, 1),

(6, 'HT-HB01', 'Hộp Bút Vải Canvas Đa Ngăn Phong Cách Tối Giản', 'Deli', 'Cái', 75000, 26, 'assets/images/products/hop-but-canvas.jpg',
 'Chất vải canvas chống thấm nhẹ, 3 ngăn rộng đựng được 30+ cây bút và máy tính.',
 'Hộp bút vải canvas khóa kéo mượt, đường may chắc chắn. Thiết kế ngăn lưới bên trong giúp sắp xếp gọn bút, tẩy, thước kẻ và USB.', 0, 1);

-- ============================================================================
-- DON HANG MAU (DE TEST LICH SU DON HANG & DASHBOARD ADMIN)
-- ============================================================================
INSERT INTO orders (id, order_code, user_id, receiver_name, receiver_phone, shipping_address, payment_method, note, total_amount, status, created_at) VALUES
(1, 'VPP20261205-001', 2, 'Trần Minh Thư', '0912345678', '128 Điện Biên Phủ, Thanh Khê, Đà Nẵng', 'COD', 'Giao giờ hành chính giúp mình nhé', 319000, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 5 DAY)),
(2, 'VPP20261208-002', 3, 'Nguyễn Văn An', '0987654321', '45 Lê Duẩn, Hải Châu, Đà Nẵng', 'BANK_TRANSFER', 'Xuất hóa đơn bán lẻ kèm gói hàng', 775000, 'PENDING', DATE_SUB(NOW(), INTERVAL 2 DAY)),
(3, 'VPP20261210-003', 2, 'Trần Minh Thư', '0912345678', '128 Điện Biên Phủ, Thanh Khê, Đà Nẵng', 'COD', 'Gọi điện trước khi giao 15 phút', 213000, 'PENDING', DATE_SUB(NOW(), INTERVAL 3 HOUR));

INSERT INTO order_items (order_id, product_id, product_name, unit_price, quantity, line_total) VALUES
(1, 1, 'Hộp 20 Bút Bi Thiên Long TL-027 Mực Xanh', 95000, 1, 95000),
(1, 5, 'Sổ Tay Bìa Da Cao Cấp A5 200 Trang Khâu Chỉ', 135000, 1, 135000),
(1, 8, 'Ram Giấy In A4 Double A 80gsm (500 Tờ)', 89000, 1, 89000),
(2, 15, 'Máy Tính Khoa Học Casio FX-580VN X Chính Hãng', 680000, 1, 680000),
(2, 1, 'Hộp 20 Bút Bi Thiên Long TL-027 Mực Xanh', 95000, 1, 95000),
(3, 6, 'Lốc 5 Cuốn Vở Kẻ Ngang Campus 120 Trang', 68000, 2, 136000),
(3, 12, 'Bộ Bấm Kim Số 10 Deli E0222 Kèm 1000 Kim', 45000, 1, 45000),
(3, 7, 'Tập Giấy Ghi Chú Sticky Note 5 Màu 400 Tờ', 32000, 1, 32000);


-- Bai viet mau cho phan chia se kinh nghiem
-- Noi dung van ban: moi doan mot dong, ## o dau dong la tieu de muc.

INSERT INTO posts (title,slug,summary,content,cover_image,author_id,status,published_at)
SELECT 'Chọn bút cho việc ghi chép hằng ngày','chon-but-ghi-chep','Một cây bút phù hợp giúp việc ghi bài, ghi chú cuộc họp hay viết nhật ký trở nên thoải mái hơn. Hãy bắt đầu từ loại giấy, cách cầm bút và công việc bạn thực sự làm mỗi ngày.','Bạn đã bao giờ mua một cây bút vì nét viết thử rất đẹp, nhưng khi về nhà lại thấy mực lem trên cuốn sổ quen thuộc? Bút và giấy cần hợp nhau. Trước khi chọn theo màu sắc hay kiểu dáng, hãy nghĩ đến trang giấy bạn sẽ viết và lượng ghi chép trong một ngày.

## 1. Bắt đầu từ giấy và mục đích sử dụng

Nếu bạn thường ghi bài nhanh trên vở học sinh, điều cần quan tâm là nét chữ rõ và mực không dễ bị quệt khi lật trang. Với sổ ghi chép công việc, bạn có thể muốn nét mực đều, dễ đọc lại sau một cuộc họp. Còn khi viết thiệp hoặc trang trí sổ, độ đậm và màu sắc thường được ưu tiên hơn tốc độ viết.

Khi có thể, hãy thử bút trên chính loại giấy đang dùng. Viết một dòng chữ, chờ một chút rồi lật sang mặt sau để kiểm tra độ hằn, thấm mực và khả năng đọc được của hai mặt. Đừng chỉ nhìn vào tờ giấy thử ở cửa hàng vì chất giấy có thể khác cuốn vở của bạn.

## 2. Hiểu sự khác nhau giữa bút bi và bút gel

Bút bi thường phù hợp với ghi chép thường ngày và các tình huống cần mang theo một cây bút đơn giản. Bút gel có thể cho cảm giác viết trơn và màu mực rõ hơn, nhưng thời gian khô còn tùy loại mực và bề mặt giấy. Không phải mọi cây bút gel đều khô nhanh như nhau.

Nếu bạn viết tay trái hoặc hay đặt bàn tay lên dòng chữ vừa viết, hãy chú ý đến độ lem khi thử. Viết vài dòng theo tốc độ bình thường, thay vì cố viết thật chậm để nét đẹp hơn. Bạn cũng nên kiểm tra yêu cầu màu mực khi dùng bút để điền biểu mẫu hoặc làm bài trên lớp.

## 3. Chọn độ lớn ngòi theo nét chữ

Ngòi 0,5 mm và 0,7 mm là hai lựa chọn quen thuộc, nhưng cảm giác nét thực tế vẫn có thể khác nhau giữa các dòng bút. Nếu chữ nhỏ hoặc phải ghi nhiều thông tin trong ô hẹp, bạn có thể thử nét mảnh trước. Nếu thích chữ đậm, rõ khi xem lại, hãy so sánh thêm một cây có nét lớn hơn.

Một cách thử đơn giản là viết tiêu đề, một đoạn ngắn và vài con số trên cùng trang giấy. Quan sát xem các nét có dính vào nhau không và liệu bạn có cần ấn tay mạnh để mực ra đều. Chọn cây giúp bạn giữ được tốc độ viết quen thuộc.

## 4. Đừng bỏ qua phần cầm và trọng lượng

Một cây bút đẹp chưa chắc đã hợp với thói quen cầm của bạn. Hãy thử cầm ở vị trí bạn thường đặt ngón tay, mở nắp hoặc bấm ngòi vài lần. Phần tì tay có quá trơn không? Thân bút có quá to khiến bạn phải điều chỉnh cách cầm liên tục không?

Nếu thường ghi chép dài, nên thử viết cả một đoạn thay vì chỉ ký tên. Bạn không cần chọn loại đắt nhất; điều đáng quan tâm là cảm giác cầm ổn định, dễ điều khiển và thuận tiện khi mang theo trong hộp bút.

## 5. Sắp xếp một bộ bút vừa đủ dùng

Với nhu cầu học tập hằng ngày, bạn có thể bắt đầu bằng một màu mực chính, một cây dự phòng và một màu khác để đánh dấu. Chẳng hạn, dùng xanh hoặc đen để ghi nội dung, đỏ cho lưu ý, bút nhớ dòng cho ý cần xem lại. Số lượng cụ thể nên theo yêu cầu của môn học và cách ghi chép của bạn.

Trước khi mua cả hộp, hãy dùng thử một cây trong vài buổi. Nếu thấy phù hợp, kiểm tra thêm loại ruột thay thế và đơn vị bán: một cây, một vỉ hay một hộp. Việc này giúp tránh đặt nhầm số lượng và giữ được loại bút bạn đã quen dùng.

## 6. Kiểm tra nhanh trước khi quyết định

Hãy tự hỏi: bút có viết tốt trên vở của mình không, mực có bị lem khi ghi nhanh không, phần cầm có vừa tay không và có dễ bổ sung khi hết mực không? Nếu trả lời được những câu này, bạn đã có cơ sở để chọn bút sát với nhu cầu hơn.

Một bộ đồ dùng hữu ích thường bắt đầu từ vài món dùng tốt mỗi ngày. Hãy chọn một cây bút bạn muốn cầm lên để viết, giữ nắp hoặc thu ngòi sau khi dùng và cất gọn vào hộp để sẵn sàng cho buổi học tiếp theo.','assets/images/blog/chon-but-ghi-chep.png',u.id,'PUBLISHED',CURRENT_TIMESTAMP
FROM users u WHERE u.role='ADMIN' AND u.active=1
AND NOT EXISTS (SELECT 1 FROM posts WHERE slug='chon-but-ghi-chep') ORDER BY u.id LIMIT 1;

INSERT INTO posts (title,slug,summary,content,cover_image,author_id,status,published_at)
SELECT 'Sắp xếp bàn học để dễ tập trung','sap-xep-ban-hoc','Bạn không cần một chiếc bàn thật lớn hay mua thêm nhiều đồ để có góc học tập gọn gàng. Bắt đầu bằng cách dành chỗ cho việc đang làm và sắp đồ dùng theo tần suất sử dụng.','Một chồng giấy chưa phân loại, vài cây bút nằm rải rác và cuốn vở đang cần lại ở dưới cùng: đó là tình huống khá quen thuộc trước giờ học. Sắp xếp bàn học không nhất thiết là trang trí lại toàn bộ căn phòng. Mục tiêu thực tế hơn là tìm được đồ nhanh và có đủ chỗ để bắt đầu công việc.

## 1. Dọn bàn theo từng nhóm đồ

Trước tiên, lấy các vật dụng ra khỏi khu vực chính và chia thành những nhóm nhỏ: sách vở đang dùng, giấy cần xử lý, bút và dụng cụ, đồ ít dùng, đồ không còn cần giữ. Bạn có thể làm từng nửa mặt bàn nếu không có nhiều chỗ để bày mọi thứ ra cùng lúc.

Hãy thử bút trước khi cất lại, gom giấy nháp còn sử dụng được và tách riêng tài liệu cần lưu. Với giấy tờ có thông tin cá nhân, nên xử lý phù hợp trước khi bỏ đi. Việc phân loại ngay từ đầu giúp bạn tránh chỉ chuyển một đống đồ từ góc này sang góc khác.

## 2. Giữ một vùng trống để đọc và viết

Khu vực trước mặt nên đủ để mở cuốn vở và đặt tài liệu đang xem. Nếu học với máy tính, thử bố trí sao cho bạn vẫn còn chỗ ghi chú mà không phải di chuyển nhiều đồ mỗi lần đổi việc. Những vật chỉ dùng để trang trí có thể chuyển lên kệ nếu mặt bàn quá chật.

Không có một cách chia bàn áp dụng cho tất cả mọi người. Người thường làm bài trên giấy sẽ cần khoảng trống khác với người chủ yếu đọc tài liệu trên máy. Hãy đặt các món đồ theo một buổi học thực tế của bạn, rồi điều chỉnh sau vài ngày sử dụng.

## 3. Đặt đồ thường dùng trong tầm lấy thuận tiện

Bút ghi chép, thước và giấy ghi chú có thể đặt cùng một khu vực nhỏ. Chỉ để ra ngoài những món bạn thường dùng; phần dự phòng nên cất vào ngăn kéo hoặc hộp riêng. Một chiếc cốc bút vừa đủ thường dễ tìm đồ hơn một hộp lớn chứa lẫn nhiều loại dụng cụ.

Ví dụ, nếu bạn thường bắt đầu bằng việc xem thời khóa biểu rồi ghi bài, hãy đặt sổ kế hoạch gần cuốn vở đang học. Kéo và dao rọc giấy nên có nơi cất riêng phù hợp, đặc biệt khi góc học tập dùng chung với trẻ nhỏ. Đồ dùng cần lấy ra và trả về thật đơn giản.

## 4. Cho giấy tờ một chỗ cố định

Bạn có thể chuẩn bị ba bìa hồ sơ: việc cần làm, tài liệu đang học và tài liệu cần lưu. Một bài tập mới nhận vào bìa việc cần làm; sau khi hoàn thành, chuyển sang nhóm tương ứng. Ghi tên môn hoặc chủ đề bên ngoài bìa để tìm lại nhanh hơn.

Nếu có nhiều giấy rời, hãy dành vài phút cuối tuần để sắp theo môn học hoặc ngày tháng. Không cần mua một hệ thống lưu trữ phức tạp ngay từ đầu. Một vài bìa hồ sơ có nhãn rõ ràng đã đủ cho nhiều nhu cầu học tập thông thường.

## 5. Chú ý ánh sáng và những thứ dễ gây phân tán

Khi bố trí lại bàn, hãy thử ngồi vào đúng vị trí thường học và quan sát trang giấy. Nếu tay hoặc đồ vật che ánh sáng, bạn có thể đổi vị trí đèn. Nếu màn hình hoặc mặt giấy bị phản chiếu khó nhìn, thử điều chỉnh góc đặt bàn, đèn hoặc rèm cửa theo điều kiện phòng.

Dây sạc có thể gom dọc theo mép bàn để tránh vướng vào vở. Điện thoại, nếu chưa cần cho bài học, có thể đặt ở một vị trí khác thay vì ngay cạnh trang đang viết. Với bàn dùng chung, một khay đựng đồ cá nhân sẽ giúp thu dọn dễ hơn khi đổi người sử dụng.

## 6. Kết thúc buổi học bằng một việc nhỏ

Trước khi rời bàn, trả bút vào hộp, gom giấy rời và ghi lại việc cần làm tiếp theo. Bạn có thể để sẵn cuốn vở cho buổi học sau ở một góc, thay vì bày tất cả sách của cả tuần lên bàn. Một nhắc việc rõ ràng giúp lần ngồi vào bàn tiếp theo bớt lúng túng.

Sau khoảng một tuần, hãy xem món nào vẫn liên tục nằm sai chỗ. Nếu luôn để thước bên cạnh vở thay vì trong ngăn kéo, có thể nơi cất ban đầu chưa thuận tiện. Điều chỉnh theo thói quen thực tế sẽ dễ duy trì hơn việc cố giữ một góc bàn chỉ đẹp khi vừa dọn xong.','assets/images/blog/sap-xep-ban-hoc.png',u.id,'PUBLISHED',CURRENT_TIMESTAMP
FROM users u WHERE u.role='ADMIN' AND u.active=1
AND NOT EXISTS (SELECT 1 FROM posts WHERE slug='sap-xep-ban-hoc') ORDER BY u.id LIMIT 1;

INSERT INTO posts (title,slug,summary,content,cover_image,author_id,status,published_at)
SELECT 'Chuẩn bị đồ dùng trước ngày đến lớp','chuan-bi-den-lop','Soạn cặp từ tối hôm trước giúp buổi sáng bớt vội và hạn chế quên đồ. Một danh sách ngắn theo thời khóa biểu sẽ hữu ích hơn việc mang theo mọi thứ bạn có.','Buổi sáng thường có nhiều việc phải làm cùng lúc: ăn sáng, thay đồ, kiểm tra giờ đi học và tìm một món dụng cụ vừa nhớ ra. Chuẩn bị từ tối hôm trước giúp bạn nhận ra sớm cuốn vở sắp hết trang hoặc cây bút đã hết mực. Bạn có thể bắt đầu bằng một thói quen đơn giản, thay vì một danh sách quá dài.

## 1. Xem thời khóa biểu trước khi lấy sách vở

Mở lịch học của ngày hôm sau và lấy đúng sách, vở theo từng môn. Kiểm tra cả thông báo của lớp nếu có thay đổi phòng học, hoạt động nhóm hoặc yêu cầu nộp bài. Những môn cần giấy thực hành hay dụng cụ riêng nên được đánh dấu để tránh bỏ sót.

Chẳng hạn, một ngày có Toán, Ngữ văn và Ngoại ngữ sẽ có bộ tài liệu khác với ngày làm thí nghiệm hoặc thuyết trình. Hãy chuẩn bị dựa trên lịch thực tế của bạn. Nếu dùng tài liệu số, kiểm tra tệp cần thiết đã được lưu ở nơi có thể mở khi đến lớp.

## 2. Kiểm tra hộp bút bằng cách dùng thử

Đừng chỉ nhìn thấy bút nằm trong hộp rồi cho rằng mọi thứ đã sẵn sàng. Viết thử vài nét bằng cây chính và cây dự phòng. Với bút chì bấm, kiểm tra còn ruột; với bút chì gỗ, xem có cần gọt trước không. Thước và tẩy nên còn dùng được, dễ lấy khi cần.

Bạn không nhất thiết mang theo nhiều bút màu nếu buổi học không sử dụng. Một bộ đồ dùng vừa đủ thường dễ kiểm tra và dễ tìm hơn. Nếu có bài kiểm tra, hãy xem hướng dẫn của giáo viên về màu mực, loại máy tính và dụng cụ được phép mang theo.

## 3. Dành một ngăn cho bài tập và giấy cần nộp

Bài đã làm xong vẫn có thể bị quên nếu còn để trên bàn. Hãy đặt bài tập, phiếu xác nhận hoặc tài liệu cần nộp vào một bìa hồ sơ riêng rồi cho ngay vào cặp. Bạn có thể dùng nhãn ngắn như “Cần nộp” để phân biệt với giấy nháp.

Với bài làm theo nhóm, kiểm tra phần việc của mình đã có đủ chưa: bản in, tệp trình chiếu hoặc ghi chú để trình bày. Nếu cần in tài liệu, nên hoàn thành sớm để còn thời gian xử lý khi thiếu giấy hoặc gặp trục trặc. Tránh đợi đến lúc ra khỏi nhà mới kiểm tra.

## 4. Kiểm tra thiết bị và dụng cụ đặc thù

Máy tính cầm tay, máy tính bảng hoặc laptop chỉ nên mang khi phục vụ buổi học và phù hợp với quy định của lớp. Hãy thử bật thiết bị, kiểm tra pin và chuẩn bị bộ sạc nếu cần. Tài liệu quan trọng nên có bản lưu dự phòng ở nơi bạn có thể truy cập.

Với tiết học cần compa, ê ke, giấy vẽ hoặc dụng cụ thực hành, xem lại yêu cầu cụ thể thay vì đoán. Đồ có đầu nhọn cần được đóng nắp hoặc cất đúng hộp. Nếu chưa rõ giáo viên yêu cầu loại dụng cụ nào, hãy hỏi lại trước khi mua thêm.

## 5. Xếp cặp theo thứ tự dễ lấy

Đặt sách vở ngay ngắn để hạn chế quăn góc, giữ giấy rời trong bìa và cho các món nhỏ vào hộp hoặc ngăn riêng. Vật nặng nên đặt ổn định, tránh để dồn lệch sang một bên. Trước khi đóng cặp, bỏ ra những cuốn sách không dùng trong ngày hôm sau.

Bình nước và đồ ăn nên đóng kín, tách khỏi giấy vở và thiết bị điện tử. Nếu cặp có ngăn phù hợp, dùng ngăn đó để giữ đồ dễ lấy mà không phải lục cả túi. Thẻ học sinh hoặc thẻ xe có thể để ở vị trí quen thuộc và đủ an toàn để hạn chế thất lạc.

## 6. Chốt lại bằng một danh sách ngắn

Bạn có thể ghi trên giấy nhỏ hoặc trong sổ: lịch học đã xem; sách vở đã đủ; bài cần nộp đã cất; bút đã thử; thiết bị đã kiểm tra. Thêm những món riêng của mình, chẳng hạn đồ thể dục hoặc tài liệu thuyết trình. Không cần sao chép một danh sách dài nếu phần lớn mục không liên quan.

Sau khi soạn xong, đặt cặp ở nơi thuận tiện cho sáng hôm sau. Cuối tuần, kiểm tra lại phần đồ dùng tiêu hao để bổ sung khi cần. Thói quen chuẩn bị đều đặn sẽ giúp bạn hiểu mình thực sự dùng những gì và mua sắm có chủ đích hơn cho những buổi học tiếp theo.','assets/images/blog/chuan-bi-den-lop.png',u.id,'PUBLISHED',CURRENT_TIMESTAMP
FROM users u WHERE u.role='ADMIN' AND u.active=1
AND NOT EXISTS (SELECT 1 FROM posts WHERE slug='chuan-bi-den-lop') ORDER BY u.id LIMIT 1;
