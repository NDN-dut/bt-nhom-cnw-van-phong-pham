<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
    </div>
</main>

<footer class="site-footer">
    <div class="container">
        <div class="footer-grid">
            <div>
                <h3 class="footer-title">Website Kinh Doanh Văn Phòng Phẩm</h3>
                <p style="margin:0 0 10px;font-size:14px;color:#b8c4d0;">
                    Đồ án môn Công nghệ Web (JSP / Servlet MVC &amp; MySQL).
                </p>
                <p style="margin:0;font-size:13.5px;color:#93a1af;">
                    Địa chỉ: 54 Nguyễn Lương Bằng, Liên Chiểu, Đà Nẵng<br>
                    Điện thoại: 0905 123 456 &middot; Email: lienhe@vanphongpham.local
                </p>
            </div>
            <div>
                <h4 class="footer-title">Danh mục nổi bật</h4>
                <ul class="footer-links">
                    <li><a href="${pageContext.request.contextPath}/products">Tất cả sản phẩm</a></li>
                    <c:forEach var="cat" items="${navCategories}" end="4">
                        <li>
                            <a href="${pageContext.request.contextPath}/products?category=${cat.id}">
                                <c:out value="${cat.name}"/>
                            </a>
                        </li>
                    </c:forEach>
                </ul>
            </div>
            <div>
                <h4 class="footer-title">Tài khoản &amp; Hỗ trợ</h4>
                <ul class="footer-links">
                    <li><a href="${pageContext.request.contextPath}/cart">Giỏ hàng của bạn</a></li>
                    <li><a href="${pageContext.request.contextPath}/orders">Tra cứu lịch sử đơn hàng</a></li>
                    <li><a href="${pageContext.request.contextPath}/profile">Quản lý hồ sơ cá nhân</a></li>
                    <li><a href="${pageContext.request.contextPath}/login">Đăng nhập / Đăng ký</a></li>
                </ul>
            </div>
        </div>
        <div class="footer-bottom">
            <span>&copy; 2026 Website Kinh Doanh Văn Phòng Phẩm &mdash; Đồ án Công nghệ Web (JSP / Servlet MVC &amp; MySQL).</span>
            <span>Hoạt động 08:00 &ndash; 20:00 mỗi ngày</span>
        </div>
    </div>
</footer>
<c:if test="${empty requestScope.cartQuantity}">
    <%@ include file="cart-drawer.jspf" %>
</c:if>
<script src="${pageContext.request.contextPath}/assets/js/app.js?v=${initParam.assetVersion}"></script>
</body>
</html>
