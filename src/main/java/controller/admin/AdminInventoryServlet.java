package controller.admin;

import controller.BaseServlet;
import model.bean.Product;
import model.bo.InventoryBO;
import model.bo.ProductBO;
import util.ValidationUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.util.UUID;

@WebServlet("/admin/inventory")
public class AdminInventoryServlet extends BaseServlet {
    private static final long serialVersionUID = 1L;
    private static final int PAGE_SIZE = 15;
    private static final int HISTORY_PAGE_SIZE = 20;
    private final InventoryBO inventoryBO = new InventoryBO();
    private final ProductBO productBO = new ProductBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("adminMenu", "inventory");
        int productId = ValidationUtil.parseInt(request.getParameter("id"), 0);
        try {
            if (productId > 0) {
                Product product = productBO.getById(productId);
                if (product == null) {
                    setFlashError(request, "Không tìm thấy sản phẩm trong kho.");
                    response.sendRedirect(request.getContextPath() + "/admin/inventory");
                    return;
                }
                request.setAttribute("product", product);
                request.setAttribute("requestId", UUID.randomUUID().toString());
                request.setAttribute("pageTitle", "Điều chỉnh tồn kho");
            } else {
                String keyword = ValidationUtil.trim(request.getParameter("q"));
                String filter = ValidationUtil.trim(request.getParameter("stock"));
                int totalProducts = inventoryBO.countProducts(keyword, filter);
                int totalPages = Math.max(1, (totalProducts + PAGE_SIZE - 1) / PAGE_SIZE);
                int page = Math.max(1, Math.min(ValidationUtil.parseInt(request.getParameter("page"), 1), totalPages));
                request.setAttribute("products", inventoryBO.searchProducts(keyword, filter, page, PAGE_SIZE));
                request.setAttribute("keyword", keyword);
                request.setAttribute("stockFilter", filter);
                request.setAttribute("lowStockThreshold", InventoryBO.LOW_STOCK_THRESHOLD);
                request.setAttribute("totalPages", totalPages);
                request.setAttribute("currentPage", page);
                request.setAttribute("pageTitle", "Kho hàng");
            }
            Integer historyProductId = productId > 0 ? productId : null;
            int totalMovements = inventoryBO.countMovements(historyProductId);
            int historyPages = Math.max(1, (totalMovements + HISTORY_PAGE_SIZE - 1) / HISTORY_PAGE_SIZE);
            int historyPage = Math.max(1, Math.min(
                    ValidationUtil.parseInt(request.getParameter("historyPage"), 1), historyPages));
            request.setAttribute("historyPage", historyPage);
            request.setAttribute("historyPages", historyPages);
            request.setAttribute("movements", inventoryBO.getMovements(historyProductId, historyPage, HISTORY_PAGE_SIZE));
            forward(request, response, "/WEB-INF/views/admin/inventory.jsp");
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải kho hàng", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int productId = ValidationUtil.parseInt(request.getParameter("productId"), 0);
        int amount = ValidationUtil.parseInt(request.getParameter("amount"), 0);
        try {
            boolean changed = inventoryBO.adjust(productId, amount, getCurrentUser(request).getId(),
                    request.getParameter("reason"), request.getParameter("requestId"));
            setFlashSuccess(request, changed ? "Đã cập nhật tồn kho." : "Điều chỉnh này đã được ghi nhận.");
        } catch (IllegalArgumentException e) {
            setFlashError(request, e.getMessage());
        } catch (SQLException e) {
            throw new ServletException("Lỗi cập nhật tồn kho", e);
        }
        response.sendRedirect(request.getContextPath() + "/admin/inventory" + (productId > 0 ? "?id=" + productId : ""));
    }
}
