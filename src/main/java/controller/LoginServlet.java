package controller;

import model.bean.User;
import model.bo.UserBO;
import util.ValidationUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/login")
public class LoginServlet extends BaseServlet {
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
            request.setAttribute("pageTitle", "Đăng nhập");
            forward(request, response, "/WEB-INF/views/customer/login.jsp");
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải trang đăng nhập", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String username = ValidationUtil.trim(request.getParameter("username"));
        String password = request.getParameter("password");

        try {
            User user = userBO.authenticate(username, password);
            HttpSession session = request.getSession(true);
            session.setAttribute("currentUser", user);

            String redirect = (String) session.getAttribute("redirectAfterLogin");
            session.removeAttribute("redirectAfterLogin");
            setFlashSuccess(request, "Xin chào, " + user.getFullName() + "!");

            if (redirect != null && redirect.startsWith(request.getContextPath() + "/")) {
                response.sendRedirect(redirect);
            } else if (user.isAdmin()) {
                response.sendRedirect(request.getContextPath() + "/admin/dashboard");
            } else {
                response.sendRedirect(request.getContextPath() + "/home");
            }
        } catch (IllegalArgumentException e) {
            try {
                loadStorefrontNav(request);
            } catch (SQLException ignored) {
            }
            request.setAttribute("errorMessage", e.getMessage());
            request.setAttribute("username", username);
            request.setAttribute("pageTitle", "Đăng nhập");
            forward(request, response, "/WEB-INF/views/customer/login.jsp");
        } catch (SQLException e) {
            throw new ServletException("Lỗi đăng nhập hệ thống", e);
        }
    }
}
