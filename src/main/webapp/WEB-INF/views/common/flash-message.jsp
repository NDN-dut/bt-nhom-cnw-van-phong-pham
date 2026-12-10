<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:if test="${not empty sessionScope.flashSuccess}">
    <div class="alert alert-success">
        <span><c:out value="${sessionScope.flashSuccess}"/></span>
    </div>
    <c:remove var="flashSuccess" scope="session"/>
</c:if>
<c:if test="${not empty sessionScope.flashError}">
    <div class="alert alert-error">
        <span><c:out value="${sessionScope.flashError}"/></span>
    </div>
    <c:remove var="flashError" scope="session"/>
</c:if>
<c:if test="${not empty requestScope.errorMessage}">
    <div class="alert alert-error">
        <span><c:out value="${requestScope.errorMessage}"/></span>
    </div>
</c:if>
