<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="../common/admin-layout-top.jsp" %>

<div class="panel-card mb-16">
    <div class="toolbar-bar" style="margin-bottom:0;">
        <form action="${ctx}/admin/products" method="get" style="display:flex;gap:10px;flex-wrap:wrap;align-items:center;">
            <input type="text" name="q" value="<c:out value='${keyword}'/>" class="form-control"
                   style="width:240px;" placeholder="Tìm tên SP, SKU, thương hiệu...">
            <select name="category" class="form-control" style="width:190px;">
                <option value="">-- Tất cả danh mục --</option>
                <c:forEach var="cat" items="${categories}">
                    <option value="${cat.id}" ${categoryId eq cat.id ? 'selected' : ''}>
                        <c:out value="${cat.name}"/>
                    </option>
                </c:forEach>
            </select>
            <select name="sort" class="form-control" style="width:180px;">
                <option value="" ${empty sort ? 'selected' : ''}>Mới nhất</option>
                <option value="stock_asc" ${sort eq 'stock_asc' ? 'selected' : ''}>Tồn kho ít nhất</option>
                <option value="price_asc" ${sort eq 'price_asc' ? 'selected' : ''}>Giá tăng dần</option>
                <option value="price_desc" ${sort eq 'price_desc' ? 'selected' : ''}>Giá giảm dần</option>
            </select>
            <button type="submit" class="btn btn-outline">Lọc</button>
            <a href="${ctx}/admin/products" class="btn btn-outline">Đặt lại</a>
        </form>

        <a href="${ctx}/admin/products?action=create" class="btn btn-primary">+ Thêm sản phẩm mới</a>
    </div>
</div>

<div class="panel-card" style="padding:0;">
    <div class="table-wrap">
        <table class="data-table">
            <thead>
            <tr>
                <th>Sản phẩm</th>
                <th>Danh mục</th>
                <th class="text-right">Giá bán</th>
                <th class="text-right">Tồn kho</th>
                <th>Trạng thái</th>
                <th class="text-right">Thao tác</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="p" items="${products}">
                <c:choose>
                    <c:when test="${p.externalImage}">
                        <c:set var="pThumb" value="${p.imageUrl}"/>
                    </c:when>
                    <c:otherwise>
                        <c:set var="pThumb" value="${ctx}/${p.imageUrl}"/>
                    </c:otherwise>
                </c:choose>
                <tr>
                    <td>
                        <div style="display:flex;align-items:center;gap:12px;">
                            <img src="<c:out value='${pThumb}'/>" alt="<c:out value='${p.name}'/>" class="thumb-sm">
                            <div>
                                <strong><c:out value="${p.name}"/></strong>
                                <div class="text-muted" style="font-size:12.5px;">
                                    SKU: <code><c:out value="${p.sku}"/></code>
                                    <c:if test="${not empty p.brand}"> &middot; <c:out value="${p.brand}"/></c:if>
                                </div>
                            </div>
                        </div>
                    </td>
                    <td><c:out value="${p.categoryName}"/></td>
                    <td class="text-right" style="font-weight:700;white-space:nowrap;">
                        <fmt:formatNumber value="${p.price}" type="number" groupingUsed="true"/> đ
                    </td>
                    <td class="text-right">
                        <span class="badge ${p.stock le 0 ? 'badge-danger' : (p.stock le 10 ? 'badge-warning' : 'badge-neutral')}">
                            ${p.stock} <c:out value="${p.unit}"/>
                        </span>
                    </td>
                    <td>
                        <c:choose>
                            <c:when test="${p.active}"><span class="badge badge-success">Đang bán</span></c:when>
                            <c:otherwise><span class="badge badge-neutral">Đang ẩn</span></c:otherwise>
                        </c:choose>
                        <c:if test="${p.featured}">
                            <span class="badge badge-info" style="margin-left:4px;">Nổi bật</span>
                        </c:if>
                    </td>
                    <td class="text-right" style="white-space:nowrap;">
                        <a href="${ctx}/admin/products?action=edit&amp;id=${p.id}" class="btn btn-outline btn-sm">Sửa</a>
                        <form action="${ctx}/admin/products" method="post" style="display:inline;"
                              data-confirm="Bạn chắc chắn muốn xóa sản phẩm này?">
                            <input type="hidden" name="csrfToken" value="${adminCsrfToken}">
                            <input type="hidden" name="action" value="delete">
                            <input type="hidden" name="id" value="${p.id}">
                            <button type="submit" class="btn btn-sm" style="color:var(--danger-text);background:transparent;">Xóa</button>
                        </form>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty products}">
                <tr><td colspan="6" class="text-muted" style="text-align:center;padding:28px;">Không có sản phẩm nào phù hợp.</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>

<c:if test="${totalPages > 1}">
    <nav class="pagination">
        <c:forEach var="pNum" begin="1" end="${totalPages}">
            <c:url var="pageUrl" value="/admin/products">
                <c:param name="page" value="${pNum}"/>
                <c:if test="${not empty categoryId}"><c:param name="category" value="${categoryId}"/></c:if>
                <c:if test="${not empty keyword}"><c:param name="q" value="${keyword}"/></c:if>
                <c:if test="${not empty sort}"><c:param name="sort" value="${sort}"/></c:if>
            </c:url>
            <a href="${pageUrl}" class="${pNum eq currentPage ? 'active' : ''}">${pNum}</a>
        </c:forEach>
    </nav>
</c:if>

<%@ include file="../common/admin-layout-bottom.jsp" %>
