<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="../common/header.jsp" %>

<div class="breadcrumb">
    <a href="${ctx}/home">Trang chủ</a>
    <span>/</span>
    <a href="${ctx}/orders">Đơn hàng của tôi</a>
    <span>/</span>
    <strong><c:out value="${order.orderCode}"/></strong>
</div>

<c:if test="${justOrdered}">
    <div class="alert alert-info">
        <div>
            <strong>Cảm ơn bạn đã đặt hàng!</strong><br>
            Chúng tôi sẽ sớm liên hệ xác nhận và tiến hành giao đơn hàng <strong><c:out value="${order.orderCode}"/></strong>.
        </div>
    </div>
</c:if>

<div class="two-col-layout">
    <div class="panel-card" style="padding:0;">
        <div style="padding:18px 20px;border-bottom:1px solid var(--border-color);display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;">
            <div>
                <h1 style="margin:0;font-size:20px;font-family:Georgia,serif;">Đơn hàng <c:out value="${order.orderCode}"/></h1>
                <div class="text-muted" style="font-size:13px;">
                    Đặt lúc <fmt:formatDate value="${order.createdAt}" pattern="dd/MM/yyyy HH:mm"/>
                </div>
            </div>
            <span class="badge ${order.statusBadgeClass}" style="font-size:13px;padding:5px 12px;">
                <c:out value="${order.statusLabel}"/>
            </span>
        </div>

        <div class="table-wrap">
            <table class="data-table">
                <thead>
                <tr>
                    <th>Sản phẩm</th>
                    <th class="text-right">Đơn giá</th>
                    <th class="text-right">SL</th>
                    <th class="text-right">Thành tiền</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="item" items="${order.items}">
                    <tr>
                        <td>
                            <a href="${ctx}/product?id=${item.productId}" style="font-weight:600;color:var(--text-primary);">
                                <c:out value="${item.productName}"/>
                            </a>
                        </td>
                        <td class="text-right"><fmt:formatNumber value="${item.unitPrice}" type="number" groupingUsed="true"/> đ</td>
                        <td class="text-right">${item.quantity}</td>
                        <td class="text-right" style="font-weight:700;">
                            <fmt:formatNumber value="${item.lineTotal}" type="number" groupingUsed="true"/> đ
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>

        <div style="padding:16px 20px;border-top:1px solid var(--border-color);display:flex;justify-content:space-between;align-items:center;">
            <strong>Tổng cộng đơn hàng</strong>
            <strong style="font-size:20px;color:var(--brand-primary);">
                <fmt:formatNumber value="${order.totalAmount}" type="number" groupingUsed="true"/> đ
            </strong>
        </div>
    </div>

    <aside class="panel-card">
        <h2 style="margin:0 0 14px;font-size:18px;font-family:Georgia,serif;">Thông tin giao nhận</h2>
        <div class="summary-row"><span>Người nhận</span><strong><c:out value="${order.receiverName}"/></strong></div>
        <div class="summary-row"><span>Số điện thoại</span><span><c:out value="${order.receiverPhone}"/></span></div>
        <div class="summary-row" style="flex-direction:column;gap:4px;">
            <span class="text-muted">Địa chỉ giao hàng</span>
            <span><c:out value="${order.shippingAddress}"/></span>
        </div>
        <div class="summary-row"><span>Thanh toán</span><span><c:out value="${order.paymentMethodLabel}"/></span></div>
        <c:if test="${not empty order.note}">
            <div class="summary-row" style="flex-direction:column;gap:4px;">
                <span class="text-muted">Ghi chú</span>
                <span><c:out value="${order.note}"/></span>
            </div>
        </c:if>

        <c:if test="${order.paymentMethod eq 'BANK_TRANSFER' and order.status ne 'CANCELLED'}">
            <div class="demo-box">
                <strong>Hướng dẫn chuyển khoản:</strong><br>
                Ngân hàng: Vietcombank &mdash; CN Đà Nẵng<br>
                Số TK: <code>0041000889999</code> &mdash; Cửa hàng Văn Phòng Phẩm<br>
                Nội dung: <code><c:out value="${order.orderCode}"/></code>
            </div>
        </c:if>

        <c:if test="${order.status eq 'PENDING'}">
            <form action="${ctx}/orders" method="post" class="mt-20"
                  data-confirm="Bạn chắc chắn muốn hủy đơn hàng này?">
                <input type="hidden" name="action" value="cancel">
                <input type="hidden" name="orderId" value="${order.id}">
                <button type="submit" class="btn btn-danger btn-block">Hủy đơn hàng</button>
            </form>
        </c:if>

        <a href="${ctx}/orders" class="btn btn-outline btn-block mt-12">&larr; Quay lại danh sách đơn hàng</a>
    </aside>
</div>

<%@ include file="../common/footer.jsp" %>
