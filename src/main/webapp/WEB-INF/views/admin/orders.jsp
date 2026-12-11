<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="../common/admin-layout-top.jsp" %>

<form action="${ctx}/admin/orders" method="get" class="panel-card admin-filter-bar mb-16">
    <label class="admin-filter-field admin-filter-search">
        <span>Tìm đơn hàng</span>
        <input type="search" name="q" class="form-control" value="<c:out value='${keyword}'/>"
               placeholder="Mã đơn, người nhận, SĐT hoặc tài khoản">
    </label>
    <label class="admin-filter-field">
        <span>Trạng thái</span>
        <select name="status" class="form-control">
            <option value="">Tất cả trạng thái</option>
            <option value="PENDING" ${statusFilter eq 'PENDING' ? 'selected' : ''}>Chờ xác nhận</option>
            <option value="COMPLETED" ${statusFilter eq 'COMPLETED' ? 'selected' : ''}>Hoàn thành</option>
            <option value="CANCELLED" ${statusFilter eq 'CANCELLED' ? 'selected' : ''}>Đã hủy</option>
        </select>
    </label>
    <%@ include file="date-filter-fields.jspf" %>
    <button type="submit" class="btn btn-primary">Lọc</button>
    <a href="${ctx}/admin/orders" class="btn btn-outline">Đặt lại</a>
</form>

<c:choose>
    <c:when test="${not empty filterError}">
        <p class="panel-card" role="alert"><c:out value="${filterError}"/></p>
    </c:when>
    <c:otherwise>
        <p class="text-muted">${totalOrders} đơn hàng phù hợp</p>
        <div class="panel-card admin-table-card">
            <div class="table-wrap">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Mã đơn</th><th>Khách hàng</th><th>Ngày đặt</th>
                            <th class="text-right">Tổng tiền</th><th>Trạng thái</th>
                            <th class="text-right">Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="o" items="${orders}">
                            <c:url var="detailUrl" value="/admin/orders">
                                <c:param name="id" value="${o.id}"/>
                                <c:param name="status" value="${statusFilter}"/>
                                <c:param name="q" value="${keyword}"/>
                                <c:param name="from" value="${fromDate}"/>
                                <c:param name="to" value="${toDate}"/>
                                <c:param name="page" value="${currentPage}"/>
                            </c:url>
                            <tr>
                                <td>
                                    <a href="<c:out value='${detailUrl}'/>"><strong><c:out value="${o.orderCode}"/></strong></a>
                                    <div class="text-muted"><c:out value="${o.paymentMethodLabel}"/></div>
                                </td>
                                <td>
                                    <strong><c:out value="${o.receiverName}"/></strong>
                                    <div class="text-muted"><c:out value="${o.receiverPhone}"/> &middot; @<c:out value="${o.username}"/></div>
                                </td>
                                <td><fmt:formatDate value="${o.createdAt}" pattern="dd/MM/yyyy HH:mm"/></td>
                                <td class="text-right"><fmt:formatNumber value="${o.totalAmount}"/> đ</td>
                                <td><span class="badge ${o.statusBadgeClass}"><c:out value="${o.statusLabel}"/></span></td>
                                <td class="text-right">
                                    <a href="<c:out value='${detailUrl}'/>" class="btn btn-outline btn-sm">Chi tiết</a>
                                    <c:if test="${o.status eq 'PENDING'}">
                                        <form action="${ctx}/admin/orders" method="post" class="inline-form">
                                            <input type="hidden" name="csrfToken" value="${adminCsrfToken}">
                                            <input type="hidden" name="orderId" value="${o.id}">
                                            <input type="hidden" name="status" value="COMPLETED">
                                            <%@ include file="order-list-fields.jspf" %>
                                            <button type="submit" class="btn btn-primary btn-sm">Hoàn thành</button>
                                        </form>
                                    </c:if>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty orders}">
                            <tr><td colspan="6" class="text-muted admin-table-empty">Chưa có đơn hàng phù hợp.</td></tr>
                        </c:if>
                    </tbody>
                </table>
            </div>
        </div>

        <c:if test="${totalPages gt 1}">
            <nav class="pagination" aria-label="Phân trang đơn hàng">
                <c:set var="pageNumbers" value="${currentPage - 1},${currentPage},${currentPage + 1}"/>
                <c:forEach var="number" items="${pageNumbers}">
                    <c:choose>
                        <c:when test="${number eq currentPage}">
                            <span>Trang ${currentPage} / ${totalPages}</span>
                        </c:when>
                        <c:when test="${number ge 1 and number le totalPages}">
                            <c:url var="pageUrl" value="/admin/orders">
                                <c:param name="status" value="${statusFilter}"/>
                                <c:param name="q" value="${keyword}"/>
                                <c:param name="from" value="${fromDate}"/>
                                <c:param name="to" value="${toDate}"/>
                                <c:param name="page" value="${number}"/>
                            </c:url>
                            <a href="<c:out value='${pageUrl}'/>">${number lt currentPage ? 'Trước' : 'Sau'}</a>
                        </c:when>
                    </c:choose>
                </c:forEach>
            </nav>
        </c:if>
    </c:otherwise>
</c:choose>

<%@ include file="../common/admin-layout-bottom.jsp" %>
