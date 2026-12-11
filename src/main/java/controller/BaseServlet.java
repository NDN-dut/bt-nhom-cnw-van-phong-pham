package controller;

import model.bean.CartItem;
import model.bean.User;
import model.bo.CartBO;
import model.bo.CategoryBO;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import java.util.LinkedHashMap;
import java.util.Map;

public abstract class BaseServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    protected final CategoryBO categoryBO = new CategoryBO();
    protected final CartBO cartBO = new CartBO();

    protected void forward(HttpServletRequest request, HttpServletResponse response, String viewPath)
            throws ServletException, IOException {
        request.setAttribute("storeInfo", model.bean.StoreInfo.INSTANCE);
        request.setAttribute("publicCsrfToken", util.FormTokens.get(request.getSession(true), "publicCsrfToken"));
        request.getRequestDispatcher(viewPath).forward(request, response);
    }

    protected void loadStorefrontNav(HttpServletRequest request) throws SQLException {
        request.setAttribute("navCategories", categoryBO.getAllForStorefront());
        syncCartCount(request.getSession(false));
    }

    protected User getCurrentUser(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        return session == null ? null : (User) session.getAttribute("currentUser");
    }

    @SuppressWarnings("unchecked")
    protected Map<Integer, CartItem> getOrCreateCart(HttpSession session) {
        synchronized (session) {
            Map<Integer, CartItem> cart = (Map<Integer, CartItem>) session.getAttribute("cart");
            if (cart == null) {
                cart = new LinkedHashMap<Integer, CartItem>();
                session.setAttribute("cart", cart);
            }
            return cart;
        }
    }

    @SuppressWarnings("unchecked")
    protected void syncCartCount(HttpSession session) {
        if (session == null) {
            return;
        }
        Map<Integer, CartItem> cart = (Map<Integer, CartItem>) session.getAttribute("cart");
        if (cart == null) {
            return;
        }
        synchronized (cart) {
            session.setAttribute("cartCount", Integer.valueOf(cartBO.getTotalQuantity(cart)));
        }
    }

    protected void loadCartContents(HttpServletRequest request, Map<Integer, CartItem> cart) {
        synchronized (cart) {
            request.setAttribute("cartItems", cartBO.toList(cart));
            request.setAttribute("cartTotal", Long.valueOf(cartBO.getTotalAmount(cart)));
            request.setAttribute("cartQuantity", Integer.valueOf(cartBO.getTotalQuantity(cart)));
        }
    }

    protected void setFlashSuccess(HttpServletRequest request, String message) {
        request.getSession(true).setAttribute("flashSuccess", message);
    }

    protected void setFlashError(HttpServletRequest request, String message) {
        request.getSession(true).setAttribute("flashError", message);
    }
}
