<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ include file="../common/header.jsp" %>

<section class="hero-banner">
    <div>
        <h1 class="hero-title">Website kinh doanh văn phòng phẩm</h1>
        <p class="hero-desc">Bút viết, sổ tay, giấy in, bìa hồ sơ và dụng cụ học tập.</p>
    </div>
    <div class="hero-actions">
        <a href="${ctx}/products" class="btn btn-lg hero-btn-light">Xem tất cả sản phẩm &rarr;</a>
    </div>
</section>

<section class="section-block">
    <div class="section-header">
        <div>
            <h2 class="section-title">Danh mục sản phẩm</h2>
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

<section class="section-block" style="margin-bottom:0;">
    <div class="section-header">
        <div>
            <h2 class="section-title">Sản phẩm mới</h2>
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

<%@ include file="../common/footer.jsp" %>
