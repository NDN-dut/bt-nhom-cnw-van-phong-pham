<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ include file="../common/admin-layout-top.jsp" %>

<c:choose>
    <c:when test="${product.externalImage}">
        <c:set var="previewSrc" value="${product.imageUrl}"/>
    </c:when>
    <c:when test="${not empty product.imageUrl}">
        <c:set var="previewSrc" value="${ctx}/${product.imageUrl}"/>
    </c:when>
    <c:otherwise>
        <c:set var="previewSrc" value="${ctx}/assets/images/products/default-stationery.svg"/>
    </c:otherwise>
</c:choose>

<div class="mb-16">
    <a href="${ctx}/admin/products" class="btn btn-outline btn-sm">&larr; Quay lại danh sách sản phẩm</a>
</div>

<form action="${ctx}/admin/products" method="post" enctype="multipart/form-data">
    <input type="hidden" name="csrfToken" value="${adminCsrfToken}">
    <input type="hidden" name="action" value="save">
    <input type="hidden" name="id" value="${product.id}">

    <div class="two-col-layout">
        <div class="panel-card">
            <h2 style="margin:0 0 18px;font-size:18px;">Thông tin sản phẩm</h2>

            <div class="form-row">
                <div class="form-group">
                    <label class="form-label" for="sku">Mã SKU *</label>
                    <input type="text" id="sku" name="sku" class="form-control" required
                           value="<c:out value='${product.sku}'/>" placeholder="VD: BV-TL027">
                </div>
                <div class="form-group">
                    <label class="form-label" for="categoryId">Danh mục *</label>
                    <select id="categoryId" name="categoryId" class="form-control" required>
                        <option value="">-- Chọn danh mục --</option>
                        <c:forEach var="cat" items="${categories}">
                            <option value="${cat.id}" ${product.categoryId eq cat.id ? 'selected' : ''}>
                                <c:out value="${cat.name}"/>
                            </option>
                        </c:forEach>
                    </select>
                </div>
            </div>

            <div class="form-group">
                <label class="form-label" for="name">Tên sản phẩm *</label>
                <input type="text" id="name" name="name" class="form-control" required
                       value="<c:out value='${product.name}'/>" placeholder="VD: Hộp 20 Bút Bi Thiên Long TL-027">
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label class="form-label" for="brand">Thương hiệu</label>
                    <input type="text" id="brand" name="brand" class="form-control"
                           value="<c:out value='${product.brand}'/>" placeholder="Thiên Long, Deli, Double A...">
                </div>
                <div class="form-group">
                    <label class="form-label" for="unit">Đơn vị tính *</label>
                    <input type="text" id="unit" name="unit" class="form-control" required
                           value="<c:out value='${product.unit}'/>" placeholder="Cây, Hộp, Cuốn, Ram, Bộ...">
                </div>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label class="form-label" for="price">Giá bán (VNĐ) *</label>
                    <input type="number" id="price" name="price" class="form-control" required min="1000" step="500"
                           value="${product.price > 0 ? product.price : ''}" placeholder="VD: 45000">
                </div>
                <div class="form-group">
                    <c:choose>
                        <c:when test="${product.id gt 0}">
                            <a href="${ctx}/admin/inventory?id=${product.id}" class="btn btn-outline">Điều chỉnh tồn kho</a>
                        </c:when>
                        <c:otherwise>
                            <label class="form-label" for="stock">Tồn đầu</label>
                            <input type="number" id="stock" name="stock" class="form-control" required min="0"
                                   value="${product.stock ge 0 ? product.stock : 0}">
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>

            <div class="form-group">
                <label class="form-label" for="shortDescription">Mô tả ngắn</label>
                <input type="text" id="shortDescription" name="shortDescription" class="form-control" maxlength="255"
                       value="<c:out value='${product.shortDescription}'/>" placeholder="Hiển thị trên thẻ sản phẩm">
            </div>

            <div class="form-group">
                <label class="form-label" for="description">Mô tả chi tiết</label>
                <textarea id="description" name="description" rows="5" class="form-control"
                          placeholder="Thông số kỹ thuật, chất liệu, quy cách đóng gói..."><c:out value="${product.description}"/></textarea>
            </div>
        </div>

        <aside class="panel-card">
            <h2 style="margin:0 0 14px;font-size:18px;">Hình ảnh &amp; Hiển thị</h2>

            <div style="background:#faf7f2;border:1px solid var(--border-color);border-radius:8px;padding:16px;margin-bottom:14px;display:flex;justify-content:center;">
                <img id="productImagePreview" src="<c:out value='${previewSrc}'/>" alt="Xem trước ảnh"
                     style="max-height:190px;object-fit:contain;">
            </div>

            <div class="form-group">
                <label class="form-label" for="imageFileInput">Tải ảnh sản phẩm từ máy (tối đa 5MB)</label>
                <input type="file" id="imageFileInput" name="imageFile" class="form-control"
                       accept=".jpg,.jpeg,.png,.webp,.gif,.svg">
                <div class="form-hint">Hỗ trợ JPG, PNG, WEBP, GIF, SVG. Nếu chọn file mới sẽ tự ưu tiên file vừa tải lên.</div>
            </div>

            <div class="form-group">
                <label class="form-label" for="imageUrl">Hoặc dán URL ảnh trên mạng / đường dẫn nội bộ</label>
                <input type="text" id="imageUrl" name="imageUrl" class="form-control"
                       value="<c:out value='${product.imageUrl}'/>"
                       placeholder="https://... hoặc assets/images/products/but-bi-thien-long.jpg">
            </div>

            <div class="form-group" style="padding-top:8px;border-top:1px solid var(--border-color);">
                <label class="checkbox-row mb-16">
                    <input type="checkbox" name="featured" ${product.featured ? 'checked' : ''}>
                    <span>Đánh dấu là <strong>Sản phẩm nổi bật</strong> (hiện ở trang chủ)</span>
                </label>
                <label class="checkbox-row">
                    <input type="checkbox" name="active" ${product.active ? 'checked' : ''}>
                    <span><strong>Đang mở bán</strong> trên cửa hàng</span>
                </label>
            </div>

            <button type="submit" class="btn btn-primary btn-lg btn-block mt-12">
                ${product.id > 0 ? 'Lưu thay đổi sản phẩm' : '+ Tạo sản phẩm mới'}
            </button>
        </aside>
    </div>
</form>

<%@ include file="../common/admin-layout-bottom.jsp" %>
