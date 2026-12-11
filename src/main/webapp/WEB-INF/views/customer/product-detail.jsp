<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="../common/header.jsp" %>

<c:choose>
    <c:when test="${product.externalImage}">
        <c:set var="detailImg" value="${product.imageUrl}"/>
    </c:when>
    <c:otherwise>
        <c:set var="detailImg" value="${ctx}/${product.imageUrl}"/>
    </c:otherwise>
</c:choose>

<div class="breadcrumb">
    <a href="${ctx}/home">Trang chủ</a>
    <span>/</span>
    <a href="${ctx}/products">Sản phẩm</a>
    <span>/</span>
    <a href="${ctx}/products?category=${product.categoryId}"><c:out value="${product.categoryName}"/></a>
    <span>/</span>
    <strong><c:out value="${product.name}"/></strong>
</div>

<div class="panel-card" style="padding:28px;margin-bottom:36px;">
    <div class="detail-grid" style="margin-bottom:0;">
        <div class="detail-gallery">
            <img src="<c:out value='${detailImg}'/>" alt="<c:out value='${product.name}'/>">
        </div>

        <div>
            <span class="badge badge-primary"><c:out value="${product.categoryName}"/></span>
            <h1 class="detail-title"><c:out value="${product.name}"/></h1>
            <p style="color:var(--text-secondary);margin:0;"><c:out value="${product.shortDescription}"/></p>

            <div class="detail-price">
                <fmt:formatNumber value="${product.price}" type="number" groupingUsed="true"/> đ
                <span style="font-size:15px;font-weight:400;color:var(--text-muted);">/ <c:out value="${product.unit}"/></span>
            </div>

            <div class="spec-list">
                <div class="spec-item"><span>Mã sản phẩm (SKU):</span> <strong><c:out value="${product.sku}"/></strong></div>
                <div class="spec-item"><span>Thương hiệu:</span> <strong><c:out value="${empty product.brand ? 'Đang cập nhật' : product.brand}"/></strong></div>
                <div class="spec-item"><span>Đơn vị tính:</span> <strong><c:out value="${product.unit}"/></strong></div>
                <div class="spec-item">
                    <span>Tình trạng kho:</span>
                    <c:choose>
                        <c:when test="${product.stock > 0}">
                            <strong style="color:var(--success-text);">Còn ${product.stock} <c:out value="${product.unit}"/></strong>
                        </c:when>
                        <c:otherwise>
                            <strong style="color:var(--danger-text);">Tạm hết hàng</strong>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>

            <form action="${ctx}/cart" method="post" data-cart-add>
                <input type="hidden" name="productId" value="${product.id}">
                <input type="hidden" name="returnTo" value="${ctx}/product?id=${product.id}">

                <div style="display:flex;align-items:center;gap:14px;flex-wrap:wrap;margin-bottom:18px;">
                    <label for="qtyInput" style="font-weight:600;font-size:14px;">Số lượng:</label>
                    <div class="qty-control">
                        <button type="button" data-qty-step="-1" aria-label="Giảm">&minus;</button>
                        <input type="number" id="qtyInput" name="quantity" value="1" min="1"
                               max="${product.stock > 0 ? product.stock : 1}">
                        <button type="button" data-qty-step="1" aria-label="Tăng">+</button>
                    </div>
                </div>

                <div style="display:flex;gap:12px;flex-wrap:wrap;">
                    <button type="submit" name="action" value="add" class="btn btn-primary btn-lg"
                            <c:if test="${product.stock le 0}">disabled</c:if>>
                        + Thêm vào giỏ hàng
                    </button>
                    <button type="submit" name="action" value="buyNow" class="btn btn-accent btn-lg"
                            <c:if test="${product.stock le 0}">disabled</c:if>>
                        Mua ngay
                    </button>
                </div>
            </form>

            <div style="margin-top:26px;padding-top:20px;border-top:1px solid var(--border-color);">
                <h3 style="margin:0 0 10px;font-size:16px;">Mô tả chi tiết sản phẩm</h3>
                <p style="margin:0;color:var(--text-secondary);white-space:pre-line;">
                    <c:out value="${empty product.description ? product.shortDescription : product.description}"/>
                </p>
            </div>
        </div>
    </div>
</div>

<c:if test="${not empty relatedProducts}">
    <section class="section-block" style="margin-bottom:0;">
        <div class="section-header">
            <div>
                <h2 class="section-title">Sản phẩm cùng danh mục</h2>
                <p class="section-subtitle">Gợi ý thêm các sản phẩm liên quan cho bạn</p>
            </div>
            <a href="${ctx}/products?category=${product.categoryId}" class="btn btn-outline btn-sm">Xem danh mục &rarr;</a>
        </div>
        <div class="product-grid">
            <c:forEach var="item" items="${relatedProducts}">
                <c:set var="cardProduct" value="${item}" scope="request"/>
                <jsp:include page="../common/product-card.jsp"/>
            </c:forEach>
        </div>
    </section>
</c:if>

<%@ include file="../common/footer.jsp" %>
