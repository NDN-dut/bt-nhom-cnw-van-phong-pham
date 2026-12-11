<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<fmt:setLocale value="vi_VN"/>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<div class="cart-drawer-result" data-cart-result="${cartQuantity}"
     data-error-message="<c:out value='${cartError}'/>" data-success-message="<c:out value='${cartSuccess}'/>">
    <c:choose>
        <c:when test="${empty cartItems}">
            <div class="cart-drawer-empty">
                <p>Giỏ hàng đang trống.</p>
                <a href="${ctx}/products" class="btn btn-outline">Xem sản phẩm</a>
            </div>
        </c:when>
        <c:otherwise>
            <ul class="cart-drawer-items" aria-label="Sản phẩm trong giỏ">
                <c:forEach var="item" items="${cartItems}">
                    <c:set var="product" value="${item.product}"/>
                    <c:set var="thumbUrl" value="${ctx}/${product.imageUrl}"/>
                    <c:if test="${product.externalImage}">
                        <c:set var="thumbUrl" value="${product.imageUrl}"/>
                    </c:if>
                    <li class="cart-drawer-item">
                        <a href="${ctx}/product?id=${product.id}" class="cart-drawer-thumb"
                           aria-label="Xem <c:out value='${product.name}'/>">
                            <img src="<c:out value='${thumbUrl}'/>" alt="" width="72" height="72">
                        </a>
                        <div class="cart-drawer-item-details">
                            <div class="cart-drawer-item-heading">
                                <a href="${ctx}/product?id=${product.id}"><c:out value="${product.name}"/></a>
                                <strong><fmt:formatNumber value="${item.lineTotal}" type="number"/> đ</strong>
                            </div>
                            <p class="cart-drawer-unit-price">
                                <fmt:formatNumber value="${product.price}" type="number"/> đ / <c:out value="${product.unit}"/>
                            </p>
                            <form action="${ctx}/cart" method="post" class="cart-drawer-actions" data-cart-item="${product.id}">
                                <input type="hidden" name="productId" value="${product.id}">
                                <div class="cart-drawer-stepper" role="group" aria-label="Số lượng <c:out value='${product.name}'/>">
                                    <button type="submit" name="action" value="decrease" aria-label="Giảm số lượng"
                                            <c:if test="${item.quantity le 1}">disabled</c:if>>&minus;</button>
                                    <span>${item.quantity}</span>
                                    <button type="submit" name="action" value="increase" aria-label="Tăng số lượng">+</button>
                                </div>
                                <button type="submit" name="action" value="remove" class="cart-icon-button cart-drawer-remove"
                                        aria-label="Xóa <c:out value='${product.name}'/> khỏi giỏ hàng">
                                    <svg viewBox="0 0 24 24" aria-hidden="true" focusable="false">
                                        <path d="M4 7h16m-14 0 1 13h10l1-13M9 7V4h6v3m-5 4v5m4-5v5"/>
                                    </svg>
                                </button>
                            </form>
                        </div>
                    </li>
                </c:forEach>
            </ul>
            <footer class="cart-drawer-summary">
                <div class="cart-drawer-total">
                    <span>Tạm tính</span>
                    <strong><fmt:formatNumber value="${cartTotal}" type="number"/> đ</strong>
                </div>
                <a href="${ctx}/checkout" class="btn btn-primary btn-lg btn-block cart-drawer-checkout">Thanh toán</a>
            </footer>
        </c:otherwise>
    </c:choose>
</div>
