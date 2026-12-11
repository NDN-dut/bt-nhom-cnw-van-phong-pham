package model.bo;

import model.bean.CartItem;
import model.bean.Product;
import model.dao.ProductDAO;

import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

public class CartBO {
    private final ProductDAO productDAO = new ProductDAO();

    public void addToCart(Map<Integer, CartItem> cart, int productId, int quantity) throws SQLException {
        if (quantity <= 0) {
            throw new IllegalArgumentException("Số lượng thêm vào giỏ phải lớn hơn 0.");
        }
        Product product = productDAO.findById(productId);
        if (product == null || !product.isActive()) {
            throw new IllegalArgumentException("Sản phẩm không tồn tại hoặc đã ngừng kinh doanh.");
        }
        if (product.getStock() <= 0) {
            throw new IllegalArgumentException("Sản phẩm \"" + product.getName() + "\" hiện đã hết hàng.");
        }

        CartItem existing = cart.get(Integer.valueOf(productId));
        long newQty = (existing == null ? 0L : existing.getQuantity()) + quantity;
        if (newQty > product.getStock()) {
            throw new IllegalArgumentException(
                    "Số lượng vượt quá tồn kho hiện tại (chỉ còn " + product.getStock() + " " + product.getUnit() + ").");
        }
        cart.put(Integer.valueOf(productId), new CartItem(product, (int) newQty));
    }

    public void updateQuantity(Map<Integer, CartItem> cart, int productId, long quantity) throws SQLException {
        Integer key = Integer.valueOf(productId);
        if (!cart.containsKey(key)) {
            return;
        }
        if (quantity <= 0) {
            cart.remove(key);
            return;
        }
        Product product = productDAO.findById(productId);
        if (product == null || !product.isActive()) {
            cart.remove(key);
            throw new IllegalArgumentException("Sản phẩm đã ngừng kinh doanh và được gỡ khỏi giỏ hàng.");
        }
        if (quantity > product.getStock()) {
            throw new IllegalArgumentException(
                    "Sản phẩm \"" + product.getName() + "\" chỉ còn " + product.getStock() + " trong kho.");
        }
        cart.put(key, new CartItem(product, (int) quantity));
    }

    public void removeItem(Map<Integer, CartItem> cart, int productId) {
        if (cart != null) {
            cart.remove(Integer.valueOf(productId));
        }
    }

    public int getTotalQuantity(Map<Integer, CartItem> cart) {
        if (cart == null) {
            return 0;
        }
        int total = 0;
        for (CartItem item : cart.values()) {
            total += item.getQuantity();
        }
        return total;
    }

    public long getTotalAmount(Map<Integer, CartItem> cart) {
        if (cart == null) {
            return 0L;
        }
        long total = 0L;
        for (CartItem item : cart.values()) {
            total += item.getLineTotal();
        }
        return total;
    }

    public List<CartItem> toList(Map<Integer, CartItem> cart) {
        if (cart == null) {
            return new ArrayList<CartItem>();
        }
        return new ArrayList<CartItem>(cart.values());
    }
}
