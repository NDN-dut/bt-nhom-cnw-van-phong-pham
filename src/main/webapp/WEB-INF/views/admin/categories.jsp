<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ include file="../common/admin-layout-top.jsp" %>

<div class="two-col-layout">
    <div class="panel-card" style="padding:0;">
        <div style="padding:16px 20px;border-bottom:1px solid var(--border-color);display:flex;justify-content:space-between;align-items:center;">
            <h2 style="margin:0;font-size:17px;">Danh sách danh mục (${fn:length(categories)})</h2>
        </div>
        <div class="table-wrap">
            <table class="data-table">
                <thead>
                <tr>
                    <th>Thứ tự</th>
                    <th>Ảnh</th>
                    <th>Tên danh mục</th>
                    <th>Slug</th>
                    <th class="text-right">Số SP</th>
                    <th class="text-right">Thao tác</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="c" items="${categories}">
                    <tr>
                        <td>${c.displayOrder}</td>
                        <td>
                            <c:if test="${not empty c.imagePath}">
                                <img class="category-list-image" src="${ctx}/<c:out value='${c.imagePath}'/>"
                                     alt="" width="42" height="42" loading="lazy">
                            </c:if>
                        </td>
                        <td>
                            <strong><c:out value="${c.name}"/></strong>
                            <c:if test="${not empty c.description}">
                                <div class="text-muted" style="font-size:12.5px;"><c:out value="${c.description}"/></div>
                            </c:if>
                        </td>
                        <td><code><c:out value="${c.slug}"/></code></td>
                        <td class="text-right"><span class="badge badge-neutral">${c.productCount}</span></td>
                        <td class="text-right" style="white-space:nowrap;">
                            <a href="${ctx}/admin/categories?editId=${c.id}" class="btn btn-outline btn-sm">Sửa</a>
                            <form action="${ctx}/admin/categories" method="post" style="display:inline;"
                                  data-confirm="Bạn chắc chắn muốn xóa danh mục này?">
                                <input type="hidden" name="csrfToken" value="${adminCsrfToken}">
                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="id" value="${c.id}">
                                <button type="submit" class="btn btn-sm" style="color:var(--danger-text);background:transparent;">Xóa</button>
                            </form>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </div>

    <div class="panel-card">
        <h2 style="margin:0 0 16px;font-size:18px;">
            <c:choose>
                <c:when test="${not empty editCategory}">Chỉnh sửa danh mục #${editCategory.id}</c:when>
                <c:otherwise>Thêm danh mục mới</c:otherwise>
            </c:choose>
        </h2>

        <form action="${ctx}/admin/categories" method="post" enctype="multipart/form-data">
            <input type="hidden" name="csrfToken" value="${adminCsrfToken}">
            <input type="hidden" name="action" value="save">
            <input type="hidden" name="id" value="${empty editCategory ? 0 : editCategory.id}">

            <div class="form-group">
                <label class="form-label" for="catName">Tên danh mục *</label>
                <input type="text" id="catName" name="name" class="form-control" required
                       value="<c:out value='${editCategory.name}'/>" placeholder="VD: Bút vẽ mỹ thuật">
            </div>

            <div class="form-group">
                <label class="form-label" for="catSlug">Đường dẫn (slug)</label>
                <input type="text" id="catSlug" name="slug" class="form-control"
                       value="<c:out value='${editCategory.slug}'/>" placeholder="Để trống để tự động tạo từ tên">
            </div>

            <div class="form-group">
                <label class="form-label" for="catOrder">Thứ tự hiển thị</label>
                <input type="number" id="catOrder" name="displayOrder" class="form-control"
                       value="${empty editCategory ? 0 : editCategory.displayOrder}" min="0">
            </div>

            <div class="form-group">
                <label class="form-label" for="catDesc">Mô tả ngắn</label>
                <textarea id="catDesc" name="description" rows="3" class="form-control"
                          placeholder="Mô tả ngắn gọn về nhóm sản phẩm"><c:out value="${editCategory.description}"/></textarea>
            </div>

            <div class="form-group" data-category-image>
                <label class="form-label" for="categoryImage">Ảnh danh mục</label>
                <c:set var="categoryPlaceholder" value="${ctx}/assets/images/products/default-stationery.svg"/>
                <c:set var="categoryPreview" value="${categoryPlaceholder}"/>
                <c:if test="${not empty editCategory.imagePath}">
                    <c:set var="categoryPreview" value="${ctx}/${editCategory.imagePath}"/>
                </c:if>
                <div class="category-image-picker">
                    <img class="category-image-preview" src="<c:out value='${categoryPreview}'/>"
                         data-placeholder="${categoryPlaceholder}" alt="Xem trước ảnh danh mục" width="80" height="80">
                    <div class="category-image-fields">
                        <input type="file" id="categoryImage" name="categoryImage" class="form-control"
                               accept="image/jpeg,image/png,.jpg,.jpeg,.png" aria-describedby="categoryImageHelp">
                        <p id="categoryImageHelp" class="form-hint">JPG hoặc PNG, tối đa 5 MB. Ưu tiên ảnh nền trắng.</p>
                        <c:if test="${not empty editCategory.imagePath}">
                            <label class="category-image-remove">
                                <input type="checkbox" name="removeImage" value="1"> Gỡ ảnh hiện tại
                            </label>
                        </c:if>
                    </div>
                </div>
            </div>

            <div style="display:flex;gap:10px;">
                <button type="submit" class="btn btn-primary" style="flex:1;">
                    <c:choose>
                        <c:when test="${not empty editCategory}">Lưu cập nhật</c:when>
                        <c:otherwise>+ Thêm danh mục</c:otherwise>
                    </c:choose>
                </button>
                <c:if test="${not empty editCategory}">
                    <a href="${ctx}/admin/categories" class="btn btn-outline">Hủy</a>
                </c:if>
            </div>
        </form>
    </div>
</div>

<%@ include file="../common/admin-layout-bottom.jsp" %>
