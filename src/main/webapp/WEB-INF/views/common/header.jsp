<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<fmt:setLocale value="vi_VN"/>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="headerCartCount" value="${empty sessionScope.cartCount ? 0 : sessionScope.cartCount}"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:out value="${empty pageTitle ? 'Cửa hàng' : pageTitle}"/> — SNN Ecommerce</title>
    <link rel="icon" type="image/svg+xml" href="${ctx}/assets/images/snn_ecommerce_logo.svg">
    <link rel="stylesheet" href="${ctx}/assets/css/style.css?v=${initParam.assetVersion}">
</head>
<body class="${articlePage ? 'article-view' : ''}">
<header class="site-header">
    <div class="storefront-header-row">
        <a href="${ctx}/home" class="storefront-logo">
            <img src="${ctx}/assets/images/snn_ecommerce_logo.svg" width="165" height="48"
                 alt="SNN Ecommerce — Trang chủ">
        </a>

        <nav class="storefront-nav" aria-label="Điều hướng cửa hàng">
            <a href="${ctx}/home" aria-current="${pageTitle eq 'Trang chủ' ? 'page' : 'false'}">Trang chủ</a>
            <details class="storefront-disclosure storefront-category" data-storefront-hover>
                <summary class="${not empty categoryId ? 'storefront-nav-active' : ''}">
                    Danh mục
                    <svg class="storefront-chevron" width="16" height="16" viewBox="0 0 16 16" aria-hidden="true" focusable="false">
                        <path d="m4 6 4 4 4-4"/>
                    </svg>
                </summary>
                <ul class="storefront-panel storefront-menu">
                    <li><a href="${ctx}/products">Tất cả sản phẩm</a></li>
                    <c:forEach var="cat" items="${navCategories}">
                        <li>
                            <a href="${ctx}/products?category=${cat.id}"
                               aria-current="${categoryId eq cat.id ? 'page' : 'false'}"><c:out value="${cat.name}"/></a>
                        </li>
                    </c:forEach>
                </ul>
            </details>
            <details class="storefront-disclosure storefront-pages" data-storefront-hover>
                <summary>Trang
                    <svg class="storefront-chevron" width="16" height="16" viewBox="0 0 16 16" aria-hidden="true"><path d="m4 6 4 4 4-4"/></svg>
                </summary>
                <ul class="storefront-panel storefront-menu">
                    <li><a href="${ctx}/about">Giới thiệu</a></li>
                    <li><a href="${ctx}/shopping-guide">Hướng dẫn mua hàng</a></li>
                    <li><a href="${ctx}/shipping-returns">Giao hàng &amp; đổi trả</a></li>
                    <li><a href="${ctx}/faq">Câu hỏi thường gặp</a></li>
                </ul>
            </details>
            <a href="${ctx}/blogs">Bài viết</a>
            <a href="${ctx}/contact">Liên hệ</a>
            <a href="${ctx}/buy-now">Mua ngay</a>
        </nav>

        <div class="storefront-tools">
            <details class="storefront-disclosure storefront-search">
                <summary class="storefront-icon" aria-label="Tìm kiếm sản phẩm">
                    <svg width="16" height="16" viewBox="0 0 24 24" aria-hidden="true" focusable="false">
                        <circle cx="10.5" cy="10.5" r="7.5"/>
                        <path d="m16 16 5 5"/>
                    </svg>
                </summary>
                <form action="${ctx}/products" method="get" role="search" class="storefront-panel storefront-search-form">
                    <input type="search" name="q" class="form-control" value="<c:out value='${keyword}'/>"
                           aria-label="Từ khóa sản phẩm" placeholder="Tìm kiếm sản phẩm">
                    <button type="submit" class="btn btn-primary btn-sm">Tìm</button>
                </form>
            </details>

            <a href="${ctx}/cart" class="storefront-icon"
               <c:if test="${empty requestScope.cartQuantity}">data-cart-open</c:if>
               aria-label="Giỏ hàng có ${headerCartCount} sản phẩm">
                <svg width="16" height="16" viewBox="0 0 24 24" aria-hidden="true" focusable="false">
                    <path d="M2 3h3l2.4 11.2a2 2 0 0 0 2 1.6h7.9a2 2 0 0 0 2-1.7L21 7H6"/>
                    <circle cx="10" cy="21" r="1"/>
                    <circle cx="18" cy="21" r="1"/>
                </svg>
                <span class="storefront-count" aria-hidden="true">${headerCartCount}</span>
            </a>

            <details class="storefront-disclosure">
                <summary class="storefront-icon" aria-label="Tài khoản">
                    <svg width="16" height="16" viewBox="0 0 24 24" aria-hidden="true" focusable="false">
                        <circle cx="12" cy="8" r="3.6"/>
                        <path d="M4.8 21v-1.2a5 5 0 0 1 5-5h4.4a5 5 0 0 1 5 5V21"/>
                    </svg>
                </summary>
                <ul class="storefront-panel storefront-menu storefront-account-menu">
                    <c:choose>
                        <c:when test="${not empty sessionScope.currentUser}">
                            <li><a href="${ctx}/profile"><c:out value="${sessionScope.currentUser.fullName}"/></a></li>
                            <li><a href="${ctx}/orders">Đơn hàng</a></li>
                            <c:if test="${sessionScope.currentUser.admin}">
                                <li><a href="${ctx}/admin/dashboard">Quản trị</a></li>
                            </c:if>
                            <li><a href="${ctx}/logout">Đăng xuất</a></li>
                        </c:when>
                        <c:otherwise>
                            <li><a href="${ctx}/login">Đăng nhập</a></li>
                            <li><a href="${ctx}/register">Đăng ký</a></li>
                        </c:otherwise>
                    </c:choose>
                </ul>
            </details>
        </div>
    </div>
</header>

<c:if test="${showHomeBanner}">
    <section class="school-banner" aria-labelledby="school-banner-title">
        <div class="school-banner-inner">
            <div class="school-banner-copy">
                <h1 id="school-banner-title">Sẵn sàng cho<br>mọi ý tưởng mới.</h1>
                <p>Văn phòng phẩm cho những ngày học tập và làm việc đầy cảm hứng.</p>
                <a href="${ctx}/products" class="school-banner-button">Khám phá sản phẩm </a>
            </div>
            <img class="school-banner-image"
                 src="https://eduma.thimpress.com/demo-ecommerce/wp-content/uploads/sites/100/2023/10/banner-slider5-3.png"
                 width="800" height="600" fetchpriority="high"
                 alt="Balo vàng cùng bút màu, sách và đồ dùng học tập">
        </div>
    </section>
</c:if>

<main class="page-main">
    <div class="${showHomeBanner ? 'home-sections' : 'container'}">
        <%@ include file="flash-message.jsp" %>
