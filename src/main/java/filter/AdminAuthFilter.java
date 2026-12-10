package filter;

import model.bean.User;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebFilter("/admin/*")
public class AdminAuthFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
    }

    @Override
    public void doFilter(ServletRequest req, ServletResponse resp, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) resp;
        HttpSession session = request.getSession(false);

        User currentUser = session == null ? null : (User) session.getAttribute("currentUser");
        if (currentUser == null) {
            HttpSession newSession = request.getSession(true);
            String query = request.getQueryString();
            String target = request.getRequestURI() + (query != null ? "?" + query : "");
            newSession.setAttribute("redirectAfterLogin", target);
            newSession.setAttribute("flashError", "Vui lòng đăng nhập bằng tài khoản quản trị để tiếp tục.");
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        if (!currentUser.isAdmin() || !currentUser.isActive()) {
            request.getSession(true).setAttribute("flashError", "Bạn không có quyền truy cập khu vực quản trị.");
            response.sendRedirect(request.getContextPath() + "/home");
            return;
        }

        chain.doFilter(req, resp);
    }

    @Override
    public void destroy() {
    }
}
