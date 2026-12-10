package controller.admin;

import controller.BaseServlet;
import model.bean.User;
import model.bo.UserBO;
import util.ValidationUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/admin/users")
public class AdminUserServlet extends BaseServlet {
    private static final long serialVersionUID = 1L;
    private final UserBO userBO = new UserBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String keyword = ValidationUtil.trim(request.getParameter("q"));
            request.setAttribute("users", userBO.findAll(keyword));
            request.setAttribute("keyword", keyword);
            request.setAttribute("adminMenu", "users");
            request.setAttribute("pageTitle", "Quản lý tài khoản");
            forward(request, response, "/WEB-INF/views/admin/users.jsp");
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải danh sách tài khoản", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User currentAdmin = getCurrentUser(request);
        int userId = ValidationUtil.parseInt(request.getParameter("userId"), 0);
        String role = ValidationUtil.trim(request.getParameter("role"));
        boolean active = "1".equals(request.getParameter("active")) || "true".equalsIgnoreCase(request.getParameter("active"));

        try {
            userBO.updateRoleAndStatus(userId, currentAdmin.getId(), role, active);
            setFlashSuccess(request, "Đã cập nhật quyền và trạng thái tài khoản.");
        } catch (IllegalArgumentException e) {
            setFlashError(request, e.getMessage());
        } catch (SQLException e) {
            throw new ServletException("Lỗi cập nhật tài khoản", e);
        }
        response.sendRedirect(request.getContextPath() + "/admin/users");
    }
}
