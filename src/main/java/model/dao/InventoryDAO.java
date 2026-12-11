package model.dao;

import model.bean.StockMovement;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class InventoryDAO {
    public static final int LOW_STOCK_THRESHOLD = 10;
    public boolean adjust(int productId, int amount, int actorId, String reason, String requestId) throws SQLException {
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                boolean changed = changeStock(conn, productId, amount, actorId, reason, requestId);
                conn.commit();
                return changed;
            } catch (SQLException | RuntimeException e) {
                conn.rollback();
                throw e;
            }
        }
    }

    static boolean changeStock(Connection conn, int productId, int amount, int actorId,
                               String reason, String requestId) throws SQLException {
        int before;
        try (PreparedStatement ps = conn.prepareStatement("SELECT stock FROM products WHERE id = ? FOR UPDATE")) {
            ps.setInt(1, productId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    throw new IllegalArgumentException("Không tìm thấy sản phẩm trong kho.");
                }
                before = rs.getInt("stock");
            }
        }

        if (requestId != null && alreadyRecorded(conn, requestId, productId, amount, actorId, reason)) {
            return false;
        }
        long after = (long) before + amount;
        if (after < 0 || after > Integer.MAX_VALUE) {
            throw new IllegalArgumentException("Tồn kho sau điều chỉnh vượt giới hạn cho phép. Tồn hiện tại: " + before + ".");
        }
        try (PreparedStatement ps = conn.prepareStatement("UPDATE products SET stock = ? WHERE id = ?")) {
            ps.setInt(1, (int) after);
            ps.setInt(2, productId);
            ps.executeUpdate();
        }
        recordMovement(conn, productId, actorId, before, (int) after, reason, requestId);
        return true;
    }

    private static boolean alreadyRecorded(Connection conn, String requestId, int productId, int amount,
                                           int actorId, String reason) throws SQLException {
        String sql = "SELECT product_id, stock_after - stock_before AS amount, actor_id, reason"
                + " FROM stock_movements WHERE request_id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, requestId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    return false;
                }
                if (rs.getInt("product_id") != productId || rs.getInt("amount") != amount
                        || rs.getInt("actor_id") != actorId || !reason.equals(rs.getString("reason"))) {
                    throw new IllegalArgumentException("Biểu mẫu đã được sử dụng. Vui lòng tải lại trang.");
                }
                return true;
            }
        }
    }

    static void recordMovement(Connection conn, int productId, int actorId, int before, int after,
                               String reason, String requestId) throws SQLException {
        String sql = "INSERT INTO stock_movements"
                + " (product_id, product_sku, product_name, actor_id, stock_before, stock_after, reason, request_id)"
                + " SELECT id, sku, name, ?, ?, ?, ?, ? FROM products WHERE id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, actorId);
            ps.setInt(2, before);
            ps.setInt(3, after);
            ps.setString(4, reason);
            ps.setString(5, requestId);
            ps.setInt(6, productId);
            ps.executeUpdate();
        }
    }

    public int countMovements(Integer productId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM stock_movements" + (productId == null ? "" : " WHERE product_id = ?");
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            if (productId != null) {
                ps.setInt(1, productId);
            }
            try (ResultSet rs = ps.executeQuery()) {
                rs.next();
                return rs.getInt(1);
            }
        }
    }

    public List<StockMovement> findMovements(Integer productId, int page, int pageSize) throws SQLException {
        String sql = "SELECT m.*, u.username FROM stock_movements m JOIN users u ON u.id = m.actor_id"
                + (productId == null ? "" : " WHERE m.product_id = ?") + " ORDER BY m.id DESC LIMIT ? OFFSET ?";
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            int index = 1;
            if (productId != null) {
                ps.setInt(index++, productId);
            }
            ps.setInt(index++, pageSize);
            ps.setLong(index, (long) (page - 1) * pageSize);
            List<StockMovement> movements = new ArrayList<>();
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    movements.add(new StockMovement(rs.getString("product_sku"), rs.getString("product_name"),
                            rs.getString("username"), rs.getInt("stock_before"), rs.getInt("stock_after"),
                            rs.getString("reason"), rs.getTimestamp("created_at")));
                }
            }
            return movements;
        }
    }
}
