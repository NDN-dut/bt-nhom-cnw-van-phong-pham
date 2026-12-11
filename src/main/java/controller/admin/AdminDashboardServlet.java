package controller.admin;

import controller.BaseServlet;
import model.bo.InventoryBO;
import model.bo.OrderBO;
import model.bo.ProductBO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet(urlPatterns = {"/admin", "/admin/dashboard"})
public class AdminDashboardServlet extends BaseServlet {
    private static final long serialVersionUID = 1L;
    private final OrderBO orderBO = new OrderBO();
    private final ProductBO productBO = new ProductBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("stats", orderBO.getDashboardStats());
            request.setAttribute("recentOrders", orderBO.getRecentOrders(6));
            request.setAttribute("lowStockProducts", productBO.getLowStock(InventoryBO.LOW_STOCK_THRESHOLD, 6));
            request.setAttribute("lowStockThreshold", InventoryBO.LOW_STOCK_THRESHOLD);
            request.setAttribute("adminMenu", "dashboard");
            request.setAttribute("pageTitle", "Tổng quan quản trị");
            forward(request, response, "/WEB-INF/views/admin/dashboard.jsp");
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải trang tổng quan quản trị", e);
        }
    }
}
