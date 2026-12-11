<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="showHomeBanner" value="true" scope="request"/>
<%@ include file="../common/header.jsp" %>



<section class="section-block category-section" aria-labelledby="home-category-title">
    <div class="container">
        <div class="section-header">
            <div>
                <h2 id="home-category-title" class="section-title">Danh mục sản phẩm</h2>
            </div>
            <a href="${ctx}/products" class="btn btn-outline btn-sm">Xem tất cả &rarr;</a>
        </div>
        <c:if test="${not empty navCategories}">
            <div class="category-slider" data-category-slider>
                <button type="button" class="category-slider-arrow category-slider-prev" data-category-step="-1"
                        aria-label="Danh mục trước" aria-controls="home-category-track" hidden>&lsaquo;</button>
                <ul id="home-category-track" class="category-slider-track" data-category-track>
                    <c:forEach var="cat" items="${navCategories}">
                        <c:set var="categoryImage" value="${empty cat.imagePath ? 'assets/images/products/default-stationery.svg' : cat.imagePath}"/>
                        <li>
                            <a href="${ctx}/products?category=${cat.id}" class="category-slider-link">
                                <span class="category-slider-photo">
                                    <img src="${ctx}/<c:out value='${categoryImage}'/>" alt="" width="108" height="108"
                                         loading="lazy" decoding="async">
                                </span>
                                <span><c:out value="${cat.name}"/></span>
                            </a>
                        </li>
                    </c:forEach>
                </ul>
                <button type="button" class="category-slider-arrow category-slider-next" data-category-step="1"
                        aria-label="Danh mục tiếp theo" aria-controls="home-category-track" hidden>&rsaquo;</button>
            </div>
        </c:if>
    </div>
</section>

<section class="collection-banners section-block" aria-label="Gợi ý mua sắm">
    <a href="${ctx}/products" class="collection-banner collection-banner-office">
        <img src="https://eduma.thimpress.com/demo-ecommerce/wp-content/uploads/sites/100/2023/09/Banner-1.png"
             alt="" loading="lazy" decoding="async" width="410" height="205">
        <div class="collection-banner-copy">
            <h2>Góc làm việc</h2>
            <p>Gọn gàng hơn,<br>cảm hứng hơn.</p>
            <span>Khám phá ngay <span aria-hidden="true">&rarr;</span></span>
        </div>
    </a>
    <a href="${ctx}/products" class="collection-banner collection-banner-notes">
        <img src="https://eduma.thimpress.com/demo-ecommerce/wp-content/uploads/sites/100/2023/09/Banner-4.png"
             alt="" loading="lazy" decoding="async" width="410" height="205">
        <div class="collection-banner-copy">
            <h2>Trang viết mới</h2>
            <p>Lưu ý tưởng,<br>viết điều hay.</p>
            <span>Xem sản phẩm <span aria-hidden="true">&rarr;</span></span>
        </div>
    </a>
    <a href="${ctx}/products" class="collection-banner collection-banner-school">
        <img src="https://eduma.thimpress.com/demo-ecommerce/wp-content/uploads/sites/100/2023/09/Banner-5.png"
             alt="" loading="lazy" decoding="async" width="410" height="205">
        <div class="collection-banner-copy">
            <h2>Sẵn sàng đến lớp</h2>
            <p>Đủ đồ dùng,<br>vui học mỗi ngày.</p>
            <span>Khám phá ngay <span aria-hidden="true">&rarr;</span></span>
        </div>
    </a>
</section>

<section class="section-block featured-section" aria-labelledby="featured-title">
    <h2 id="featured-title" class="section-title featured-heading">Sản phẩm nổi bật</h2>
    <div class="product-grid featured-grid">
        <c:forEach var="item" items="${featuredProducts}">
            <c:set var="cardProduct" value="${item}" scope="request"/>
            <jsp:include page="../common/product-card.jsp">
                <jsp:param name="compact" value="true"/>
            </jsp:include>
        </c:forEach>
    </div>
    <c:if test="${empty featuredProducts}">
        <p class="featured-empty">Chưa có sản phẩm nổi bật.</p>
    </c:if>
    <div class="featured-more">
        <a href="${ctx}/products" class="featured-more-link">Xem tất cả sản phẩm <span aria-hidden="true">&rarr;</span></a>
    </div>
</section>

<%@ include file="../common/footer.jsp" %>
