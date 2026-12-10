package controller.admin;

import controller.BaseServlet;
import model.bean.Order;
import model.bo.OrderBO;
import util.ValidationUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/admin/orders")
public class AdminOrderServlet extends BaseServlet {
    private static final long serialVersionUID = 1L;
    private final OrderBO orderBO = new OrderBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("adminMenu", "orders");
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

            String status = ValidationUtil.trim(request.getParameter("status"));
            String keyword = ValidationUtil.trim(request.getParameter("q"));
            request.setAttribute("orders", orderBO.getAllForAdmin(status, keyword));
            request.setAttribute("statusFilter", status);
            request.setAttribute("keyword", keyword);
            request.setAttribute("pageTitle", "Quản lý đơn hàng");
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
            orderBO.updateStatusByAdmin(orderId, newStatus);
            setFlashSuccess(request, "Đã cập nhật trạng thái đơn hàng thành công.");
        } catch (IllegalArgumentException | IllegalStateException e) {
            setFlashError(request, e.getMessage());
        } catch (SQLException e) {
            throw new ServletException("Lỗi cập nhật trạng thái đơn hàng", e);
        }

        String redirect = ValidationUtil.trim(request.getParameter("returnTo"));
        if ("detail".equals(redirect) && orderId > 0) {
            response.sendRedirect(request.getContextPath() + "/admin/orders?id=" + orderId);
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/orders");
        }
    }
}
