<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<fmt:setLocale value="vi_VN"/>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:choose>
    <c:when test="${cardProduct.externalImage}">
        <c:set var="imgSrc" value="${cardProduct.imageUrl}"/>
    </c:when>
    <c:otherwise>
        <c:set var="imgSrc" value="${ctx}/${cardProduct.imageUrl}"/>
    </c:otherwise>
</c:choose>
<article class="product-card ${param.compact eq 'true' ? 'product-card-compact' : ''}">
    <div class="product-card-media">
        <a href="${ctx}/product?id=${cardProduct.id}" class="product-thumb">
            <c:choose>
                <c:when test="${cardProduct.stock le 0}">
                    <span class="product-ribbon product-ribbon-out">Hết hàng</span>
                </c:when>
                <c:when test="${cardProduct.featured and param.compact ne 'true'}">
                    <span class="product-ribbon">Nổi bật</span>
                </c:when>
            </c:choose>
            <img src="<c:out value='${imgSrc}'/>" alt="<c:out value='${cardProduct.name}'/>" loading="lazy" decoding="async">
        </a>
        <c:if test="${param.compact eq 'true' and cardProduct.stock gt 0}">
            <form action="${ctx}/cart" method="post" class="product-quick-cart" data-cart-add>
                <input type="hidden" name="action" value="add">
                <input type="hidden" name="productId" value="${cardProduct.id}">
                <input type="hidden" name="returnTo" value="${ctx}/home">
                <button type="submit" class="cart-icon-button" title="Thêm vào giỏ hàng"
                        aria-label="Thêm <c:out value='${cardProduct.name}'/> vào giỏ hàng">
                    <svg viewBox="0 0 24 24" aria-hidden="true" focusable="false">
                        <path d="M14 20H6a2 2 0 0 1-2-2V8h16v4M8 8V6a4 4 0 0 1 8 0v2m2.5 7v6m-3-3h6"/>
                    </svg>
                </button>
            </form>
        </c:if>
    </div>
    <div class="product-body">
        <c:if test="${param.compact ne 'true'}">
        <div class="product-meta">
            <span><c:out value="${cardProduct.categoryName}"/></span>
            <span><c:out value="${cardProduct.brand}"/></span>
        </div>
        </c:if>
        <h3 class="product-title">
            <a href="${ctx}/product?id=${cardProduct.id}">
                <c:out value="${cardProduct.name}"/>
            </a>
        </h3>
        <c:if test="${param.compact ne 'true'}">
            <p class="product-short"><c:out value="${cardProduct.shortDescription}"/></p>
        </c:if>
        <div class="product-price-row">
            <span class="price-value"><fmt:formatNumber value="${cardProduct.price}" type="number" groupingUsed="true"/> đ</span>
            <c:if test="${param.compact ne 'true'}">
                <span class="price-unit">/ <c:out value="${cardProduct.unit}"/></span>
            </c:if>
        </div>
        <c:if test="${param.compact ne 'true'}">
        <form action="${ctx}/cart" method="post" data-cart-add>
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
        </c:if>
    </div>
</article>
