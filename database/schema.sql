-- ============================================================================
-- DATABASE: Website Kinh Doanh Van Phong Pham
-- Tuong thich: MySQL 5.7+ / MySQL 8.x / MariaDB 10.4+ (XAMPP)
-- Ma hoa: UTF-8 (utf8mb4) ho tro day du tieng Viet co dau
-- Ban khoi tao day du: da gom thay doi trong admin_management.sql va category_images.sql.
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
