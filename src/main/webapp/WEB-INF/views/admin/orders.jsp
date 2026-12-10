<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="../common/admin-layout-top.jsp" %>

<div class="status-pills">
    <a href="${ctx}/admin/orders" class="${empty statusFilter ? 'active' : ''}">Tất cả</a>
    <a href="${ctx}/admin/orders?status=PENDING" class="${statusFilter eq 'PENDING' ? 'active' : ''}">Chờ xác nhận</a>
    <a href="${ctx}/admin/orders?status=CONFIRMED" class="${statusFilter eq 'CONFIRMED' ? 'active' : ''}">Đã xác nhận</a>
    <a href="${ctx}/admin/orders?status=SHIPPING" class="${statusFilter eq 'SHIPPING' ? 'active' : ''}">Đang giao</a>
    <a href="${ctx}/admin/orders?status=COMPLETED" class="${statusFilter eq 'COMPLETED' ? 'active' : ''}">Hoàn thành</a>
    <a href="${ctx}/admin/orders?status=CANCELLED" class="${statusFilter eq 'CANCELLED' ? 'active' : ''}">Đã hủy</a>
</div>

<div class="panel-card mb-16" style="padding:14px 18px;">
    <form action="${ctx}/admin/orders" method="get" style="display:flex;gap:10px;flex-wrap:wrap;align-items:center;">
        <c:if test="${not empty statusFilter}">
            <input type="hidden" name="status" value="<c:out value='${statusFilter}'/>">
        </c:if>
        <input type="text" name="q" value="<c:out value='${keyword}'/>" class="form-control"
               style="max-width:320px;" placeholder="Tìm mã đơn, tên người nhận, SĐT, username...">
        <button type="submit" class="btn btn-primary btn-sm">Tìm kiếm</button>
        <a href="${ctx}/admin/orders" class="btn btn-outline btn-sm">Đặt lại</a>
    </form>
</div>

<div class="panel-card" style="padding:0;">
    <div class="table-wrap">
        <table class="data-table">
            <thead>
            <tr>
                <th>Mã đơn</th>
                <th>Khách hàng</th>
                <th>Ngày đặt</th>
                <th class="text-right">Tổng tiền</th>
                <th>Trạng thái</th>
                <th class="text-right">Cập nhật nhanh</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="o" items="${orders}">
                <tr>
                    <td>
                        <a href="${ctx}/admin/orders?id=${o.id}"><strong><c:out value="${o.orderCode}"/></strong></a>
                        <div class="text-muted" style="font-size:12px;"><c:out value="${o.paymentMethodLabel}"/></div>
                    </td>
                    <td>
                        <strong><c:out value="${o.receiverName}"/></strong>
                        <div class="text-muted" style="font-size:12.5px;">
                            <c:out value="${o.receiverPhone}"/> &middot; @<c:out value="${o.username}"/>
                        </div>
                    </td>
                    <td><fmt:formatDate value="${o.createdAt}" pattern="dd/MM/yyyy HH:mm"/></td>
                    <td class="text-right" style="font-weight:700;color:var(--brand-primary);white-space:nowrap;">
                        <fmt:formatNumber value="${o.totalAmount}" type="number" groupingUsed="true"/> đ
                    </td>
                    <td><span class="badge ${o.statusBadgeClass}"><c:out value="${o.statusLabel}"/></span></td>
                    <td class="text-right" style="white-space:nowrap;">
                        <c:choose>
                            <c:when test="${o.status ne 'COMPLETED' and o.status ne 'CANCELLED'}">
                                <form action="${ctx}/admin/orders" method="post" class="inline-form">
                                    <input type="hidden" name="orderId" value="${o.id}">
                                    <select name="status" class="form-control" style="width:auto;padding:5px 8px;font-size:13px;">
                                        <option value="PENDING" ${o.status eq 'PENDING' ? 'selected' : ''}>Chờ xác nhận</option>
                                        <option value="CONFIRMED" ${o.status eq 'CONFIRMED' ? 'selected' : ''}>Đã xác nhận</option>
                                        <option value="SHIPPING" ${o.status eq 'SHIPPING' ? 'selected' : ''}>Đang giao</option>
                                        <option value="COMPLETED" ${o.status eq 'COMPLETED' ? 'selected' : ''}>Hoàn thành</option>
                                        <option value="CANCELLED">Hủy đơn</option>
                                    </select>
                                    <button type="submit" class="btn btn-primary btn-sm">Lưu</button>
                                </form>
                            </c:when>
                            <c:otherwise>
                                <span class="text-muted" style="font-size:12.5px;">Đã chốt</span>
                            </c:otherwise>
                        </c:choose>
                        <a href="${ctx}/admin/orders?id=${o.id}" class="btn btn-outline btn-sm" style="margin-left:4px;">Chi tiết</a>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty orders}">
                <tr><td colspan="6" class="text-muted" style="text-align:center;padding:28px;">Chưa có đơn hàng nào.</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>

<%@ include file="../common/admin-layout-bottom.jsp" %>
