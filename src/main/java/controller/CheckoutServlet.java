package controller;

import model.bean.CartItem;
import model.bean.Order;
import model.bean.User;
import model.bo.OrderBO;
import util.ValidationUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import java.util.Map;

@WebServlet("/checkout")
public class CheckoutServlet extends BaseServlet {
    private static final long serialVersionUID = 1L;
    private final OrderBO orderBO = new OrderBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User currentUser = getCurrentUser(request);
        if (currentUser == null) {
            request.getSession(true).setAttribute("redirectAfterLogin", request.getContextPath() + "/checkout");
            setFlashError(request, "Vui lòng đăng nhập để tiến hành đặt hàng.");
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        try {
            HttpSession session = request.getSession(true);
            Map<Integer, CartItem> cart = getOrCreateCart(session);
            cartBO.refreshCart(cart);
            syncCartCount(session);

            if (cart.isEmpty()) {
                setFlashError(request, "Giỏ hàng của bạn đang trống. Hãy chọn sản phẩm trước khi thanh toán.");
                response.sendRedirect(request.getContextPath() + "/products");
                return;
            }

            loadStorefrontNav(request);
            request.setAttribute("cartItems", cartBO.toList(cart));
            request.setAttribute("cartTotal", Long.valueOf(cartBO.getTotalAmount(cart)));
            request.setAttribute("receiverName", currentUser.getFullName());
            request.setAttribute("receiverPhone", currentUser.getPhone());
            request.setAttribute("shippingAddress", currentUser.getAddress());
            request.setAttribute("paymentMethod", "COD");
            request.setAttribute("pageTitle", "Thanh toán đơn hàng");
            forward(request, response, "/WEB-INF/views/customer/checkout.jsp");
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải trang thanh toán", e);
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

        HttpSession session = request.getSession(true);
        Map<Integer, CartItem> cart = getOrCreateCart(session);

        String receiverName = ValidationUtil.trim(request.getParameter("receiverName"));
        String receiverPhone = ValidationUtil.trim(request.getParameter("receiverPhone"));
        String shippingAddress = ValidationUtil.trim(request.getParameter("shippingAddress"));
        String paymentMethod = ValidationUtil.trim(request.getParameter("paymentMethod"));
        String note = ValidationUtil.trim(request.getParameter("note"));

        try {
            Order createdOrder = orderBO.placeOrder(
                    currentUser, cart, receiverName, receiverPhone, shippingAddress, paymentMethod, note);
            cart.clear();
            syncCartCount(session);
            session.setAttribute("lastOrderId", Integer.valueOf(createdOrder.getId()));
            setFlashSuccess(request, "Đặt hàng thành công! Mã đơn hàng của bạn là " + createdOrder.getOrderCode() + ".");
            response.sendRedirect(request.getContextPath() + "/orders?id=" + createdOrder.getId() + "&justOrdered=1");
        } catch (IllegalArgumentException | IllegalStateException e) {
            try {
                cartBO.refreshCart(cart);
                syncCartCount(session);
                loadStorefrontNav(request);
            } catch (SQLException ignored) {
            }
            request.setAttribute("errorMessage", e.getMessage());
            request.setAttribute("cartItems", cartBO.toList(cart));
            request.setAttribute("cartTotal", Long.valueOf(cartBO.getTotalAmount(cart)));
            request.setAttribute("receiverName", receiverName);
            request.setAttribute("receiverPhone", receiverPhone);
            request.setAttribute("shippingAddress", shippingAddress);
            request.setAttribute("paymentMethod", paymentMethod);
            request.setAttribute("note", note);
            request.setAttribute("pageTitle", "Thanh toán đơn hàng");
            forward(request, response, "/WEB-INF/views/customer/checkout.jsp");
        } catch (SQLException e) {
            throw new ServletException("Lỗi xử lý đặt hàng", e);
        }
    }
}
