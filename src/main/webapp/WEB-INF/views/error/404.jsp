<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>404 — Không tìm thấy trang</title>
    <link rel="icon" type="image/svg+xml" href="${pageContext.request.contextPath}/assets/images/snn_ecommerce_logo.svg">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css?v=${initParam.assetVersion}">
</head>
<body>
<div class="container" style="padding:80px 20px;">
    <div class="empty-state" style="max-width:520px;margin:0 auto;">
        <div style="font-size:48px;font-weight:700;color:var(--brand-primary);">404</div>
        <h3>Không tìm thấy trang bạn yêu cầu</h3>
        <p>Đường dẫn có thể đã thay đổi hoặc sản phẩm không còn tồn tại.</p>
        <a href="${pageContext.request.contextPath}/home" class="btn btn-primary">Quay về trang chủ</a>
    </div>
</div>
</body>
</html>
