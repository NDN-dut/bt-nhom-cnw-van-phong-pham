package controller;

import model.bean.Order;
import model.bean.User;
import model.bo.OrderBO;
import util.ValidationUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/orders")
public class OrderHistoryServlet extends BaseServlet {
    private static final long serialVersionUID = 1L;
    private final OrderBO orderBO = new OrderBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User currentUser = getCurrentUser(request);
        if (currentUser == null) {
            request.getSession(true).setAttribute("redirectAfterLogin", request.getContextPath() + "/orders");
            setFlashError(request, "Vui lòng đăng nhập để xem lịch sử đơn hàng.");
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        try {
            loadStorefrontNav(request);
            int orderId = ValidationUtil.parseInt(request.getParameter("id"), 0);
            if (orderId > 0) {
                Order order = orderBO.getOrderDetailForUser(orderId, currentUser.getId());
                if (order == null) {
                    setFlashError(request, "Không tìm thấy đơn hàng yêu cầu.");
                    response.sendRedirect(request.getContextPath() + "/orders");
                    return;
                }
                request.setAttribute("order", order);
                request.setAttribute("justOrdered", "1".equals(request.getParameter("justOrdered")));
                request.setAttribute("pageTitle", "Chi tiết đơn hàng " + order.getOrderCode());
                forward(request, response, "/WEB-INF/views/customer/order-detail.jsp");
            } else {
                request.setAttribute("orders", orderBO.getOrdersByUser(currentUser.getId()));
                request.setAttribute("pageTitle", "Đơn hàng của tôi");
                forward(request, response, "/WEB-INF/views/customer/orders.jsp");
            }
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải lịch sử đơn hàng", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User currentUser = getCurrentUser(request);
        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String action = ValidationUtil.trim(request.getParameter("action"));
        int orderId = ValidationUtil.parseInt(request.getParameter("orderId"), 0);

        if ("cancel".equals(action) && orderId > 0) {
            try {
                orderBO.cancelByCustomer(orderId, currentUser.getId());
                setFlashSuccess(request, "Đã hủy đơn hàng và hoàn lại số lượng tồn kho.");
            } catch (IllegalArgumentException | IllegalStateException e) {
                setFlashError(request, e.getMessage());
            } catch (SQLException e) {
                throw new ServletException("Lỗi hủy đơn hàng", e);
            }
            response.sendRedirect(request.getContextPath() + "/orders?id=" + orderId);
            return;
        }
        response.sendRedirect(request.getContextPath() + "/orders");
    }
}
