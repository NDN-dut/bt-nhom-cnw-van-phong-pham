<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ include file="../common/header.jsp" %>

<div class="section-header">
    <div>
        <h1 class="section-title">Tài khoản của tôi</h1>
        <p class="section-subtitle">Cập nhật thông tin cá nhân và bảo mật mật khẩu</p>
    </div>
    <a href="${ctx}/orders" class="btn btn-outline btn-sm">Xem lịch sử đơn hàng &rarr;</a>
</div>

<div class="two-col-layout">
    <div class="panel-card">
        <h2 style="margin:0 0 16px;font-size:18px;">Thông tin cá nhân</h2>
        <form action="${ctx}/profile" method="post">
            <input type="hidden" name="action" value="updateProfile">

            <div class="form-row">
                <div class="form-group">
                    <label class="form-label">Tên đăng nhập</label>
                    <input type="text" class="form-control" value="<c:out value='${sessionScope.currentUser.username}'/>" disabled>
                </div>
                <div class="form-group">
                    <label class="form-label">Vai trò</label>
                    <input type="text" class="form-control" value="${sessionScope.currentUser.admin ? 'Quản trị viên (ADMIN)' : 'Khách hàng (CUSTOMER)'}" disabled>
                </div>
            </div>

            <div class="form-group">
                <label class="form-label" for="fullName">Họ và tên *</label>
                <input type="text" id="fullName" name="fullName" class="form-control"
                       value="<c:out value='${sessionScope.currentUser.fullName}'/>" required>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label class="form-label" for="email">Email *</label>
                    <input type="email" id="email" name="email" class="form-control"
                           value="<c:out value='${sessionScope.currentUser.email}'/>" required>
                </div>
                <div class="form-group">
                    <label class="form-label" for="phone">Số điện thoại</label>
                    <input type="text" id="phone" name="phone" class="form-control"
                           value="<c:out value='${sessionScope.currentUser.phone}'/>">
                </div>
            </div>

            <div class="form-group">
                <label class="form-label" for="address">Địa chỉ giao hàng</label>
                <input type="text" id="address" name="address" class="form-control"
                       value="<c:out value='${sessionScope.currentUser.address}'/>">
            </div>

            <button type="submit" class="btn btn-primary">Lưu thay đổi</button>
        </form>
    </div>

    <div class="panel-card">
        <h2 style="margin:0 0 16px;font-size:18px;">Đổi mật khẩu</h2>
        <form action="${ctx}/profile" method="post">
            <input type="hidden" name="action" value="changePassword">

            <div class="form-group">
                <label class="form-label" for="currentPassword">Mật khẩu hiện tại *</label>
                <input type="password" id="currentPassword" name="currentPassword" class="form-control" required>
            </div>

            <div class="form-group">
                <label class="form-label" for="newPassword">Mật khẩu mới *</label>
                <input type="password" id="newPassword" name="newPassword" class="form-control" required minlength="6">
            </div>

            <div class="form-group">
                <label class="form-label" for="confirmPassword">Xác nhận mật khẩu mới *</label>
                <input type="password" id="confirmPassword" name="confirmPassword" class="form-control" required minlength="6">
            </div>

            <button type="submit" class="btn btn-outline">Cập nhật mật khẩu</button>
        </form>
    </div>
</div>

<%@ include file="../common/footer.jsp" %>
