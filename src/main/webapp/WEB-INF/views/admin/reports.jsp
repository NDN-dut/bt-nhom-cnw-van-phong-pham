<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="../common/admin-layout-top.jsp" %>

<form action="${ctx}/admin/reports" method="get" class="panel-card admin-filter-bar mb-16">
    <%@ include file="date-filter-fields.jspf" %>
    <button type="submit" class="btn btn-primary">Xem báo cáo</button>
    <a href="${ctx}/admin/reports" class="btn btn-outline">Đặt lại</a>
</form>

<c:if test="${not empty filterError}">
    <p class="panel-card" role="alert"><c:out value="${filterError}"/></p>
</c:if>
<c:if test="${not empty report}">
    <p class="text-muted">Số liệu lọc theo ngày đặt. Doanh thu và sản phẩm bán chạy chỉ tính các đơn đã hoàn thành.</p>
    <div class="kpi-grid">
        <div class="kpi-card">
            <div class="kpi-label">Doanh thu</div>
            <div class="kpi-value"><fmt:formatNumber value="${report.revenue}"/> đ</div>
        </div>
        <c:set var="statuses" value="PENDING,COMPLETED,CANCELLED"/>
        <c:forEach var="status" items="${statuses}">
            <c:url var="ordersUrl" value="/admin/orders">
                <c:param name="status" value="${status}"/>
                <c:param name="from" value="${fromDate}"/>
                <c:param name="to" value="${toDate}"/>
            </c:url>
            <div class="kpi-card">
                <a href="<c:out value='${ordersUrl}'/>" class="kpi-label">${status eq 'PENDING' ? 'Đơn chờ xác nhận' : status eq 'COMPLETED' ? 'Đơn hoàn thành' : 'Đơn đã hủy'}</a>
                <div class="kpi-value">${status eq 'PENDING' ? report.pending : status eq 'COMPLETED' ? report.completed : report.cancelled}</div>
            </div>
        </c:forEach>
    </div>

    <section class="panel-card admin-table-card">
        <h2 class="admin-section-title admin-table-heading">10 sản phẩm bán chạy nhất</h2>
        <div class="table-wrap">
            <table class="data-table">
                <thead>
                    <tr><th>Mã sản phẩm</th><th>Sản phẩm</th><th class="text-right">Số lượng bán</th><th class="text-right">Doanh thu</th></tr>
                </thead>
                <tbody>
                    <c:forEach var="item" items="${report.products}">
                        <tr>
                            <td><c:out value="${item.sku}"/></td>
                            <td><a href="${ctx}/admin/inventory?id=${item.productId}"><c:out value="${item.name}"/></a></td>
                            <td class="text-right"><fmt:formatNumber value="${item.quantity}"/></td>
                            <td class="text-right"><fmt:formatNumber value="${item.revenue}"/> đ</td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty report.products}">
                        <tr><td colspan="4" class="text-muted admin-table-empty">Chưa có sản phẩm bán trong đơn hoàn thành ở kỳ này.</td></tr>
                    </c:if>
                </tbody>
            </table>
        </div>
    </section>
</c:if>

<%@ include file="../common/admin-layout-bottom.jsp" %>
