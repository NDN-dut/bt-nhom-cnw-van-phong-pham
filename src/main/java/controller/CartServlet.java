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
    private static final String DRAWER_VIEW = "/WEB-INF/views/common/cart-drawer-content.jsp";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            HttpSession session = request.getSession(true);
            Map<Integer, CartItem> cart = getOrCreateCart(session);
            loadCartContents(request, cart);
            response.setHeader("Cache-Control", "no-store");
            if (isDrawerRequest(request)) {
                forward(request, response, DRAWER_VIEW);
                return;
            }

            loadStorefrontNav(request);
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
        boolean drawer = isDrawerRequest(request);
        String success = null;
        String error = null;

        synchronized (cart) {
            try {
                switch (action) {
                    case "add":
                    case "buyNow":
                        cartBO.addToCart(cart, productId, quantity);
                        if ("add".equals(action)) {
                            success = "Đã thêm sản phẩm vào giỏ hàng.";
                        }
                        break;
                    case "update":
                        cartBO.updateQuantity(cart, productId, quantity);
                        success = "Đã cập nhật số lượng trong giỏ hàng.";
                        break;
                    case "increase":
                    case "decrease":
                        CartItem item = cart.get(Integer.valueOf(productId));
                        if (item != null) {
                            long nextQuantity = item.getQuantity() + ("increase".equals(action) ? 1L : -1L);
                            cartBO.updateQuantity(cart, productId, Math.max(1L, nextQuantity));
                            success = "Đã cập nhật số lượng trong giỏ hàng.";
                        }
                        break;
                    case "remove":
                        cartBO.removeItem(cart, productId);
                        success = "Đã xóa sản phẩm khỏi giỏ hàng.";
                        break;
                    case "clear":
                        cart.clear();
                        success = "Đã làm trống giỏ hàng.";
                        break;
                    default:
                        break;
                }
            } catch (IllegalArgumentException e) {
                error = e.getMessage();
            } catch (SQLException e) {
                throw new ServletException("Lỗi thao tác giỏ hàng", e);
            }
            syncCartCount(session);
            if (drawer) {
                loadCartContents(request, cart);
            }
        }

        if (drawer) {
            response.setHeader("Cache-Control", "no-store");
            if (error != null) {
                response.setStatus(HttpServletResponse.SC_CONFLICT);
            }
            request.setAttribute("cartError", error);
            request.setAttribute("cartSuccess", success);
            forward(request, response, DRAWER_VIEW);
            return;
        }

        if (error != null) {
            setFlashError(request, error);
        } else if (success != null) {
            setFlashSuccess(request, success);
        }

        String returnTo = ValidationUtil.trim(request.getParameter("returnTo"));
        if ("add".equals(action) && !returnTo.isEmpty() && returnTo.startsWith(request.getContextPath() + "/")) {
            response.sendRedirect(returnTo);
        } else if ("buyNow".equals(action)) {
            response.sendRedirect(request.getContextPath() + (error == null ? "/checkout" : "/product?id=" + productId));
        } else {
            response.sendRedirect(request.getContextPath() + "/cart");
        }
    }

    private boolean isDrawerRequest(HttpServletRequest request) {
        return "drawer".equals(request.getParameter("view"));
    }
}
