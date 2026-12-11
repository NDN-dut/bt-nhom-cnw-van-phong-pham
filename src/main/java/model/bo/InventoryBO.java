package model.bo;

import model.bean.Product;
import model.bean.StockMovement;
import model.dao.InventoryDAO;
import model.dao.ProductDAO;
import util.ValidationUtil;

import java.sql.SQLException;
import java.util.List;
import java.util.UUID;

public class InventoryBO {
    public static final int LOW_STOCK_THRESHOLD = InventoryDAO.LOW_STOCK_THRESHOLD;
    private final InventoryDAO inventoryDAO = new InventoryDAO();
    private final ProductDAO productDAO = new ProductDAO();

    public int countProducts(String keyword, String stockFilter) throws SQLException {
        return productDAO.countInventory(keyword, stockFilter);
    }

    public List<Product> searchProducts(String keyword, String stockFilter, int page, int pageSize)
            throws SQLException {
        return productDAO.searchInventory(keyword, stockFilter, page, pageSize);
    }

    public int countMovements(Integer productId) throws SQLException {
        return inventoryDAO.countMovements(productId);
    }

    public List<StockMovement> getMovements(Integer productId, int page, int pageSize) throws SQLException {
        return inventoryDAO.findMovements(productId, page, pageSize);
    }

    public boolean adjust(int productId, int amount, int actorId, String reason, String requestId) throws SQLException {
        if (productId <= 0 || amount == 0) {
            throw new IllegalArgumentException("Vui lòng nhập số lượng tăng hoặc giảm khác 0.");
        }
        String cleanReason = ValidationUtil.trim(reason);
        if (cleanReason.isEmpty() || cleanReason.length() > 255) {
            throw new IllegalArgumentException("Vui lòng nhập lý do trong tối đa 255 ký tự.");
        }
        String cleanRequestId = ValidationUtil.trim(requestId);
        try {
            if (!UUID.fromString(cleanRequestId).toString().equals(cleanRequestId)) {
                throw new IllegalArgumentException();
            }
        } catch (IllegalArgumentException e) {
            throw new IllegalArgumentException("Biểu mẫu không hợp lệ. Vui lòng tải lại trang.");
        }
        return inventoryDAO.adjust(productId, amount, actorId, cleanReason, cleanRequestId);
    }
}
