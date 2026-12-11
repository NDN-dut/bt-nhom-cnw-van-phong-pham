<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="../common/header.jsp" %>

<h1 class="section-title mb-16">Liên hệ với <c:out value="${storeInfo.name}"/></h1>
<c:if test="${param.sent eq '1' and not empty sessionScope.contactReceipt}">
    <div class="panel-card contact-receipt" role="status">
        <h2>Đã nhận yêu cầu của bạn</h2>
        <p>Mã yêu cầu <strong><c:out value="${sessionScope.contactReceipt}"/></strong></p>
        <p>Hãy lưu mã này để cung cấp khi trao đổi với cửa hàng.</p>
    </div>
</c:if>
<div class="two-col-layout">
    <section class="panel-card">
        <h2>Gửi yêu cầu hỗ trợ</h2>
        <form action="${ctx}/contact" method="post">
            <input type="hidden" name="csrfToken" value="${publicCsrfToken}">
            <input type="hidden" name="requestId" value="${contactRequestId}">
            <div class="form-row">
                <div class="form-group"><label for="contactName" class="form-label">Họ tên *</label><input id="contactName" name="fullName" class="form-control" maxlength="100" required value="<c:out value='${contactForm.fullName}'/>" autocomplete="name"></div>
                <div class="form-group"><label for="contactEmail" class="form-label">Email *</label><input id="contactEmail" name="email" type="email" class="form-control" maxlength="120" required value="<c:out value='${contactForm.email}'/>" autocomplete="email"></div>
            </div>
            <div class="form-group"><label for="contactPhone" class="form-label">Số điện thoại</label><input id="contactPhone" name="phone" type="tel" class="form-control" maxlength="15" value="<c:out value='${contactForm.phone}'/>" autocomplete="tel"></div>
            <div class="form-group"><label for="contactSubject" class="form-label">Chủ đề *</label><input id="contactSubject" name="subject" class="form-control" maxlength="180" required value="<c:out value='${contactForm.subject}'/>"></div>
            <div class="form-group"><label for="contactMessage" class="form-label">Nội dung *</label><textarea id="contactMessage" name="message" class="form-control" rows="7" maxlength="5000" required><c:out value="${contactForm.message}"/></textarea></div>
            <button type="submit" class="btn btn-primary">Gửi yêu cầu</button>
        </form>
    </section>
    <aside class="panel-card store-contact">
        <h2>Thông tin cửa hàng</h2>
        <dl>
            <dt>Địa chỉ</dt><dd><c:out value="${storeInfo.address}"/></dd>
            <dt>Điện thoại</dt><dd><a href="tel:<c:out value='${storeInfo.phone}'/>"><c:out value="${storeInfo.phone}"/></a></dd>
            <dt>Email</dt><dd><a href="mailto:<c:out value='${storeInfo.email}'/>"><c:out value="${storeInfo.email}"/></a></dd>
            <dt>Giờ hoạt động</dt><dd><c:out value="${storeInfo.hours}"/></dd>
        </dl>
        <a href="${ctx}/faq">Xem câu hỏi thường gặp →</a>
    </aside>
</div>
<%@ include file="../common/footer.jsp" %>
