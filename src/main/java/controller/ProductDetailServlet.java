package controller;

import model.bean.Product;
import model.bo.ProductBO;
import util.ValidationUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/product")
public class ProductDetailServlet extends BaseServlet {
    private static final long serialVersionUID = 1L;
    private final ProductBO productBO = new ProductBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = ValidationUtil.parseInt(request.getParameter("id"), 0);
        if (id <= 0) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        try {
            loadStorefrontNav(request);
            Product product = productBO.getById(id);
            if (product == null || !product.isActive()) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            request.setAttribute("product", product);
            request.setAttribute("relatedProducts", productBO.getRelated(product.getCategoryId(), product.getId(), 4));
            request.setAttribute("pageTitle", product.getName());
            forward(request, response, "/WEB-INF/views/customer/product-detail.jsp");
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải chi tiết sản phẩm", e);
        }
    }
}
