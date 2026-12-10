<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="../common/header.jsp" %>

<div class="section-header">
    <div>
        <h1 class="section-title">Lịch sử đơn hàng</h1>
        <p class="section-subtitle">Theo dõi trạng thái xử lý và chi tiết các đơn hàng bạn đã đặt</p>
    </div>
    <a href="${ctx}/products" class="btn btn-primary btn-sm">+ Mua thêm sản phẩm</a>
</div>

<c:choose>
    <c:when test="${empty orders}">
        <div class="empty-state">
            <h3>Bạn chưa có đơn hàng nào</h3>
            <p>Khám phá các sản phẩm văn phòng phẩm chính hãng và đặt đơn đầu tiên của bạn.</p>
            <a href="${ctx}/products" class="btn btn-primary">Mua sắm ngay</a>
        </div>
    </c:when>
    <c:otherwise>
        <div class="panel-card" style="padding:0;">
            <div class="table-wrap">
                <table class="data-table">
                    <thead>
                    <tr>
                        <th>Mã đơn hàng</th>
                        <th>Ngày đặt</th>
                        <th>Người nhận</th>
                        <th>Thanh toán</th>
                        <th class="text-right">Tổng tiền</th>
                        <th>Trạng thái</th>
                        <th></th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach var="o" items="${orders}">
                        <tr>
                            <td><strong><c:out value="${o.orderCode}"/></strong></td>
                            <td><fmt:formatDate value="${o.createdAt}" pattern="dd/MM/yyyy HH:mm"/></td>
                            <td>
                                <c:out value="${o.receiverName}"/><br>
                                <span class="text-muted" style="font-size:12.5px;"><c:out value="${o.receiverPhone}"/></span>
                            </td>
                            <td><c:out value="${o.paymentMethodLabel}"/></td>
                            <td class="text-right" style="font-weight:700;color:var(--brand-primary);">
                                <fmt:formatNumber value="${o.totalAmount}" type="number" groupingUsed="true"/> đ
                            </td>
                            <td>
                                <span class="badge ${o.statusBadgeClass}"><c:out value="${o.statusLabel}"/></span>
                            </td>
                            <td class="text-right">
                                <a href="${ctx}/orders?id=${o.id}" class="btn btn-outline btn-sm">Chi tiết</a>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </c:otherwise>
</c:choose>

<%@ include file="../common/footer.jsp" %>
