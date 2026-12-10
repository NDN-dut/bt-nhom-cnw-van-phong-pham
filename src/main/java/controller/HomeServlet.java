package controller;

import model.bo.ProductBO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet(urlPatterns = {"/home", ""})
public class HomeServlet extends BaseServlet {
    private static final long serialVersionUID = 1L;
    private final ProductBO productBO = new ProductBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            loadStorefrontNav(request);
            request.setAttribute("featuredProducts", productBO.getFeatured(8));
            request.setAttribute("latestProducts", productBO.getLatest(8));
            request.setAttribute("pageTitle", "Trang chủ");
            forward(request, response, "/WEB-INF/views/customer/home.jsp");
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải dữ liệu trang chủ", e);
        }
    }
}
