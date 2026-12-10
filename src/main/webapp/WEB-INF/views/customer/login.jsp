<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ include file="../common/header.jsp" %>

<div class="auth-wrapper">
    <div class="panel-card" style="padding:28px;">
        <h1 style="margin:0 0 6px;font-family:Georgia,serif;font-size:24px;">Đăng nhập</h1>
        <p style="margin:0 0 22px;color:var(--text-secondary);font-size:14px;">
            Đăng nhập để đặt hàng, theo dõi đơn và quản lý tài khoản của bạn.
        </p>

        <form action="${ctx}/login" method="post">
            <div class="form-group">
                <label class="form-label" for="username">Tên đăng nhập</label>
                <input type="text" id="username" name="username" class="form-control"
                       value="<c:out value='${username}'/>" required autofocus placeholder="Nhập tên đăng nhập">
            </div>

            <div class="form-group">
                <label class="form-label" for="password">Mật khẩu</label>
                <input type="password" id="password" name="password" class="form-control"
                       required placeholder="Nhập mật khẩu">
            </div>

            <button type="submit" class="btn btn-primary btn-block btn-lg">Đăng nhập</button>
        </form>

        <p style="text-align:center;margin:18px 0 0;font-size:14px;color:var(--text-secondary);">
            Chưa có tài khoản? <a href="${ctx}/register"><strong>Đăng ký ngay</strong></a>
        </p>

        <div class="demo-box">
            <strong>Tài khoản demo (theo file schema.sql):</strong><br>
            &bull; Quản trị viên: <code>admin</code> / <code>admin123</code><br>
            &bull; Khách hàng: <code>khachhang</code> / <code>123456</code>
        </div>
    </div>
</div>

<%@ include file="../common/footer.jsp" %>
