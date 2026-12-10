package controller;

import model.bean.User;
import model.bo.UserBO;
import util.ValidationUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/profile")
public class ProfileServlet extends BaseServlet {
    private static final long serialVersionUID = 1L;
    private final UserBO userBO = new UserBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = getCurrentUser(request);
        if (user == null) {
            request.getSession(true).setAttribute("redirectAfterLogin", request.getContextPath() + "/profile");
            setFlashError(request, "Vui lòng đăng nhập để xem thông tin tài khoản.");
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        try {
            loadStorefrontNav(request);
            User latest = userBO.findById(user.getId());
            if (latest != null) {
                request.getSession().setAttribute("currentUser", latest);
            }
            request.setAttribute("pageTitle", "Tài khoản của tôi");
            forward(request, response, "/WEB-INF/views/customer/profile.jsp");
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải hồ sơ người dùng", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = getCurrentUser(request);
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String action = ValidationUtil.trim(request.getParameter("action"));
        try {
            if ("changePassword".equals(action)) {
                userBO.changePassword(
                        user.getId(),
                        request.getParameter("currentPassword"),
                        request.getParameter("newPassword"),
                        request.getParameter("confirmPassword")
                );
                setFlashSuccess(request, "Đổi mật khẩu thành công.");
            } else {
                User updated = userBO.updateProfile(
                        user.getId(),
                        request.getParameter("fullName"),
                        request.getParameter("email"),
                        request.getParameter("phone"),
                        request.getParameter("address")
                );
                request.getSession().setAttribute("currentUser", updated);
                setFlashSuccess(request, "Cập nhật thông tin tài khoản thành công.");
            }
        } catch (IllegalArgumentException e) {
            setFlashError(request, e.getMessage());
        } catch (SQLException e) {
            throw new ServletException("Lỗi cập nhật tài khoản", e);
        }
        response.sendRedirect(request.getContextPath() + "/profile");
    }
}
