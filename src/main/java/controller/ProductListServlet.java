package controller;

import model.bean.Category;
import model.bean.Product;
import model.bo.ProductBO;
import util.ValidationUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/products")
public class ProductListServlet extends BaseServlet {
    private static final long serialVersionUID = 1L;
    private static final int PAGE_SIZE = 9;
    private final ProductBO productBO = new ProductBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            loadStorefrontNav(request);

            int catIdRaw = ValidationUtil.parseInt(request.getParameter("category"), 0);
            Integer categoryId = catIdRaw > 0 ? Integer.valueOf(catIdRaw) : null;
            String keyword = ValidationUtil.trim(request.getParameter("q"));
            Long minPrice = ValidationUtil.parseLongOrNull(request.getParameter("minPrice"));
            Long maxPrice = ValidationUtil.parseLongOrNull(request.getParameter("maxPrice"));
            String sort = ValidationUtil.trim(request.getParameter("sort"));
            int page = Math.max(1, ValidationUtil.parseInt(request.getParameter("page"), 1));

            int totalProducts = productBO.countStorefront(categoryId, keyword, minPrice, maxPrice);
            int totalPages = Math.max(1, (int) Math.ceil((double) totalProducts / PAGE_SIZE));
            if (page > totalPages) {
                page = totalPages;
            }

            List<Product> products = productBO.searchStorefront(
                    categoryId, keyword, minPrice, maxPrice, sort, page, PAGE_SIZE);

            Category selectedCategory = categoryId != null ? categoryBO.findById(categoryId.intValue()) : null;

            request.setAttribute("products", products);
            request.setAttribute("selectedCategory", selectedCategory);
            request.setAttribute("categoryId", categoryId);
            request.setAttribute("keyword", keyword);
            request.setAttribute("minPrice", minPrice);
            request.setAttribute("maxPrice", maxPrice);
            request.setAttribute("sort", sort);
            request.setAttribute("currentPage", Integer.valueOf(page));
            request.setAttribute("totalPages", Integer.valueOf(totalPages));
            request.setAttribute("totalProducts", Integer.valueOf(totalProducts));
            request.setAttribute("pageTitle", selectedCategory != null ? selectedCategory.getName() : "Sản phẩm");

            forward(request, response, "/WEB-INF/views/customer/products.jsp");
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải danh sách sản phẩm", e);
        }
    }
}
