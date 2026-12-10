<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ include file="../common/header.jsp" %>

<div class="auth-wrapper auth-wrapper-wide">
    <div class="panel-card" style="padding:28px;">
        <h1 style="margin:0 0 6px;font-family:Georgia,serif;font-size:24px;">Tạo tài khoản khách hàng</h1>
        <p style="margin:0 0 22px;color:var(--text-secondary);font-size:14px;">
            Đăng ký nhanh để mua sắm văn phòng phẩm và lưu địa chỉ giao hàng tiện lợi.
        </p>

        <form action="${ctx}/register" method="post">
            <div class="form-row">
                <div class="form-group">
                    <label class="form-label" for="username">Tên đăng nhập *</label>
                    <input type="text" id="username" name="username" class="form-control"
                           value="<c:out value='${username}'/>" required placeholder="vd: minh_khoi">
                    <div class="form-hint">4–30 ký tự không dấu, chữ cái hoặc số.</div>
                </div>
                <div class="form-group">
                    <label class="form-label" for="fullName">Họ và tên *</label>
                    <input type="text" id="fullName" name="fullName" class="form-control"
                           value="<c:out value='${fullName}'/>" required placeholder="Nguyễn Văn A">
                </div>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label class="form-label" for="email">Email *</label>
                    <input type="email" id="email" name="email" class="form-control"
                           value="<c:out value='${email}'/>" required placeholder="email@example.com">
                </div>
                <div class="form-group">
                    <label class="form-label" for="phone">Số điện thoại</label>
                    <input type="text" id="phone" name="phone" class="form-control"
                           value="<c:out value='${phone}'/>" placeholder="0905xxxxxx">
                </div>
            </div>

            <div class="form-group">
                <label class="form-label" for="address">Địa chỉ giao hàng mặc định</label>
                <input type="text" id="address" name="address" class="form-control"
                       value="<c:out value='${address}'/>" placeholder="Số nhà, tên đường, phường/xã, quận/huyện, tỉnh/TP">
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label class="form-label" for="password">Mật khẩu *</label>
                    <input type="password" id="password" name="password" class="form-control"
                           required minlength="6" placeholder="Ít nhất 6 ký tự">
                </div>
                <div class="form-group">
                    <label class="form-label" for="confirmPassword">Nhập lại mật khẩu *</label>
                    <input type="password" id="confirmPassword" name="confirmPassword" class="form-control"
                           required minlength="6" placeholder="Nhập lại mật khẩu">
                </div>
            </div>

            <button type="submit" class="btn btn-primary btn-block btn-lg">Đăng ký tài khoản</button>
        </form>

        <p style="text-align:center;margin:18px 0 0;font-size:14px;color:var(--text-secondary);">
            Đã có tài khoản? <a href="${ctx}/login"><strong>Đăng nhập tại đây</strong></a>
        </p>
    </div>
</div>

<%@ include file="../common/footer.jsp" %>
