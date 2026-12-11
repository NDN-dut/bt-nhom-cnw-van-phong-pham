<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="../common/admin-layout-top.jsp" %>

<c:choose>
    <c:when test="${not empty post}">
        <a href="${ctx}/admin/posts" class="btn btn-outline btn-sm mb-16">← Danh sách bài viết</a>
        <form action="${ctx}/admin/posts" method="post" enctype="multipart/form-data" class="panel-card">
            <input type="hidden" name="csrfToken" value="${adminCsrfToken}">
            <input type="hidden" name="id" value="${post.id}">
            <div class="form-group"><label for="postTitle" class="form-label">Tiêu đề *</label><input id="postTitle" name="title" class="form-control" maxlength="180" required value="<c:out value='${post.title}'/>"></div>
            <div class="form-group"><label for="postSlug" class="form-label">Đường dẫn</label><input id="postSlug" name="slug" class="form-control" maxlength="200" value="<c:out value='${post.slug}'/>"><p class="form-hint">Để trống để tạo từ tiêu đề.</p></div>
            <div class="form-group"><label for="postSummary" class="form-label">Mô tả ngắn *</label><textarea id="postSummary" name="summary" rows="3" class="form-control" maxlength="500" required><c:out value="${post.summary}"/></textarea></div>
            <div class="form-group"><label for="postContent" class="form-label">Nội dung *</label><textarea id="postContent" name="content" rows="15" class="form-control" maxlength="50000" required><c:out value="${post.content}"/></textarea><p class="form-hint">Viết mỗi đoạn trên một dòng và cách đoạn bằng một dòng trống. Thêm ## ở đầu dòng để tạo tiêu đề mục (ví dụ: ## Cách chọn bút).</p></div>
            <div class="form-row">
                <div class="form-group">
                    <label for="postCover" class="form-label">Ảnh bìa JPG hoặc PNG, tối đa 5 MB</label>
                    <input id="postCover" name="coverImage" type="file" accept=".jpg,.jpeg,.png" class="form-control">
                    <c:if test="${not empty post.coverImage}">
                        <img class="admin-post-preview" src="<c:out value='${ctx}/${post.coverImage}'/>" alt="Ảnh bìa hiện tại">
                        <label><input type="checkbox" name="removeCover" value="1"> Gỡ ảnh bìa hiện tại</label>
                    </c:if>
                </div>
                <div class="form-group"><label for="postStatus" class="form-label">Trạng thái</label>
                    <select id="postStatus" name="status" class="form-control">
                        <option value="DRAFT" ${post.status eq 'DRAFT' ? 'selected' : ''}>Nháp / Ẩn</option>
                        <option value="PUBLISHED" ${post.status eq 'PUBLISHED' ? 'selected' : ''}>Đã xuất bản</option>
                    </select>
                </div>
            </div>
            <button class="btn btn-primary" type="submit">Lưu bài viết</button>
        </form>
    </c:when>
    <c:otherwise>
        <div class="section-header"><a href="${ctx}/admin/posts?action=create" class="btn btn-primary">Thêm bài viết</a></div>
        <form action="${ctx}/admin/posts" method="get" class="admin-filter-bar mb-16">
            <label class="admin-filter-field admin-filter-search"><span>Tìm bài viết</span><input type="search" name="q" class="form-control" value="<c:out value='${keyword}'/>"></label>
            <button type="submit" class="btn btn-outline">Tìm kiếm</button>
        </form>
        <div class="panel-card admin-table-card table-wrap">
            <table class="data-table">
                <thead><tr><th>Tiêu đề</th><th>Tác giả</th><th>Trạng thái</th><th>Ngày đăng</th><th></th></tr></thead>
                <tbody>
                    <c:forEach var="row" items="${posts}">
                        <tr>
                            <td><strong><c:out value="${row.title}"/></strong></td>
                            <td><c:out value="${row.authorName}"/></td>
                            <td><span class="badge ${row.status eq 'PUBLISHED' ? 'badge-success' : 'badge-neutral'}">${row.status eq 'PUBLISHED' ? 'Đã xuất bản' : 'Nháp / Ẩn'}</span></td>
                            <td><fmt:formatDate value="${row.publishedAt}" pattern="dd/MM/yyyy HH:mm"/></td>
                            <td><a href="${ctx}/admin/posts?action=edit&amp;id=${row.id}" class="btn btn-outline btn-sm">Sửa</a>
                                <c:if test="${row.status eq 'PUBLISHED'}"><a href="${ctx}/blogs/<c:out value='${row.slug}'/>" class="btn btn-outline btn-sm">Xem</a></c:if>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty posts}"><tr><td colspan="5">Chưa có bài viết phù hợp.</td></tr></c:if>
                </tbody>
            </table>
        </div>
        <c:set var="paginationPath" value="/admin/posts"/>
        <%@ include file="../common/content-pagination.jspf" %>
    </c:otherwise>
</c:choose>
<%@ include file="../common/admin-layout-bottom.jsp" %>
