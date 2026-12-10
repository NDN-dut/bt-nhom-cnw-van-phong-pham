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
    <title><c:out value="${empty pageTitle ? 'Quản trị' : pageTitle}"/> — Quản trị Văn Phòng Phẩm</title>
    <link rel="stylesheet" href="${ctx}/assets/css/style.css">
</head>
<body>
<div class="admin-shell">
    <aside class="admin-sidebar">
        <a href="${ctx}/admin/dashboard" class="admin-brand">
            <span class="brand-mark" style="background:#c86d3b;font-size:15px;">VP</span>
            <div>
                <div style="font-family:Georgia,serif;font-weight:700;font-size:17px;">Quản trị VPP</div>
                <div style="font-size:11.5px;color:#a7cbc3;">Hệ thống quản trị cửa hàng</div>
            </div>
        </a>

        <nav class="admin-nav">
            <a href="${ctx}/admin/dashboard" class="${adminMenu eq 'dashboard' ? 'active' : ''}">Tổng quan (Dashboard)</a>
            <a href="${ctx}/admin/categories" class="${adminMenu eq 'categories' ? 'active' : ''}">Quản lý danh mục</a>
            <a href="${ctx}/admin/products" class="${adminMenu eq 'products' ? 'active' : ''}">Quản lý sản phẩm</a>
            <a href="${ctx}/admin/orders" class="${adminMenu eq 'orders' ? 'active' : ''}">Quản lý đơn hàng</a>
            <a href="${ctx}/admin/users" class="${adminMenu eq 'users' ? 'active' : ''}">Quản lý tài khoản</a>
        </nav>

        <div style="border-top:1px solid rgba(255,255,255,0.14);padding-top:14px;display:flex;flex-direction:column;gap:8px;">
            <a href="${ctx}/home" class="btn btn-outline btn-sm" style="background:rgba(255,255,255,0.1);color:#fff;border-color:rgba(255,255,255,0.25);">
                &larr; Xem trang cửa hàng
            </a>
            <a href="${ctx}/logout" class="btn btn-sm" style="color:#fecaca;">Đăng xuất</a>
        </div>
    </aside>

    <div class="admin-content">
        <header class="admin-topbar">
            <div>
                <h1 style="margin:0;font-size:20px;font-family:Georgia,serif;">
                    <c:out value="${pageTitle}"/>
                </h1>
            </div>
            <div style="display:flex;align-items:center;gap:12px;font-size:14px;">
                <span class="badge badge-primary">ADMIN</span>
                <strong><c:out value="${sessionScope.currentUser.fullName}"/></strong>
            </div>
        </header>

        <main class="admin-main">
            <%@ include file="flash-message.jsp" %>
