package controller.admin;

import controller.BaseServlet;
import model.bean.Category;
import util.ValidationUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/admin/categories")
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
        try {
            if ("delete".equals(action)) {
                int id = ValidationUtil.parseInt(request.getParameter("id"), 0);
                categoryBO.delete(id);
                setFlashSuccess(request, "Đã xóa danh mục thành công.");
            } else {
                Category category = new Category();
                int catId = ValidationUtil.parseInt(request.getParameter("id"), 0);
                category.setId(catId);
                category.setName(request.getParameter("name"));
                category.setSlug(request.getParameter("slug"));
                category.setDescription(request.getParameter("description"));
                category.setDisplayOrder(ValidationUtil.parseInt(request.getParameter("displayOrder"), 0));
                categoryBO.save(category);
                setFlashSuccess(request, catId > 0 ? "Đã cập nhật danh mục thành công." : "Đã thêm danh mục mới.");
            }
        } catch (IllegalArgumentException e) {
            setFlashError(request, e.getMessage());
        } catch (SQLException e) {
            throw new ServletException("Lỗi thao tác danh mục", e);
        }
        response.sendRedirect(request.getContextPath() + "/admin/categories");
    }
}
