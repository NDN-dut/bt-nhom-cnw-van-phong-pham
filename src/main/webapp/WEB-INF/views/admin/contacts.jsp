<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="../common/admin-layout-top.jsp" %>

<c:choose>
    <c:when test="${not empty contact}">
        <a href="${ctx}/admin/contacts" class="btn btn-outline btn-sm mb-16">← Danh sách yêu cầu</a>
        <div class="two-col-layout">
            <section class="panel-card">
                <h2><c:out value="${contact.subject}"/></h2>
                <p class="text-muted">Mã <c:out value="${contact.requestCode}"/> · <fmt:formatDate value="${contact.createdAt}" pattern="dd/MM/yyyy HH:mm"/></p>
                <dl class="store-contact">
                    <dt>Người gửi</dt><dd><c:out value="${contact.fullName}"/></dd>
                    <dt>Email</dt><dd><c:out value="${contact.email}"/></dd>
                    <dt>Điện thoại</dt><dd><c:out value="${contact.phone}"/></dd>
                </dl>
                <div class="plain-content"><c:out value="${contact.message}"/></div>
            </section>
            <aside class="panel-card">
                <h2>Xử lý yêu cầu</h2>
                <form action="${ctx}/admin/contacts" method="post">
                    <input type="hidden" name="csrfToken" value="${adminCsrfToken}">
                    <input type="hidden" name="id" value="${contact.id}">
                    <div class="form-group"><label for="contactStatus" class="form-label">Trạng thái</label>
                        <select id="contactStatus" name="status" class="form-control">
                            <option value="NEW" ${contact.status eq 'NEW' ? 'selected' : ''}>Mới nhận</option>
                            <option value="PROCESSING" ${contact.status eq 'PROCESSING' ? 'selected' : ''}>Đang xử lý</option>
                            <option value="RESOLVED" ${contact.status eq 'RESOLVED' ? 'selected' : ''}>Đã xử lý</option>
                        </select>
                    </div>
                    <div class="form-group"><label for="adminNote" class="form-label">Ghi chú nội bộ</label><textarea id="adminNote" name="adminNote" class="form-control" rows="7" maxlength="5000"><c:out value="${contact.adminNote}"/></textarea></div>
                    <button type="submit" class="btn btn-primary">Lưu xử lý</button>
                </form>
                <c:if test="${not empty contact.handlerName}"><p class="text-muted">Cập nhật bởi <c:out value="${contact.handlerName}"/></p></c:if>
                <c:if test="${not empty contact.resolvedAt}"><p class="text-muted">Hoàn tất lúc <fmt:formatDate value="${contact.resolvedAt}" pattern="dd/MM/yyyy HH:mm"/></p></c:if>
            </aside>
        </div>
    </c:when>
    <c:otherwise>
        <form action="${ctx}/admin/contacts" method="get" class="admin-filter-bar mb-16">
            <label class="admin-filter-field admin-filter-search"><span>Tìm yêu cầu</span><input name="q" type="search" class="form-control" placeholder="Mã yêu cầu, tên, email hoặc chủ đề" value="<c:out value='${keyword}'/>"></label>
            <label class="admin-filter-field"><span>Trạng thái</span><select name="status" class="form-control">
                <option value="">Tất cả</option>
                <option value="NEW" ${statusFilter eq 'NEW' ? 'selected' : ''}>Mới nhận</option>
                <option value="PROCESSING" ${statusFilter eq 'PROCESSING' ? 'selected' : ''}>Đang xử lý</option>
                <option value="RESOLVED" ${statusFilter eq 'RESOLVED' ? 'selected' : ''}>Đã xử lý</option>
            </select></label>
            <button type="submit" class="btn btn-primary">Lọc</button>
            <a href="${ctx}/admin/contacts" class="btn btn-outline">Đặt lại</a>
        </form>
        <p class="text-muted">${totalRequests} yêu cầu</p>
        <div class="panel-card admin-table-card table-wrap"><table class="data-table">
            <thead><tr><th>Mã yêu cầu</th><th>Người gửi</th><th>Chủ đề</th><th>Ngày gửi</th><th>Trạng thái</th><th></th></tr></thead>
            <tbody>
                <c:forEach var="row" items="${contacts}"><tr>
                    <td><c:out value="${row.requestCode}"/></td>
                    <td><c:out value="${row.fullName}"/><br><c:out value="${row.email}"/></td>
                    <td><c:out value="${row.subject}"/></td>
                    <td><fmt:formatDate value="${row.createdAt}" pattern="dd/MM/yyyy HH:mm"/></td>
                    <td><span class="badge ${row.status eq 'RESOLVED' ? 'badge-success' : 'badge-warning'}">${row.status eq 'NEW' ? 'Mới nhận' : row.status eq 'PROCESSING' ? 'Đang xử lý' : 'Đã xử lý'}</span></td>
                    <td><a class="btn btn-outline btn-sm" href="${ctx}/admin/contacts?id=${row.id}">Chi tiết</a></td>
                </tr></c:forEach>
                <c:if test="${empty contacts}"><tr><td colspan="6">Chưa có yêu cầu phù hợp.</td></tr></c:if>
            </tbody>
        </table></div>
        <c:set var="paginationPath" value="/admin/contacts"/>
        <%@ include file="../common/content-pagination.jspf" %>
    </c:otherwise>
</c:choose>
<%@ include file="../common/admin-layout-bottom.jsp" %>
