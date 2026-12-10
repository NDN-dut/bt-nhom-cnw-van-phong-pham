<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="../common/header.jsp" %>

<div class="section-header">
    <div>
        <h1 class="section-title">Giỏ hàng của bạn</h1>
        <p class="section-subtitle">Kiểm tra lại sản phẩm và điều chỉnh số lượng trước khi đặt hàng</p>
    </div>
    <a href="${ctx}/products" class="btn btn-outline btn-sm">&larr; Tiếp tục mua sắm</a>
</div>

<c:choose>
    <c:when test="${empty cartItems}">
        <div class="empty-state">
            <h3>Giỏ hàng đang trống</h3>
            <p>Hãy chọn thêm bút viết, sổ tay, giấy in hoặc dụng cụ văn phòng bạn cần nhé.</p>
            <a href="${ctx}/products" class="btn btn-primary btn-lg">Khám phá sản phẩm ngay</a>
        </div>
    </c:when>
    <c:otherwise>
        <div class="two-col-layout">
            <div class="panel-card" style="padding:0;">
                <div class="table-wrap">
                    <table class="data-table">
                        <thead>
                        <tr>
                            <th>Sản phẩm</th>
                            <th class="text-right">Đơn giá</th>
                            <th>Số lượng</th>
                            <th class="text-right">Thành tiền</th>
                            <th></th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach var="ci" items="${cartItems}">
                            <c:choose>
                                <c:when test="${ci.product.externalImage}">
                                    <c:set var="thumbUrl" value="${ci.product.imageUrl}"/>
                                </c:when>
                                <c:otherwise>
                                    <c:set var="thumbUrl" value="${ctx}/${ci.product.imageUrl}"/>
                                </c:otherwise>
                            </c:choose>
                            <tr>
                                <td>
                                    <div style="display:flex;align-items:center;gap:12px;">
                                        <img src="<c:out value='${thumbUrl}'/>" alt="<c:out value='${ci.product.name}'/>" class="thumb-sm">
                                        <div>
                                            <a href="${ctx}/product?id=${ci.product.id}" style="font-weight:600;color:var(--text-primary);">
                                                <c:out value="${ci.product.name}"/>
                                            </a>
                                            <div class="text-muted" style="font-size:12.5px;">
                                                SKU: <c:out value="${ci.product.sku}"/> &middot; Kho còn: ${ci.product.stock}
                                            </div>
                                        </div>
                                    </div>
                                </td>
                                <td class="text-right" style="white-space:nowrap;">
                                    <fmt:formatNumber value="${ci.product.price}" type="number" groupingUsed="true"/> đ
                                </td>
                                <td>
                                    <form action="${ctx}/cart" method="post" class="inline-form">
                                        <input type="hidden" name="action" value="update">
                                        <input type="hidden" name="productId" value="${ci.product.id}">
                                        <input type="number" name="quantity" value="${ci.quantity}"
                                               min="1" max="${ci.product.stock}" class="form-control"
                                               style="width:72px;padding:6px 8px;text-align:center;">
                                        <button type="submit" class="btn btn-outline btn-sm">Cập nhật</button>
                                    </form>
                                </td>
                                <td class="text-right" style="font-weight:700;color:var(--brand-primary);white-space:nowrap;">
                                    <fmt:formatNumber value="${ci.lineTotal}" type="number" groupingUsed="true"/> đ
                                </td>
                                <td class="text-right">
                                    <form action="${ctx}/cart" method="post">
                                        <input type="hidden" name="action" value="remove">
                                        <input type="hidden" name="productId" value="${ci.product.id}">
                                        <button type="submit" class="btn btn-sm" style="color:var(--danger-text);background:transparent;">Xóa</button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
                <div style="padding:14px 18px;border-top:1px solid var(--border-color);display:flex;justify-content:space-between;align-items:center;">
                    <form action="${ctx}/cart" method="post" data-confirm="Bạn chắc chắn muốn xóa toàn bộ sản phẩm trong giỏ hàng?">
                        <input type="hidden" name="action" value="clear">
                        <button type="submit" class="btn btn-outline btn-sm" style="color:var(--danger-text);">Xóa toàn bộ giỏ</button>
                    </form>
                    <a href="${ctx}/products" class="btn btn-outline btn-sm">+ Thêm sản phẩm khác</a>
                </div>
            </div>

            <aside class="panel-card">
                <h2 style="margin:0 0 14px;font-size:18px;font-family:Georgia,serif;">Tóm tắt đơn hàng</h2>
                <div class="summary-row">
                    <span>Tổng số lượng</span>
                    <strong>${sessionScope.cartCount} sản phẩm</strong>
                </div>
                <div class="summary-row">
                    <span>Tạm tính</span>
                    <span><fmt:formatNumber value="${cartTotal}" type="number" groupingUsed="true"/> đ</span>
                </div>
                <div class="summary-row">
                    <span>Phí giao hàng</span>
                    <span style="color:var(--success-text);font-weight:600;">Miễn phí nội thành</span>
                </div>
                <div class="summary-row summary-row-total">
                    <span>Tổng thanh toán</span>
                    <span><fmt:formatNumber value="${cartTotal}" type="number" groupingUsed="true"/> đ</span>
                </div>

                <a href="${ctx}/checkout" class="btn btn-primary btn-lg btn-block mt-20">
                    Tiến hành đặt hàng &rarr;
                </a>
                <c:if test="${empty sessionScope.currentUser}">
                    <p class="form-hint" style="text-align:center;margin-top:10px;">
                        Bạn sẽ được chuyển sang trang đăng nhập trước khi hoàn tất đặt hàng.
                    </p>
                </c:if>
            </aside>
        </div>
    </c:otherwise>
</c:choose>

<%@ include file="../common/footer.jsp" %>
