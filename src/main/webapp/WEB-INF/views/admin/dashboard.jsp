<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="../common/admin-layout-top.jsp" %>

<div class="kpi-grid">
    <div class="kpi-card">
        <div class="kpi-label">Doanh thu đã hoàn thành</div>
        <div class="kpi-value" style="color:var(--brand-primary);">
            <fmt:formatNumber value="${stats.totalRevenue}" type="number" groupingUsed="true"/> đ
        </div>
        <div class="kpi-sub"><a href="${ctx}/admin/reports">Xem báo cáo bán hàng</a></div>
    </div>
    <div class="kpi-card">
        <div class="kpi-label">Tổng đơn hàng</div>
        <div class="kpi-value">${stats.totalOrders}</div>
        <div class="kpi-sub">
            <a class="admin-kpi-link" href="${ctx}/admin/orders?status=PENDING">${stats.pendingOrders} đơn chờ xác nhận</a>
        </div>
    </div>
    <div class="kpi-card">
        <div class="kpi-label">Sản phẩm trong hệ thống</div>
        <div class="kpi-value">${stats.totalProducts}</div>
        <div class="kpi-sub">
            <strong style="color:var(--danger-text);">${stats.lowStockProducts} SP</strong> có tồn kho thấp (&le; ${lowStockThreshold})
        </div>
    </div>
    <div class="kpi-card">
        <div class="kpi-label">Tài khoản khách hàng</div>
        <div class="kpi-value">${stats.totalCustomers}</div>
        <div class="kpi-sub">Khách hàng đã đăng ký thành viên</div>
    </div>
</div>

<div class="two-col-layout">
    <div class="panel-card" style="padding:0;">
        <div style="padding:16px 20px;border-bottom:1px solid var(--border-color);display:flex;justify-content:space-between;align-items:center;">
            <h2 style="margin:0;font-size:17px;">Đơn hàng mới nhất</h2>
            <a href="${ctx}/admin/orders" class="btn btn-outline btn-sm">Xem tất cả</a>
        </div>
        <div class="table-wrap">
            <table class="data-table">
                <thead>
                <tr>
                    <th>Mã đơn</th>
                    <th>Khách hàng</th>
                    <th class="text-right">Tổng tiền</th>
                    <th>Trạng thái</th>
                    <th></th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="o" items="${recentOrders}">
                    <tr>
                        <td><strong><c:out value="${o.orderCode}"/></strong></td>
                        <td>
                            <c:out value="${o.receiverName}"/><br>
                            <span class="text-muted" style="font-size:12px;"><fmt:formatDate value="${o.createdAt}" pattern="dd/MM/yyyy HH:mm"/></span>
                        </td>
                        <td class="text-right" style="font-weight:700;">
                            <fmt:formatNumber value="${o.totalAmount}" type="number" groupingUsed="true"/> đ
                        </td>
                        <td><span class="badge ${o.statusBadgeClass}"><c:out value="${o.statusLabel}"/></span></td>
                        <td class="text-right"><a href="${ctx}/admin/orders?id=${o.id}" class="btn btn-outline btn-sm">Xem</a></td>
                    </tr>
                </c:forEach>
                <c:if test="${empty recentOrders}">
                    <tr><td colspan="5" class="text-muted" style="text-align:center;">Chưa có đơn hàng nào.</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </div>

    <div class="panel-card" style="padding:0;">
        <div style="padding:16px 20px;border-bottom:1px solid var(--border-color);display:flex;justify-content:space-between;align-items:center;">
            <h2 style="margin:0;font-size:17px;">Cảnh báo tồn kho thấp</h2>
            <a href="${ctx}/admin/inventory" class="btn btn-outline btn-sm">Kho hàng</a>
        </div>
        <div class="table-wrap">
            <table class="data-table">
                <thead>
                <tr>
                    <th>Sản phẩm</th>
                    <th class="text-right">Còn lại</th>
                    <th></th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="p" items="${lowStockProducts}">
                    <tr>
                        <td>
                            <strong><c:out value="${p.name}"/></strong>
                            <div class="text-muted" style="font-size:12px;">SKU: <c:out value="${p.sku}"/></div>
                        </td>
                        <td class="text-right">
                            <span class="badge ${p.stock le 0 ? 'badge-danger' : 'badge-warning'}">${p.stock} <c:out value="${p.unit}"/></span>
                        </td>
                        <td class="text-right">
                            <a href="${ctx}/admin/inventory?id=${p.id}" class="btn btn-outline btn-sm">Nhập kho</a>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty lowStockProducts}">
                    <tr><td colspan="3" class="text-muted" style="text-align:center;">Tất cả sản phẩm đều đủ tồn kho.</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </div>
</div>

<%@ include file="../common/admin-layout-bottom.jsp" %>
