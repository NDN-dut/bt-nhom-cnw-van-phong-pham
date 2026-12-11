<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="../common/admin-layout-top.jsp" %>

<div class="panel-card mb-16" style="padding:14px 18px;">
    <form action="${ctx}/admin/users" method="get" style="display:flex;gap:10px;flex-wrap:wrap;align-items:center;">
        <input type="text" name="q" value="<c:out value='${keyword}'/>" class="form-control"
               style="max-width:320px;" placeholder="Tìm username, họ tên, email, SĐT...">
        <button type="submit" class="btn btn-primary btn-sm">Tìm kiếm</button>
        <a href="${ctx}/admin/users" class="btn btn-outline btn-sm">Đặt lại</a>
    </form>
</div>

<div class="panel-card" style="padding:0;">
    <div class="table-wrap">
        <table class="data-table">
            <thead>
            <tr>
                <th>Tài khoản</th>
                <th>Liên hệ</th>
                <th>Ngày tạo</th>
                <th>Trạng thái</th>
                <th class="text-right">Phân quyền &amp; Khóa/Mở</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="u" items="${users}">
                <tr>
                    <td>
                        <strong><c:out value="${u.fullName}"/></strong>
                        <div class="text-muted" style="font-size:12.5px;">
                            @<c:out value="${u.username}"/>
                            <c:if test="${u.id eq sessionScope.currentUser.id}">
                                <span class="badge badge-info" style="margin-left:4px;">Bạn</span>
                            </c:if>
                        </div>
                    </td>
                    <td>
                        <c:out value="${u.email}"/><br>
                        <span class="text-muted" style="font-size:12.5px;"><c:out value="${u.phone}"/></span>
                    </td>
                    <td><fmt:formatDate value="${u.createdAt}" pattern="dd/MM/yyyy"/></td>
                    <td>
                        <c:choose>
                            <c:when test="${u.active}"><span class="badge badge-success">Hoạt động</span></c:when>
                            <c:otherwise><span class="badge badge-danger">Bị khóa</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td class="text-right" style="white-space:nowrap;">
                        <c:choose>
                            <c:when test="${u.id eq sessionScope.currentUser.id}">
                                <span class="badge badge-primary">ADMIN (Đang đăng nhập)</span>
                            </c:when>
                            <c:otherwise>
                                <form action="${ctx}/admin/users" method="post" class="inline-form">
                                    <input type="hidden" name="csrfToken" value="${adminCsrfToken}">
                                    <input type="hidden" name="userId" value="${u.id}">
                                    <select name="role" class="form-control" style="width:auto;padding:5px 8px;font-size:13px;">
                                        <option value="CUSTOMER" ${u.role eq 'CUSTOMER' ? 'selected' : ''}>Khách hàng</option>
                                        <option value="ADMIN" ${u.role eq 'ADMIN' ? 'selected' : ''}>Quản trị (ADMIN)</option>
                                    </select>
                                    <select name="active" class="form-control" style="width:auto;padding:5px 8px;font-size:13px;">
                                        <option value="1" ${u.active ? 'selected' : ''}>Hoạt động</option>
                                        <option value="0" ${!u.active ? 'selected' : ''}>Khóa</option>
                                    </select>
                                    <button type="submit" class="btn btn-primary btn-sm">Lưu</button>
                                </form>
                            </c:otherwise>
                        </c:choose>
                    </td>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </div>
</div>

<%@ include file="../common/admin-layout-bottom.jsp" %>
