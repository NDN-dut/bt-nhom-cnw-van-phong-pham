<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ include file="../common/header.jsp" %>

<section class="hero-banner">
    <div>
        <span class="hero-tag">Chính hãng &middot; Giao nhanh tận nơi</span>
        <h1 class="hero-title">Đồ dùng học tập &amp; văn phòng phẩm tinh gọn cho mỗi ngày làm việc</h1>
        <p class="hero-desc">
            Từ bút viết Thiên Long, sổ tay bìa da, giấy in Double A đến máy tính khoa học Casio —
            tất cả đều sẵn kho với giá niêm yết rõ ràng và hỗ trợ xuất hóa đơn đầy đủ.
        </p>
        <div class="hero-actions">
            <a href="${ctx}/products" class="btn btn-lg hero-btn-light">Khám phá sản phẩm &rarr;</a>
            <a href="${ctx}/products?category=1" class="btn btn-lg hero-btn-ghost">Xem nhóm Bút viết</a>
        </div>
    </div>
    <div class="hero-stats">
        <div class="hero-stat-card">
            <div class="hero-stat-value">100%</div>
            <div class="hero-stat-label">Hàng chính hãng từ Thiên Long, Deli, Double A, Casio</div>
        </div>
        <div class="hero-stat-card">
            <div class="hero-stat-value">24h</div>
            <div class="hero-stat-label">Giao hàng nội thành nhanh chóng, kiểm tra khi nhận</div>
        </div>
        <div class="hero-stat-card">
            <div class="hero-stat-value">6+</div>
            <div class="hero-stat-label">Nhóm danh mục đầy đủ cho văn phòng &amp; sinh viên</div>
        </div>
        <div class="hero-stat-card">
            <div class="hero-stat-value">7 ngày</div>
            <div class="hero-stat-label">Đổi trả miễn phí nếu sản phẩm lỗi từ nhà sản xuất</div>
        </div>
    </div>
</section>

<section class="section-block">
    <div class="section-header">
        <div>
            <h2 class="section-title">Danh mục văn phòng phẩm</h2>
            <p class="section-subtitle">Chọn nhanh theo nhóm nhu cầu học tập và văn phòng</p>
        </div>
        <a href="${ctx}/products" class="btn btn-outline btn-sm">Xem tất cả &rarr;</a>
    </div>
    <div class="category-grid">
        <c:forEach var="cat" items="${navCategories}">
            <a href="${ctx}/products?category=${cat.id}" class="category-card">
                <div>
                    <h3><c:out value="${cat.name}"/></h3>
                    <p><c:out value="${cat.description}"/></p>
                </div>
                <span class="category-count">${cat.productCount} SP</span>
            </a>
        </c:forEach>
    </div>
</section>

<section class="section-block">
    <div class="section-header">
        <div>
            <h2 class="section-title">Sản phẩm nổi bật</h2>
            <p class="section-subtitle">Được khách hàng và văn phòng đặt mua thường xuyên nhất</p>
        </div>
        <a href="${ctx}/products" class="btn btn-outline btn-sm">Xem thêm &rarr;</a>
    </div>
    <div class="product-grid">
        <c:forEach var="item" items="${featuredProducts}">
            <c:set var="cardProduct" value="${item}" scope="request"/>
            <jsp:include page="../common/product-card.jsp"/>
        </c:forEach>
    </div>
</section>

<section class="section-block">
    <div class="section-header">
        <div>
            <h2 class="section-title">Hàng mới nhập kho</h2>
            <p class="section-subtitle">Cập nhật liên tục mẫu mã văn phòng phẩm mới nhất</p>
        </div>
        <a href="${ctx}/products?sort=newest" class="btn btn-outline btn-sm">Xem danh sách &rarr;</a>
    </div>
    <div class="product-grid">
        <c:forEach var="item" items="${latestProducts}">
            <c:set var="cardProduct" value="${item}" scope="request"/>
            <jsp:include page="../common/product-card.jsp"/>
        </c:forEach>
    </div>
</section>

<section class="section-block" style="margin-bottom:0;">
    <div class="promises-grid">
        <div class="promise-card">
            <div class="promise-title">Nguồn hàng chính hãng</div>
            <p>Cam kết 100% sản phẩm rõ nguồn gốc, tem nhãn đầy đủ từ nhà sản xuất.</p>
        </div>
        <div class="promise-card">
            <div class="promise-title">Thanh toán linh hoạt</div>
            <p>Hỗ trợ thanh toán tiền mặt khi nhận hàng (COD) hoặc chuyển khoản ngân hàng.</p>
        </div>
        <div class="promise-card">
            <div class="promise-title">Quản lý tồn kho minh bạch</div>
            <p>Hiển thị số lượng sẵn kho theo thời gian thực khi chọn mua sản phẩm.</p>
        </div>
        <div class="promise-card">
            <div class="promise-title">Chính sách ưu đãi nhóm</div>
            <p>Chiết khấu hấp dẫn cho đơn đặt hàng số lượng lớn của công ty và lớp học.</p>
        </div>
    </div>
</section>

<%@ include file="../common/footer.jsp" %>
