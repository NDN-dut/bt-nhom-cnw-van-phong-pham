<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:choose>
    <c:when test="${cardProduct.externalImage}">
        <c:set var="imgSrc" value="${cardProduct.imageUrl}"/>
    </c:when>
    <c:otherwise>
        <c:set var="imgSrc" value="${ctx}/${cardProduct.imageUrl}"/>
    </c:otherwise>
</c:choose>
<article class="product-card">
    <a href="${ctx}/product?id=${cardProduct.id}" class="product-thumb">
        <c:choose>
            <c:when test="${cardProduct.stock le 0}">
                <span class="product-ribbon product-ribbon-out">Hết hàng</span>
            </c:when>
            <c:when test="${cardProduct.featured}">
                <span class="product-ribbon">Nổi bật</span>
            </c:when>
        </c:choose>
        <img src="<c:out value='${imgSrc}'/>" alt="<c:out value='${cardProduct.name}'/>">
    </a>
    <div class="product-body">
        <div class="product-meta">
            <span><c:out value="${cardProduct.categoryName}"/></span>
            <span><c:out value="${cardProduct.brand}"/></span>
        </div>
        <h3 class="product-title">
            <a href="${ctx}/product?id=${cardProduct.id}">
                <c:out value="${cardProduct.name}"/>
            </a>
        </h3>
        <p class="product-short"><c:out value="${cardProduct.shortDescription}"/></p>
        <div class="product-price-row">
            <span class="price-value"><fmt:formatNumber value="${cardProduct.price}" type="number" groupingUsed="true"/> đ</span>
            <span class="price-unit">/ <c:out value="${cardProduct.unit}"/></span>
        </div>
        <form action="${ctx}/cart" method="post">
            <input type="hidden" name="action" value="add">
            <input type="hidden" name="productId" value="${cardProduct.id}">
            <input type="hidden" name="quantity" value="1">
            <c:choose>
                <c:when test="${pageTitle eq 'Trang chủ'}">
                    <input type="hidden" name="returnTo" value="${ctx}/home">
                </c:when>
                <c:otherwise>
                    <input type="hidden" name="returnTo" value="${ctx}/products<c:if test='${not empty categoryId}'>?category=${categoryId}</c:if>">
                </c:otherwise>
            </c:choose>
            <button type="submit" class="btn btn-primary btn-sm btn-block"
                    <c:if test="${cardProduct.stock le 0}">disabled</c:if>>
                <c:choose>
                    <c:when test="${cardProduct.stock le 0}">Tạm hết hàng</c:when>
                    <c:otherwise>+ Thêm vào giỏ</c:otherwise>
                </c:choose>
            </button>
        </form>
    </div>
</article>
