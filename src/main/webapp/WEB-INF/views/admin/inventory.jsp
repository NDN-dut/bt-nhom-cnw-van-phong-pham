<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="../common/admin-layout-top.jsp" %>

<c:choose>
    <c:when test="${not empty product}">
        <a href="${ctx}/admin/inventory" class="btn btn-outline btn-sm mb-16">&larr; Quay lại kho hàng</a>
        <section class="panel-card mb-16">
            <h2 class="admin-section-title"><c:out value="${product.name}"/></h2>
            <p><c:out value="${product.sku}"/> &middot; Tồn hiện tại <strong>${product.stock} <c:out value="${product.unit}"/></strong></p>
            <form action="${ctx}/admin/inventory" method="post" class="admin-filter-bar">
                <input type="hidden" name="csrfToken" value="${adminCsrfToken}">
                <input type="hidden" name="productId" value="${product.id}">
                <input type="hidden" name="requestId" value="${requestId}">
                <label class="admin-filter-field">
                    <span>Số lượng thay đổi</span>
                    <input type="number" name="amount" class="form-control" step="1" required aria-describedby="stock-help">
                </label>
                <label class="admin-filter-field admin-filter-search">
                    <span>Lý do</span>
                    <input type="text" name="reason" class="form-control" required maxlength="255">
                </label>
                <button type="submit" class="btn btn-primary">Cập nhật tồn kho</button>
            </form>
            <p id="stock-help" class="text-muted admin-field-hint">Nhập số dương để tăng tồn kho hoặc số âm để giảm.</p>
        </section>
    </c:when>
    <c:otherwise>
        <form action="${ctx}/admin/inventory" method="get" class="panel-card admin-filter-bar mb-16">
            <label class="admin-filter-field admin-filter-search">
                <span>Tìm sản phẩm</span>
                <input type="search" name="q" class="form-control" value="<c:out value='${keyword}'/>"
                       placeholder="Tên hoặc mã sản phẩm">
            </label>
            <label class="admin-filter-field">
                <span>Tình trạng kho</span>
                <select name="stock" class="form-control">
                    <option value="">Tất cả sản phẩm</option>
                    <option value="empty" ${stockFilter eq 'empty' ? 'selected' : ''}>Hết hàng</option>
                    <option value="low" ${stockFilter eq 'low' ? 'selected' : ''}>Sắp hết hàng (1–${lowStockThreshold})</option>
                </select>
            </label>
            <button type="submit" class="btn btn-primary">Lọc</button>
            <a href="${ctx}/admin/inventory" class="btn btn-outline">Đặt lại</a>
        </form>
        <div class="panel-card admin-table-card mb-16">
            <div class="table-wrap">
                <table class="data-table">
                    <thead>
                        <tr><th>Mã sản phẩm</th><th>Sản phẩm</th><th>Danh mục</th><th>Tồn kho</th><th></th></tr>
                    </thead>
                    <tbody>
                        <c:forEach var="row" items="${products}">
                            <tr>
                                <td><c:out value="${row.sku}"/></td>
                                <td><strong><c:out value="${row.name}"/></strong></td>
                                <td><c:out value="${row.categoryName}"/></td>
                                <td><span class="badge ${row.stock eq 0 ? 'badge-danger' : row.stock le lowStockThreshold ? 'badge-warning' : 'badge-neutral'}">${row.stock} <c:out value="${row.unit}"/></span></td>
                                <td class="text-right"><a href="${ctx}/admin/inventory?id=${row.id}" class="btn btn-outline btn-sm">Điều chỉnh</a></td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty products}">
                            <tr><td colspan="5" class="text-muted admin-table-empty">Chưa có sản phẩm phù hợp.</td></tr>
                        </c:if>
                    </tbody>
                </table>
            </div>
        </div>
        <c:if test="${totalPages gt 1}">
            <nav class="pagination" aria-label="Phân trang kho hàng">
                <c:set var="pageNumbers" value="${currentPage - 1},${currentPage},${currentPage + 1}"/>
                <c:forEach var="number" items="${pageNumbers}">
                    <c:choose>
                        <c:when test="${number eq currentPage}"><span>Trang ${currentPage} / ${totalPages}</span></c:when>
                        <c:when test="${number ge 1 and number le totalPages}">
                            <c:url var="pageUrl" value="/admin/inventory">
                                <c:param name="q" value="${keyword}"/>
                                <c:param name="stock" value="${stockFilter}"/>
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

<section id="stock-history" class="panel-card admin-table-card">
    <h2 class="admin-section-title admin-table-heading">Lịch sử tồn kho</h2>
    <div class="table-wrap">
        <table class="data-table">
            <thead>
                <tr><th>Thời gian</th><th>Sản phẩm</th><th>Thay đổi</th><th>Tồn trước → sau</th><th>Tài khoản</th><th>Lý do</th></tr>
            </thead>
            <tbody>
                <c:forEach var="movement" items="${movements}">
                    <tr>
                        <td><fmt:formatDate value="${movement.createdAt}" pattern="dd/MM/yyyy HH:mm:ss"/></td>
                        <td><c:out value="${movement.productSku}"/><br><c:out value="${movement.productName}"/></td>
                        <td><strong>${movement.change gt 0 ? '+' : ''}${movement.change}</strong></td>
                        <td>${movement.before} → ${movement.after}</td>
                        <td><c:out value="${movement.actor}"/></td>
                        <td><c:out value="${movement.reason}"/></td>
                    </tr>
                </c:forEach>
                <c:if test="${empty movements}">
                    <tr><td colspan="6" class="text-muted admin-table-empty">Chưa ghi nhận thay đổi tồn kho.</td></tr>
                </c:if>
            </tbody>
        </table>
    </div>
</section>

<c:if test="${historyPages gt 1}">
    <nav class="pagination" aria-label="Phân trang lịch sử tồn kho">
        <c:set var="historyNumbers" value="${historyPage - 1},${historyPage},${historyPage + 1}"/>
        <c:forEach var="number" items="${historyNumbers}">
            <c:choose>
                <c:when test="${number eq historyPage}"><span>Trang ${historyPage} / ${historyPages}</span></c:when>
                <c:when test="${number ge 1 and number le historyPages}">
                    <c:url var="historyUrl" value="/admin/inventory">
                        <c:param name="id" value="${product.id}"/>
                        <c:param name="q" value="${keyword}"/>
                        <c:param name="stock" value="${stockFilter}"/>
                        <c:param name="page" value="${currentPage}"/>
                        <c:param name="historyPage" value="${number}"/>
                    </c:url>
                    <a href="<c:out value='${historyUrl}'/>#stock-history">${number lt historyPage ? 'Trước' : 'Sau'}</a>
                </c:when>
            </c:choose>
        </c:forEach>
    </nav>
</c:if>

<%@ include file="../common/admin-layout-bottom.jsp" %>
