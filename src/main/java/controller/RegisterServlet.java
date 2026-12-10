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

@WebServlet("/register")
public class RegisterServlet extends BaseServlet {
    private static final long serialVersionUID = 1L;
    private final UserBO userBO = new UserBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (getCurrentUser(request) != null) {
            response.sendRedirect(request.getContextPath() + "/home");
            return;
        }
        try {
            loadStorefrontNav(request);
            request.setAttribute("pageTitle", "Đăng ký tài khoản");
            forward(request, response, "/WEB-INF/views/customer/register.jsp");
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải trang đăng ký", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String username = ValidationUtil.trim(request.getParameter("username"));
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String fullName = ValidationUtil.trim(request.getParameter("fullName"));
        String email = ValidationUtil.trim(request.getParameter("email"));
        String phone = ValidationUtil.trim(request.getParameter("phone"));
        String address = ValidationUtil.trim(request.getParameter("address"));

        try {
            User created = userBO.register(username, password, confirmPassword, fullName, email, phone, address);
            request.getSession(true).setAttribute("currentUser", created);
            setFlashSuccess(request, "Đăng ký tài khoản thành công! Chào mừng bạn đến với Website kinh doanh văn phòng phẩm.");
            response.sendRedirect(request.getContextPath() + "/home");
        } catch (IllegalArgumentException e) {
            try {
                loadStorefrontNav(request);
            } catch (SQLException ignored) {
            }
            request.setAttribute("errorMessage", e.getMessage());
            request.setAttribute("username", username);
            request.setAttribute("fullName", fullName);
            request.setAttribute("email", email);
            request.setAttribute("phone", phone);
            request.setAttribute("address", address);
            request.setAttribute("pageTitle", "Đăng ký tài khoản");
            forward(request, response, "/WEB-INF/views/customer/register.jsp");
        } catch (SQLException e) {
            throw new ServletException("Lỗi đăng ký tài khoản", e);
        }
    }
}
