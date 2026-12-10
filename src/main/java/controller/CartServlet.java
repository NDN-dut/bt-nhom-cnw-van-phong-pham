package controller;

import model.bean.CartItem;
import util.ValidationUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import java.util.Map;

@WebServlet("/cart")
public class CartServlet extends BaseServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            HttpSession session = request.getSession(true);
            Map<Integer, CartItem> cart = getOrCreateCart(session);
            cartBO.refreshCart(cart);
            loadStorefrontNav(request);

            request.setAttribute("cartItems", cartBO.toList(cart));
            request.setAttribute("cartTotal", Long.valueOf(cartBO.getTotalAmount(cart)));
            request.setAttribute("pageTitle", "Giỏ hàng");
            forward(request, response, "/WEB-INF/views/customer/cart.jsp");
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải giỏ hàng", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(true);
        Map<Integer, CartItem> cart = getOrCreateCart(session);
        String action = ValidationUtil.trim(request.getParameter("action"));
        int productId = ValidationUtil.parseInt(request.getParameter("productId"), 0);
        int quantity = ValidationUtil.parseInt(request.getParameter("quantity"), 1);

        try {
            if ("add".equals(action)) {
                cartBO.addToCart(cart, productId, quantity);
                setFlashSuccess(request, "Đã thêm sản phẩm vào giỏ hàng.");
            } else if ("update".equals(action)) {
                cartBO.updateQuantity(cart, productId, quantity);
                setFlashSuccess(request, "Đã cập nhật số lượng trong giỏ hàng.");
            } else if ("remove".equals(action)) {
                cartBO.removeItem(cart, productId);
                setFlashSuccess(request, "Đã xóa sản phẩm khỏi giỏ hàng.");
            } else if ("clear".equals(action)) {
                cart.clear();
                setFlashSuccess(request, "Đã làm trống giỏ hàng.");
            }
        } catch (IllegalArgumentException e) {
            setFlashError(request, e.getMessage());
        } catch (SQLException e) {
            throw new ServletException("Lỗi thao tác giỏ hàng", e);
        }

        syncCartCount(session);

        String returnTo = ValidationUtil.trim(request.getParameter("returnTo"));
        if ("add".equals(action) && !returnTo.isEmpty() && returnTo.startsWith(request.getContextPath() + "/")) {
            response.sendRedirect(returnTo);
        } else if ("buyNow".equals(action)) {
            try {
                cartBO.addToCart(cart, productId, quantity);
                syncCartCount(session);
                response.sendRedirect(request.getContextPath() + "/checkout");
                return;
            } catch (IllegalArgumentException e) {
                setFlashError(request, e.getMessage());
            } catch (SQLException e) {
                throw new ServletException("Lỗi mua ngay", e);
            }
            response.sendRedirect(request.getContextPath() + "/product?id=" + productId);
        } else {
            response.sendRedirect(request.getContextPath() + "/cart");
        }
    }
}
