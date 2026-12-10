<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<fmt:setLocale value="vi_VN"/>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:out value="${empty pageTitle ? 'Cửa hàng' : pageTitle}"/> — Website Kinh Doanh Văn Phòng Phẩm</title>
    <link rel="stylesheet" href="${ctx}/assets/css/style.css">
</head>
<body>
<header class="site-header">
    <div class="container">
        <div class="header-top">
            <a href="${ctx}/home" class="brand-logo">
                <span class="brand-mark" style="font-size:15px;">VP</span>
                <span class="brand-text">
                    <span class="brand-name">Văn Phòng Phẩm</span>
                    <span class="brand-sub">Website kinh doanh văn phòng phẩm</span>
                </span>
            </a>

            <form action="${ctx}/products" method="get" class="header-search">
                <input type="text" name="q" value="<c:out value='${keyword}'/>"
                       placeholder="Tìm bút viết, sổ tay, giấy A4, bìa hồ sơ, Casio...">
                <button type="submit">Tìm kiếm</button>
            </form>

            <nav class="header-actions">
                <a href="${ctx}/cart" class="nav-pill nav-pill-cart">
                    <span>Giỏ hàng</span>
                    <span class="cart-badge"><c:out value="${empty sessionScope.cartCount ? 0 : sessionScope.cartCount}"/></span>
                </a>

                <c:choose>
                    <c:when test="${not empty sessionScope.currentUser}">
                        <c:if test="${sessionScope.currentUser.admin}">
                            <a href="${ctx}/admin/dashboard" class="nav-pill" style="background:#fbede4;color:#9a3412;font-weight:600;">
                                Quản trị
                            </a>
                        </c:if>
                        <a href="${ctx}/orders" class="nav-pill">Đơn hàng</a>
                        <a href="${ctx}/profile" class="nav-pill">
                            <c:out value="${sessionScope.currentUser.fullName}"/>
                        </a>
                        <a href="${ctx}/logout" class="nav-pill text-muted">Đăng xuất</a>
                    </c:when>
                    <c:otherwise>
                        <a href="${ctx}/login" class="nav-pill">Đăng nhập</a>
                        <a href="${ctx}/register" class="btn btn-primary btn-sm">Đăng ký</a>
                    </c:otherwise>
                </c:choose>
            </nav>
        </div>
    </div>

    <div class="category-bar">
        <div class="container">
            <div class="category-nav">
                <a href="${ctx}/home" class="${pageTitle eq 'Trang chủ' ? 'active' : ''}">Trang chủ</a>
                <a href="${ctx}/products" class="${empty categoryId and pageTitle eq 'Sản phẩm' ? 'active' : ''}">Tất cả sản phẩm</a>
                <c:forEach var="cat" items="${navCategories}">
                    <a href="${ctx}/products?category=${cat.id}"
                       class="${categoryId eq cat.id ? 'active' : ''}">
                        <c:out value="${cat.name}"/>
                    </a>
                </c:forEach>
            </div>
        </div>
    </div>
</header>

<main class="page-main">
    <div class="container">
        <%@ include file="flash-message.jsp" %>
