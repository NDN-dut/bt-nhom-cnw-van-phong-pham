<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>500 — Lỗi hệ thống</title>
    <link rel="icon" type="image/svg+xml" href="${pageContext.request.contextPath}/assets/images/snn_ecommerce_logo.svg">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css?v=${initParam.assetVersion}">
</head>
<body>
<div class="container" style="padding:80px 20px;">
    <div class="empty-state" style="max-width:580px;margin:0 auto;">
        <div style="font-size:48px;font-weight:700;color:var(--danger-text);">500</div>
        <h3>Đã xảy ra lỗi khi xử lý yêu cầu</h3>
        <p>Vui lòng kiểm tra kết nối MySQL (XAMPP) hoặc thử lại sau ít phút.</p>
        <c:if test="${not empty pageContext.exception}">
            <div class="demo-box" style="text-align:left;margin-bottom:18px;word-break:break-word;">
                <strong>Chi tiết kỹ thuật:</strong>
                <c:out value="${pageContext.exception.message}"/>
            </div>
        </c:if>
        <a href="${pageContext.request.contextPath}/home" class="btn btn-primary">Quay về trang chủ</a>
    </div>
</div>
</body>
</html>
