<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="../common/header.jsp" %>

<div class="breadcrumb">
    <a href="${ctx}/home">Trang chủ</a>
    <span>/</span>
    <a href="${ctx}/products">Sản phẩm</a>
    <c:if test="${not empty selectedCategory}">
        <span>/</span>
        <strong><c:out value="${selectedCategory.name}"/></strong>
    </c:if>
</div>

<div class="catalog-layout">
    <aside class="panel-card">
        <div class="filter-section">
            <h3 class="filter-heading">Danh mục</h3>
            <ul class="filter-list">
                <li>
                    <a href="${ctx}/products<c:if test='${not empty keyword}'>?q=<c:out value='${keyword}'/></c:if>"
                       class="${empty categoryId ? 'active' : ''}">
                        <span>Tất cả sản phẩm</span>
                    </a>
                </li>
                <c:forEach var="cat" items="${navCategories}">
                    <li>
                        <a href="${ctx}/products?category=${cat.id}<c:if test='${not empty keyword}'>&amp;q=<c:out value='${keyword}'/></c:if>"
                           class="${categoryId eq cat.id ? 'active' : ''}">
                            <span><c:out value="${cat.name}"/></span>
                            <span class="text-muted" style="font-size:12px;">(${cat.productCount})</span>
                        </a>
                    </li>
                </c:forEach>
            </ul>
        </div>

        <div class="filter-section">
            <h3 class="filter-heading">Lọc theo khoảng giá</h3>
            <form action="${ctx}/products" method="get">
                <c:if test="${not empty categoryId}">
                    <input type="hidden" name="category" value="${categoryId}">
                </c:if>
                <c:if test="${not empty keyword}">
                    <input type="hidden" name="q" value="<c:out value='${keyword}'/>">
                </c:if>
                <c:if test="${not empty sort}">
                    <input type="hidden" name="sort" value="<c:out value='${sort}'/>">
                </c:if>

                <div class="form-group">
                    <label class="form-label" for="minPrice">Giá từ (VNĐ)</label>
                    <input type="number" id="minPrice" name="minPrice" class="form-control"
                           min="0" step="1000" value="${minPrice}" placeholder="VD: 20000">
                </div>
                <div class="form-group">
                    <label class="form-label" for="maxPrice">Đến (VNĐ)</label>
                    <input type="number" id="maxPrice" name="maxPrice" class="form-control"
                           min="0" step="1000" value="${maxPrice}" placeholder="VD: 150000">
                </div>
                <div style="display:flex;gap:8px;">
                    <button type="submit" class="btn btn-primary btn-sm" style="flex:1;">Áp dụng</button>
                    <a href="${ctx}/products" class="btn btn-outline btn-sm">Đặt lại</a>
                </div>
            </form>
        </div>
    </aside>

    <section>
        <div class="panel-card mb-16" style="padding:14px 18px;">
            <div class="toolbar-bar" style="margin-bottom:0;">
                <div>
                    <strong style="font-size:16px;">
                        <c:choose>
                            <c:when test="${not empty selectedCategory}">
                                <c:out value="${selectedCategory.name}"/>
                            </c:when>
                            <c:when test="${not empty keyword}">
                                Kết quả cho "<c:out value="${keyword}"/>"
                            </c:when>
                            <c:otherwise>Tất cả sản phẩm</c:otherwise>
                        </c:choose>
                    </strong>
                    <span class="text-muted" style="font-size:13.5px;margin-left:8px;">
                        (${totalProducts} sản phẩm)
                    </span>
                </div>

                <form action="${ctx}/products" method="get" class="inline-form">
                    <c:if test="${not empty categoryId}"><input type="hidden" name="category" value="${categoryId}"></c:if>
                    <c:if test="${not empty keyword}"><input type="hidden" name="q" value="<c:out value='${keyword}'/>"></c:if>
                    <c:if test="${not empty minPrice}"><input type="hidden" name="minPrice" value="${minPrice}"></c:if>
                    <c:if test="${not empty maxPrice}"><input type="hidden" name="maxPrice" value="${maxPrice}"></c:if>

                    <label for="sortSelect" style="font-size:13.5px;color:var(--text-secondary);">Sắp xếp:</label>
                    <select id="sortSelect" name="sort" class="form-control" style="width:auto;padding:7px 10px;" onchange="this.form.submit()">
                        <option value="" ${empty sort ? 'selected' : ''}>Nổi bật &amp; Mới nhất</option>
                        <option value="price_asc" ${sort eq 'price_asc' ? 'selected' : ''}>Giá tăng dần</option>
                        <option value="price_desc" ${sort eq 'price_desc' ? 'selected' : ''}>Giá giảm dần</option>
                        <option value="name_asc" ${sort eq 'name_asc' ? 'selected' : ''}>Tên A &rarr; Z</option>
                    </select>
                </form>
            </div>
        </div>

        <c:choose>
            <c:when test="${empty products}">
                <div class="empty-state">
                    <h3>Không tìm thấy sản phẩm phù hợp</h3>
                    <p>Hãy thử thay đổi từ khóa tìm kiếm, danh mục hoặc khoảng giá.</p>
                    <a href="${ctx}/products" class="btn btn-primary">Xem tất cả sản phẩm</a>
                </div>
            </c:when>
            <c:otherwise>
                <div class="product-grid product-grid-3">
                    <c:forEach var="item" items="${products}">
                        <c:set var="cardProduct" value="${item}" scope="request"/>
                        <jsp:include page="../common/product-card.jsp"/>
                    </c:forEach>
                </div>

                <c:if test="${totalPages > 1}">
                    <nav class="pagination" aria-label="Phân trang sản phẩm">
                        <c:forEach var="pNum" begin="1" end="${totalPages}">
                            <c:url var="pageUrl" value="/products">
                                <c:param name="page" value="${pNum}"/>
                                <c:if test="${not empty categoryId}"><c:param name="category" value="${categoryId}"/></c:if>
                                <c:if test="${not empty keyword}"><c:param name="q" value="${keyword}"/></c:if>
                                <c:if test="${not empty minPrice}"><c:param name="minPrice" value="${minPrice}"/></c:if>
                                <c:if test="${not empty maxPrice}"><c:param name="maxPrice" value="${maxPrice}"/></c:if>
                                <c:if test="${not empty sort}"><c:param name="sort" value="${sort}"/></c:if>
                            </c:url>
                            <a href="${pageUrl}" class="${pNum eq currentPage ? 'active' : ''}">${pNum}</a>
                        </c:forEach>
                    </nav>
                </c:if>
            </c:otherwise>
        </c:choose>
    </section>
</div>

<%@ include file="../common/footer.jsp" %>
