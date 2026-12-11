package controller.admin;

import controller.BaseServlet;
import model.bean.Category;
import util.UploadUtil;
import util.ValidationUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/admin/categories")
@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 5 * 1024 * 1024, maxRequestSize = 6 * 1024 * 1024)
public class AdminCategoryServlet extends BaseServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int editId = ValidationUtil.parseInt(request.getParameter("editId"), 0);
            if (editId > 0) {
                request.setAttribute("editCategory", categoryBO.findById(editId));
            }
            request.setAttribute("categories", categoryBO.getAllForAdmin());
            request.setAttribute("adminMenu", "categories");
            request.setAttribute("pageTitle", "Quản lý danh mục");
            forward(request, response, "/WEB-INF/views/admin/categories.jsp");
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải danh sách danh mục", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = ValidationUtil.trim(request.getParameter("action"));
        int id = ValidationUtil.parseInt(request.getParameter("id"), 0);
        String redirect = request.getContextPath() + "/admin/categories";
        String uploadedImage = null;
        try {
            if ("delete".equals(action)) {
                Category previous = categoryBO.findById(id);
                categoryBO.delete(id);
                if (previous != null) {
                    UploadUtil.deleteCategoryImage(previous.getImagePath());
                }
                setFlashSuccess(request, "Đã xóa danh mục thành công.");
            } else if ("save".equals(action)) {
                Category category = new Category();
                category.setId(id);
                category.setName(request.getParameter("name"));
                category.setSlug(request.getParameter("slug"));
                category.setDescription(request.getParameter("description"));
                category.setDisplayOrder(ValidationUtil.parseInt(request.getParameter("displayOrder"), 0));
                if (request.getContentType() != null && request.getContentType().startsWith("multipart/form-data")) {
                    uploadedImage = UploadUtil.saveCategoryImage(request.getPart("categoryImage"));
                }
                boolean changeImage = uploadedImage != null || "1".equals(request.getParameter("removeImage"));
                Category previous = changeImage && id > 0 ? categoryBO.findById(id) : null;
                category.setImagePath(uploadedImage);
                categoryBO.save(category, changeImage);
                if (previous != null) {
                    UploadUtil.deleteCategoryImage(previous.getImagePath());
                }
                setFlashSuccess(request, id > 0 ? "Đã cập nhật danh mục thành công." : "Đã thêm danh mục mới.");
            }
        } catch (IllegalArgumentException e) {
            UploadUtil.deleteCategoryImage(uploadedImage);
            setFlashError(request, e.getMessage());
            if ("save".equals(action) && id > 0) {
                redirect += "?editId=" + id;
            }
        } catch (IOException e) {
            getServletContext().log("Lỗi lưu ảnh danh mục", e);
            setFlashError(request, "Không thể lưu ảnh danh mục. Vui lòng thử lại.");
            if (id > 0) {
                redirect += "?editId=" + id;
            }
        } catch (SQLException e) {
            throw new ServletException("Lỗi thao tác danh mục", e);
        }
        response.sendRedirect(redirect);
    }
}
