<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="../common/header.jsp" %>

<div class="content-page">
    <nav class="info-tabs" aria-label="Thông tin cửa hàng">
        <a href="${ctx}/about" aria-current="${infoPath eq '/about' or infoPath eq '/pages' ? 'page' : 'false'}">Giới thiệu</a>
        <a href="${ctx}/shopping-guide" aria-current="${infoPath eq '/shopping-guide' ? 'page' : 'false'}">Hướng dẫn mua hàng</a>
        <a href="${ctx}/shipping-returns" aria-current="${infoPath eq '/shipping-returns' ? 'page' : 'false'}">Giao hàng &amp; đổi trả</a>
        <a href="${ctx}/faq" aria-current="${infoPath eq '/faq' ? 'page' : 'false'}">Câu hỏi thường gặp</a>
    </nav>
    <h1 class="section-title"><c:out value="${pageTitle}"/></h1>
    <div class="panel-card information-body">
        <c:choose>
            <c:when test="${infoPath eq '/shopping-guide'}">
                <ol class="guide-steps">
                    <li><h2>Tìm sản phẩm phù hợp</h2><p>Mở danh mục hoặc tìm theo tên sản phẩm, thương hiệu và mã hàng. Dùng bộ lọc giá để thu hẹp lựa chọn.</p></li>
                    <li><h2>Chọn số lượng và thêm vào giỏ</h2><p>Xem chi tiết và tồn kho trước khi mua. Chọn “Mua ngay” để chuyển đến bước đặt hàng hoặc tiếp tục chọn thêm sản phẩm.</p></li>
                    <li><h2>Đăng nhập và điền thông tin nhận hàng</h2><p>Đăng ký nếu bạn chưa có tài khoản. Giỏ hàng được giữ trong phiên trình duyệt để bạn tiếp tục sau khi đăng nhập.</p></li>
                    <li><h2>Xác nhận đơn hàng</h2><p>Kiểm tra địa chỉ, số điện thoại và tổng tiền. Chọn thanh toán khi nhận hàng hoặc chuyển khoản theo thông tin trên đơn.</p></li>
                    <li><h2>Theo dõi đơn</h2><p>Mở “Đơn hàng” trong menu tài khoản để xem trạng thái. Bạn có thể hủy đơn khi đơn còn chờ xác nhận.</p></li>
                </ol>
            </c:when>
            <c:when test="${infoPath eq '/shipping-returns'}">
                <h2>Thông tin giao hàng</h2>
                <p>Đơn đặt trên website hiện được miễn phí vận chuyển. Tổng tiền được hiển thị ở bước xác nhận đơn hàng.</p>
                <p>Vui lòng nhập địa chỉ đầy đủ và số điện thoại có thể liên hệ. Cửa hàng sẽ trao đổi với bạn về thời gian giao hàng khi xử lý đơn.</p>
                <h2>Kiểm tra hàng khi nhận</h2>
                <p>Đối chiếu sản phẩm và số lượng với đơn hàng. Nếu có hư hỏng hoặc giao sai, hãy giữ lại sản phẩm, bao bì và chụp ảnh để cửa hàng kiểm tra.</p>
                <h2>Gửi yêu cầu đổi trả</h2>
                <p>Liên hệ cửa hàng, cung cấp mã đơn, sản phẩm và mô tả vấn đề. Cửa hàng sẽ xác nhận điều kiện, phương án xử lý và chi phí liên quan với từng yêu cầu trước khi bạn gửi hàng về.</p>
                <a href="${ctx}/contact" class="btn btn-outline">Gửi yêu cầu hỗ trợ</a>
            </c:when>
            <c:when test="${infoPath eq '/faq'}">
                <details class="faq-item"><summary>Tôi có cần tài khoản để mua hàng?</summary><p>Bạn có thể xem sản phẩm và thêm vào giỏ trước. Đăng nhập được yêu cầu khi xác nhận đặt hàng.</p></details>
                <details class="faq-item"><summary>Tôi có thể thanh toán bằng cách nào?</summary><p>Website hỗ trợ đặt hàng với thanh toán khi nhận hàng hoặc chuyển khoản. Thông tin chuyển khoản hiển thị trên chi tiết đơn.</p></details>
                <details class="faq-item"><summary>Phí vận chuyển được tính thế nào?</summary><p>Đơn đặt trên website hiện được miễn phí vận chuyển. Bạn có thể kiểm tra tổng tiền trước khi xác nhận.</p></details>
                <details class="faq-item"><summary>Làm sao để hủy đơn?</summary><p>Đăng nhập, mở Đơn hàng và chọn đơn đang chờ xác nhận. Sau khi hủy, số lượng hàng được hoàn lại kho.</p></details>
                <details class="faq-item"><summary>Tôi xem lịch sử mua hàng ở đâu?</summary><p>Mở menu tài khoản trên header và chọn Đơn hàng để xem danh sách và chi tiết đơn của bạn.</p></details>
                <details class="faq-item"><summary>Làm sao gửi câu hỏi cho cửa hàng?</summary><p>Vào trang Liên hệ và gửi yêu cầu. Hãy lưu mã yêu cầu để cung cấp khi trao đổi với cửa hàng.</p></details>
            </c:when>
            <c:otherwise>
                <h2><c:out value="${storeInfo.name}"/> — Cho học tập và công việc</h2>
                <p>Khám phá bút viết, sổ tay, giấy in, đồ dùng văn phòng và dụng cụ học tập trong cùng một cửa hàng.</p>
                <p>Bạn có thể tìm kiếm theo tên, xem giá và tồn kho, đặt hàng trực tuyến và theo dõi đơn trong tài khoản cá nhân.</p>
                <h2>Kết nối với cửa hàng</h2>
                <p><c:out value="${storeInfo.address}"/><br><c:out value="${storeInfo.phone}"/> · <c:out value="${storeInfo.email}"/></p>
                <p>Giờ hoạt động <c:out value="${storeInfo.hours}"/>.</p>
            </c:otherwise>
        </c:choose>
    </div>
    <div class="info-actions">
        <a href="${ctx}/products" class="btn btn-primary">Khám phá sản phẩm</a>
        <a href="${ctx}/contact" class="btn btn-outline">Liên hệ cửa hàng</a>
    </div>
</div>
<%@ include file="../common/footer.jsp" %>
