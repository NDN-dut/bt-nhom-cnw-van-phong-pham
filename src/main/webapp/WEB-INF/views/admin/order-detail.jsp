<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="../common/admin-layout-top.jsp" %>

<div class="mb-16">
    <a href="${ctx}/admin/orders" class="btn btn-outline btn-sm">&larr; Quay lại danh sách đơn hàng</a>
</div>

<div class="two-col-layout">
    <div class="panel-card" style="padding:0;">
        <div style="padding:18px 20px;border-bottom:1px solid var(--border-color);display:flex;justify-content:space-between;align-items:center;">
            <div>
                <h2 style="margin:0;font-size:19px;">Chi tiết đơn <c:out value="${order.orderCode}"/></h2>
                <div class="text-muted" style="font-size:13px;">
                    Tài khoản đặt: @<c:out value="${order.username}"/> &middot;
                    <fmt:formatDate value="${order.createdAt}" pattern="dd/MM/yyyy HH:mm"/>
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
                    <th class="text-right">Số lượng</th>
                    <th class="text-right">Thành tiền</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="item" items="${order.items}">
                    <tr>
                        <td><strong><c:out value="${item.productName}"/></strong></td>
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
            <strong>Tổng giá trị đơn hàng</strong>
            <strong style="font-size:20px;color:var(--brand-primary);">
                <fmt:formatNumber value="${order.totalAmount}" type="number" groupingUsed="true"/> đ
            </strong>
        </div>
    </div>

    <aside class="panel-card">
        <h2 style="margin:0 0 14px;font-size:18px;">Thông tin giao hàng</h2>
        <div class="summary-row"><span>Người nhận</span><strong><c:out value="${order.receiverName}"/></strong></div>
        <div class="summary-row"><span>Số điện thoại</span><span><c:out value="${order.receiverPhone}"/></span></div>
        <div class="summary-row" style="flex-direction:column;gap:4px;">
            <span class="text-muted">Địa chỉ</span>
            <span><c:out value="${order.shippingAddress}"/></span>
        </div>
        <div class="summary-row"><span>Thanh toán</span><span><c:out value="${order.paymentMethodLabel}"/></span></div>
        <c:if test="${not empty order.note}">
            <div class="summary-row" style="flex-direction:column;gap:4px;">
                <span class="text-muted">Ghi chú của khách</span>
                <span><c:out value="${order.note}"/></span>
            </div>
        </c:if>

        <c:if test="${order.status ne 'COMPLETED' and order.status ne 'CANCELLED'}">
            <div style="margin-top:20px;padding-top:16px;border-top:1px solid var(--border-color);">
                <h3 style="margin:0 0 10px;font-size:15px;">Cập nhật trạng thái đơn hàng</h3>
                <form action="${ctx}/admin/orders" method="post">
                    <input type="hidden" name="orderId" value="${order.id}">
                    <input type="hidden" name="returnTo" value="detail">
                    <div class="form-group">
                        <select name="status" class="form-control">
                            <option value="PENDING" ${order.status eq 'PENDING' ? 'selected' : ''}>Chờ xác nhận</option>
                            <option value="CONFIRMED" ${order.status eq 'CONFIRMED' ? 'selected' : ''}>Đã xác nhận</option>
                            <option value="SHIPPING" ${order.status eq 'SHIPPING' ? 'selected' : ''}>Đang giao hàng</option>
                            <option value="COMPLETED" ${order.status eq 'COMPLETED' ? 'selected' : ''}>Hoàn thành</option>
                            <option value="CANCELLED">Hủy đơn (hoàn tồn kho)</option>
                        </select>
                    </div>
                    <button type="submit" class="btn btn-primary btn-block">Cập nhật trạng thái</button>
                </form>
            </div>
        </c:if>
    </aside>
</div>

<%@ include file="../common/admin-layout-bottom.jsp" %>
