<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="../common/admin-layout-top.jsp" %>

<c:url var="listUrl" value="/admin/orders">
    <c:param name="status" value="${statusFilter}"/>
    <c:param name="q" value="${keyword}"/>
    <c:param name="from" value="${fromDate}"/>
    <c:param name="to" value="${toDate}"/>
    <c:param name="page" value="${currentPage}"/>
</c:url>
<div class="mb-16">
    <a href="<c:out value='${listUrl}'/>" class="btn btn-outline btn-sm">&larr; Quay lại danh sách đơn hàng</a>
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

        <c:if test="${not empty order.cancellationReason}">
            <div class="summary-row admin-order-reason">
                <strong>Lý do hủy</strong>
                <span><c:out value="${order.cancellationReason}"/></span>
            </div>
        </c:if>

        <c:if test="${order.status eq 'PENDING'}">
            <div class="admin-order-actions">
                <form action="${ctx}/admin/orders" method="post">
                    <input type="hidden" name="csrfToken" value="${adminCsrfToken}">
                    <input type="hidden" name="orderId" value="${order.id}">
                    <input type="hidden" name="returnTo" value="detail">
                    <input type="hidden" name="status" value="COMPLETED">
                    <%@ include file="order-list-fields.jspf" %>
                    <button type="submit" class="btn btn-primary btn-block">Hoàn thành đơn</button>
                </form>
                <form action="${ctx}/admin/orders" method="post" data-confirm="Hủy đơn hàng này và hoàn lại tồn kho?">
                    <input type="hidden" name="csrfToken" value="${adminCsrfToken}">
                    <input type="hidden" name="orderId" value="${order.id}">
                    <input type="hidden" name="returnTo" value="detail">
                    <input type="hidden" name="status" value="CANCELLED">
                    <%@ include file="order-list-fields.jspf" %>
                    <div class="form-group">
                        <label for="cancelReason" class="form-label">Lý do hủy</label>
                        <textarea id="cancelReason" name="reason" class="form-control" rows="3" maxlength="255" required></textarea>
                    </div>
                    <button type="submit" class="btn btn-outline btn-block admin-cancel-button">Hủy đơn và hoàn kho</button>
                </form>
            </div>
        </c:if>
    </aside>
</div>

<%@ include file="../common/admin-layout-bottom.jsp" %>
