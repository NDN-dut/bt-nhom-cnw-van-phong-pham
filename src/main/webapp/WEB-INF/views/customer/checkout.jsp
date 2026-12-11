<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="../common/header.jsp" %>

<div class="breadcrumb">
    <a href="${ctx}/home">Trang chủ</a>
    <span>/</span>
    <a href="${ctx}/cart">Giỏ hàng</a>
    <span>/</span>
    <strong>Thanh toán</strong>
</div>

<h1 class="section-title mb-16">Thông tin giao hàng &amp; thanh toán</h1>

<form action="${ctx}/checkout" method="post">
    <input type="hidden" name="csrfToken" value="${publicCsrfToken}">
    <input type="hidden" name="checkoutRequestId" value="${checkoutRequestId}">
    <div class="two-col-layout">
        <div class="panel-card">
            <h2 style="margin:0 0 16px;font-size:18px;">1. Thông tin người nhận</h2>

            <div class="form-row">
                <div class="form-group">
                    <label class="form-label" for="receiverName">Họ tên người nhận *</label>
                    <input type="text" id="receiverName" name="receiverName" class="form-control"
                           value="<c:out value='${receiverName}'/>" required>
                </div>
                <div class="form-group">
                    <label class="form-label" for="receiverPhone">Số điện thoại *</label>
                    <input type="text" id="receiverPhone" name="receiverPhone" class="form-control"
                           value="<c:out value='${receiverPhone}'/>" required placeholder="09xxxxxxxx">
                </div>
            </div>

            <div class="form-group">
                <label class="form-label" for="shippingAddress">Địa chỉ giao hàng chi tiết *</label>
                <input type="text" id="shippingAddress" name="shippingAddress" class="form-control"
                       value="<c:out value='${shippingAddress}'/>" required
                       placeholder="Số nhà, tên đường, phường/xã, quận/huyện, tỉnh/TP">
            </div>

            <div class="form-group">
                <label class="form-label" for="note">Ghi chú giao hàng</label>
                <textarea id="note" name="note" rows="3" class="form-control"
                          placeholder="Ví dụ: Giao giờ hành chính, xuất hóa đơn lẻ..."><c:out value="${note}"/></textarea>
            </div>

            <h2 style="margin:24px 0 14px;font-size:18px;">2. Phương thức thanh toán</h2>

            <label class="payment-option">
                <input type="radio" name="paymentMethod" value="COD" ${paymentMethod ne 'BANK_TRANSFER' ? 'checked' : ''} style="margin-top:3px;">
                <div>
                    <strong>Thanh toán khi nhận hàng (COD)</strong>
                    <div class="form-hint" style="margin-top:2px;">Thanh toán tiền mặt trực tiếp cho nhân viên giao hàng sau khi kiểm tra sản phẩm.</div>
                </div>
            </label>

            <label class="payment-option">
                <input type="radio" name="paymentMethod" value="BANK_TRANSFER" ${paymentMethod eq 'BANK_TRANSFER' ? 'checked' : ''} style="margin-top:3px;">
                <div>
                    <strong>Chuyển khoản ngân hàng</strong>
                    <div class="form-hint" style="margin-top:2px;">Thông tin tài khoản ngân hàng và nội dung chuyển khoản sẽ hiển thị ngay sau khi tạo đơn.</div>
                </div>
            </label>
        </div>

        <aside class="panel-card">
            <h2 style="margin:0 0 14px;font-size:18px;">Đơn hàng của bạn</h2>
            <c:forEach var="ci" items="${cartItems}">
                <div class="summary-row" style="align-items:flex-start;gap:12px;">
                    <div>
                        <div style="font-weight:600;"><c:out value="${ci.product.name}"/></div>
                        <div class="text-muted" style="font-size:12.5px;">
                            <fmt:formatNumber value="${ci.product.price}" type="number" groupingUsed="true"/> đ &times; ${ci.quantity}
                        </div>
                    </div>
                    <strong style="white-space:nowrap;">
                        <fmt:formatNumber value="${ci.lineTotal}" type="number" groupingUsed="true"/> đ
                    </strong>
                </div>
            </c:forEach>

            <div class="summary-row">
                <span>Phí vận chuyển</span>
                <span style="color:var(--success-text);font-weight:600;">Miễn phí</span>
            </div>
            <div class="summary-row summary-row-total">
                <span>Tổng cộng</span>
                <span><fmt:formatNumber value="${cartTotal}" type="number" groupingUsed="true"/> đ</span>
            </div>

            <button type="submit" class="btn btn-primary btn-lg btn-block mt-20">Xác nhận đặt hàng</button>
            <a href="${ctx}/cart" class="btn btn-outline btn-block mt-12">Quay lại giỏ hàng</a>
        </aside>
    </div>
</form>

<%@ include file="../common/footer.jsp" %>
