package controller.admin;

import controller.BaseServlet;
import model.bean.Order;
import model.bean.OrderDateRange;
import model.bo.OrderBO;
import util.ValidationUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.sql.SQLException;

@WebServlet("/admin/orders")
public class AdminOrderServlet extends BaseServlet {
    private static final long serialVersionUID = 1L;
    private static final int PAGE_SIZE = 10;
    private final OrderBO orderBO = new OrderBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("adminMenu", "orders");
        String status = orderBO.normalizeStatusFilter(request.getParameter("status"));
        String keyword = ValidationUtil.trim(request.getParameter("q"));
        String from = ValidationUtil.trim(request.getParameter("from"));
        String to = ValidationUtil.trim(request.getParameter("to"));
        int page = Math.max(1, ValidationUtil.parseInt(request.getParameter("page"), 1));
        request.setAttribute("statusFilter", status);
        request.setAttribute("keyword", keyword);
        request.setAttribute("fromDate", from);
        request.setAttribute("toDate", to);
        request.setAttribute("currentPage", page);

        try {
            int orderId = ValidationUtil.parseInt(request.getParameter("id"), 0);
            if (orderId > 0) {
                Order order = orderBO.getOrderDetailForAdmin(orderId);
                if (order == null) {
                    setFlashError(request, "Không tìm thấy đơn hàng.");
                    response.sendRedirect(request.getContextPath() + "/admin/orders");
                    return;
                }
                request.setAttribute("order", order);
                request.setAttribute("pageTitle", "Đơn hàng " + order.getOrderCode());
                forward(request, response, "/WEB-INF/views/admin/order-detail.jsp");
                return;
            }

            request.setAttribute("pageTitle", "Quản lý đơn hàng");
            try {
                OrderDateRange dates = OrderDateRange.parse(from, to);
                int total = orderBO.countForAdmin(status, keyword, dates);
                int totalPages = Math.max(1, (total + PAGE_SIZE - 1) / PAGE_SIZE);
                page = Math.min(page, totalPages);
                request.setAttribute("orders", orderBO.getAllForAdmin(status, keyword, dates, page, PAGE_SIZE));
                request.setAttribute("totalOrders", total);
                request.setAttribute("totalPages", totalPages);
                request.setAttribute("currentPage", page);
            } catch (IllegalArgumentException e) {
                request.setAttribute("filterError", e.getMessage());
            }
            forward(request, response, "/WEB-INF/views/admin/orders.jsp");
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải quản lý đơn hàng", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int orderId = ValidationUtil.parseInt(request.getParameter("orderId"), 0);
        String newStatus = ValidationUtil.trim(request.getParameter("status"));
        try {
            orderBO.updateStatusByAdmin(orderId, newStatus, request.getParameter("reason"),
                    getCurrentUser(request).getId());
            setFlashSuccess(request, "Đã cập nhật trạng thái đơn hàng.");
        } catch (IllegalArgumentException | IllegalStateException e) {
            setFlashError(request, e.getMessage());
        } catch (SQLException e) {
            throw new ServletException("Lỗi cập nhật trạng thái đơn hàng", e);
        }

        String redirect = request.getContextPath() + "/admin/orders?page="
                + Math.max(1, ValidationUtil.parseInt(request.getParameter("page"), 1))
                + "&status=" + orderBO.normalizeStatusFilter(request.getParameter("listStatus"))
                + "&q=" + encodeParameter(request, "q")
                + "&from=" + encodeParameter(request, "from") + "&to=" + encodeParameter(request, "to");
        if ("detail".equals(request.getParameter("returnTo")) && orderId > 0) {
            redirect += "&id=" + orderId;
        }
        response.sendRedirect(redirect);
    }

    private String encodeParameter(HttpServletRequest request, String name) throws IOException {
        return URLEncoder.encode(ValidationUtil.trim(request.getParameter(name)), "UTF-8");
    }
}
