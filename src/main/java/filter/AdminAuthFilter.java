package filter;

import model.bean.User;
import model.bo.UserBO;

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
import java.sql.SQLException;
import java.util.UUID;

@WebFilter("/*")
public class AdminAuthFilter implements Filter {
    private static final String CSRF_TOKEN = "adminCsrfToken";
    private final UserBO userBO = new UserBO();

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
    }

    @Override
    public void doFilter(ServletRequest req, ServletResponse resp, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) resp;
        String path = request.getServletPath();
        if (path.startsWith("/assets/") || path.startsWith("/uploads/") || "/uploads".equals(path)) {
            chain.doFilter(req, resp);
            return;
        }

        HttpSession session = request.getSession(false);
        User currentUser = refreshUser(session);
        if ("/admin".equals(path) || path.startsWith("/admin/")) {
            if (currentUser == null) {
                HttpSession loginSession = request.getSession(true);
                if ("GET".equals(request.getMethod())) {
                    String query = request.getQueryString();
                    loginSession.setAttribute("redirectAfterLogin",
                            request.getRequestURI() + (query == null ? "" : "?" + query));
                }
                if (loginSession.getAttribute("flashError") == null) {
                    loginSession.setAttribute("flashError", "Vui lòng đăng nhập bằng tài khoản quản trị để tiếp tục.");
                }
                response.sendRedirect(request.getContextPath() + "/login");
                return;
            }
            if (!currentUser.isAdmin()) {
                session.setAttribute("flashError", "Bạn không có quyền truy cập khu vực quản trị.");
                response.sendRedirect(request.getContextPath() + "/home");
                return;
            }
            String expected = getCsrfToken(session);
            if ("POST".equals(request.getMethod())) {
                request.setCharacterEncoding("UTF-8");
                String contentType = request.getContentType();
                if (("/admin/categories".equals(path) || "/admin/posts".equals(path))
                        && contentType != null && contentType.startsWith("multipart/form-data")) {
                    try {
                        request.getParts();
                    } catch (IllegalStateException e) {
                        session.setAttribute("flashError", "Ảnh tải lên không được vượt quá 5 MB.");
                        response.sendRedirect(request.getContextPath() + path);
                        return;
                    }
                }
                if (!expected.equals(request.getParameter("csrfToken"))) {
                    response.sendError(HttpServletResponse.SC_FORBIDDEN);
                    return;
                }
            }
            request.setAttribute(CSRF_TOKEN, expected);
        }
        chain.doFilter(req, resp);
    }

    private User refreshUser(HttpSession session) throws ServletException {
        User current = session == null ? null : (User) session.getAttribute("currentUser");
        if (current == null) {
            return null;
        }
        try {
            User latest = userBO.findById(current.getId());
            if (latest == null || !latest.isActive()) {
                session.removeAttribute("currentUser");
                session.removeAttribute(CSRF_TOKEN);
                session.setAttribute("flashError", "Tài khoản đã bị khóa hoặc không còn hoạt động.");
                return null;
            }
            session.setAttribute("currentUser", latest);
            return latest;
        } catch (SQLException e) {
            throw new ServletException("Lỗi kiểm tra quyền tài khoản", e);
        }
    }

    private String getCsrfToken(HttpSession session) {
        synchronized (session) {
            String token = (String) session.getAttribute(CSRF_TOKEN);
            if (token == null) {
                token = UUID.randomUUID().toString();
                session.setAttribute(CSRF_TOKEN, token);
            }
            return token;
        }
    }

    @Override
    public void destroy() {
    }
}
