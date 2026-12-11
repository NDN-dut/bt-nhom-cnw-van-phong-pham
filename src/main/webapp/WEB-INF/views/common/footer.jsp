<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
    </div>
</main>

<footer class="site-footer">
    <div class="container">
        <div class="footer-grid">
            <section class="footer-support" aria-labelledby="footer-support-title">
                <h2 id="footer-support-title" class="footer-title">Bạn cần hỗ trợ?</h2>
                <p class="footer-description">Kết nối với SNN khi bạn cần tư vấn sản phẩm hoặc hỗ trợ đơn hàng.</p>
                <ul class="footer-contact-list">
                    <li>
                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M20 10c0 6-8 12-8 12S4 16 4 10a8 8 0 1 1 16 0Z"/><circle cx="12" cy="10" r="2.5"/></svg>
                        <span><c:out value="${storeInfo.address}"/></span>
                    </li>
                    <li>
                        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="m7 3 3 5-2 2a15 15 0 0 0 6 6l2-2 5 3-1 4C10 22 2 14 3 4Z"/></svg>
                        <a href="tel:<c:out value='${fn:replace(storeInfo.phone," ","")}'/>"><c:out value="${storeInfo.phone}"/></a>
                    </li>
                    <li>
                        <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg>
                        <span><c:out value="${storeInfo.hours}"/></span>
                    </li>
                    <li>
                        <svg viewBox="0 0 24 24" aria-hidden="true"><rect x="3" y="5" width="18" height="14" rx="2"/><path d="m3 6 9 7 9-7"/></svg>
                        <a href="mailto:<c:out value='${storeInfo.email}'/>"><c:out value="${storeInfo.email}"/></a>
                    </li>
                </ul>
            </section>
            <nav aria-labelledby="footer-explore-title">
                <h2 id="footer-explore-title" class="footer-title">Về SNN</h2>
                <ul class="footer-links">
                    <li><a href="${pageContext.request.contextPath}/about">Giới thiệu</a></li>
                    <li><a href="${pageContext.request.contextPath}/blogs">Góc chia sẻ</a></li>
                    <li><a href="${pageContext.request.contextPath}/products">Tất cả sản phẩm</a></li>
                    <li><a href="${pageContext.request.contextPath}/contact">Liên hệ cửa hàng</a></li>
                </ul>
            </nav>
            <nav aria-labelledby="footer-categories-title">
                <h2 id="footer-categories-title" class="footer-title">Danh mục sản phẩm</h2>
                <ul class="footer-links">
                    <c:forEach var="cat" items="${navCategories}" end="4">
                        <li>
                            <a href="${pageContext.request.contextPath}/products?category=${cat.id}">
                                <c:out value="${cat.name}"/>
                            </a>
                        </li>
                    </c:forEach>
                    <c:if test="${empty navCategories}"><li><a href="${pageContext.request.contextPath}/products">Khám phá sản phẩm</a></li></c:if>
                </ul>
            </nav>
            <nav aria-labelledby="footer-account-title">
                <h2 id="footer-account-title" class="footer-title">Tài khoản của bạn</h2>
                <ul class="footer-links">
                    <li><a href="${pageContext.request.contextPath}/profile">Thông tin tài khoản</a></li>
                    <li><a href="${pageContext.request.contextPath}/orders">Lịch sử đơn hàng</a></li>
                    <li><a href="${pageContext.request.contextPath}/cart">Giỏ hàng</a></li>
                    <c:if test="${empty sessionScope.currentUser}"><li><a href="${pageContext.request.contextPath}/login">Đăng nhập / Đăng ký</a></li></c:if>
                </ul>
            </nav>
            <nav aria-labelledby="footer-guide-title">
                <h2 id="footer-guide-title" class="footer-title">Hướng dẫn &amp; hỗ trợ</h2>
                <ul class="footer-links">
                    <li><a href="${pageContext.request.contextPath}/shopping-guide">Hướng dẫn mua hàng</a></li>
                    <li><a href="${pageContext.request.contextPath}/shipping-returns">Giao hàng &amp; đổi trả</a></li>
                    <li><a href="${pageContext.request.contextPath}/faq">Câu hỏi thường gặp</a></li>
                </ul>
            </nav>
        </div>
        <div class="footer-bottom">
            <span>&copy; 2026 <c:out value="${storeInfo.name}"/>. Bảo lưu mọi quyền.</span>
            <span>Văn phòng phẩm cho học tập &amp; công việc</span>
        </div>
    </div>
</footer>
<c:if test="${empty requestScope.cartQuantity}">
    <%@ include file="cart-drawer.jspf" %>
</c:if>
<script src="${pageContext.request.contextPath}/assets/js/app.js?v=${initParam.assetVersion}"></script>
</body>
</html>
