-- Chon database van_phong_pham truoc khi chay. Co the chay lai.
SET @add_checkout_request = IF(
    EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE()
            AND table_name='orders' AND column_name='checkout_request_id'),
    'SELECT 1',
    'ALTER TABLE orders ADD COLUMN checkout_request_id CHAR(36) NULL, ADD UNIQUE KEY uq_orders_checkout_request (checkout_request_id)'
);
PREPARE content_upgrade FROM @add_checkout_request;
EXECUTE content_upgrade;
DEALLOCATE PREPARE content_upgrade;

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
