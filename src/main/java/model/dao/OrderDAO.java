package model.dao;

import model.bean.CartItem;
import model.bean.DashboardStats;
import model.bean.Order;
import model.bean.OrderItem;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Random;

public class OrderDAO {
    private static final Random RANDOM = new Random();

    private Order mapOrder(ResultSet rs) throws SQLException {
        Order o = new Order();
        o.setId(rs.getInt("id"));
        o.setOrderCode(rs.getString("order_code"));
        o.setUserId(rs.getInt("user_id"));
        o.setUsername(rs.getString("username"));
        o.setReceiverName(rs.getString("receiver_name"));
        o.setReceiverPhone(rs.getString("receiver_phone"));
        o.setShippingAddress(rs.getString("shipping_address"));
        o.setPaymentMethod(rs.getString("payment_method"));
        o.setNote(rs.getString("note"));
        o.setTotalAmount(rs.getLong("total_amount"));
        o.setStatus(rs.getString("status"));
        o.setCreatedAt(rs.getTimestamp("created_at"));
        o.setUpdatedAt(rs.getTimestamp("updated_at"));
        return o;
    }

    private OrderItem mapItem(ResultSet rs) throws SQLException {
        OrderItem item = new OrderItem();
        item.setId(rs.getInt("id"));
        item.setOrderId(rs.getInt("order_id"));
        item.setProductId(rs.getInt("product_id"));
        item.setProductName(rs.getString("product_name"));
        item.setUnitPrice(rs.getLong("unit_price"));
        item.setQuantity(rs.getInt("quantity"));
        item.setLineTotal(rs.getLong("line_total"));
        return item;
    }

    public Order createOrder(Order order, List<CartItem> cartItems) throws SQLException {
        String selectProductSql = "SELECT id, name, price, stock, active FROM products WHERE id = ? FOR UPDATE";
        String deductStockSql = "UPDATE products SET stock = stock - ? WHERE id = ? AND stock >= ? AND active = 1";
        String insertOrderSql = "INSERT INTO orders (order_code, user_id, receiver_name, receiver_phone, "
                + "shipping_address, payment_method, note, total_amount, status) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'PENDING')";
        String insertItemSql = "INSERT INTO order_items (order_id, product_id, product_name, unit_price, quantity, line_total) "
                + "VALUES (?, ?, ?, ?, ?, ?)";

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            List<OrderItem> verifiedItems = new ArrayList<OrderItem>();
            long totalAmount = 0L;

            for (int i = 0; i < cartItems.size(); i++) {
                CartItem ci = cartItems.get(i);
                int productId = ci.getProduct().getId();
                int qty = ci.getQuantity();
                if (qty <= 0) {
                    throw new IllegalStateException("Số lượng sản phẩm không hợp lệ.");
                }

                String dbName;
                long dbPrice;
                int dbStock;
                boolean dbActive;
                try (PreparedStatement ps = conn.prepareStatement(selectProductSql)) {
                    ps.setInt(1, productId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            throw new IllegalStateException("Sản phẩm không tồn tại trong hệ thống.");
                        }
                        dbName = rs.getString("name");
                        dbPrice = rs.getLong("price");
                        dbStock = rs.getInt("stock");
                        dbActive = rs.getBoolean("active");
                    }
                }

                if (!dbActive) {
                    throw new IllegalStateException("Sản phẩm \"" + dbName + "\" hiện đã ngừng kinh doanh.");
                }
                if (dbStock < qty) {
                    throw new IllegalStateException("Sản phẩm \"" + dbName + "\" chỉ còn " + dbStock + " sản phẩm trong kho.");
                }

                try (PreparedStatement deductPs = conn.prepareStatement(deductStockSql)) {
                    deductPs.setInt(1, qty);
                    deductPs.setInt(2, productId);
                    deductPs.setInt(3, qty);
                    if (deductPs.executeUpdate() == 0) {
                        throw new IllegalStateException("Không thể giữ tồn kho cho sản phẩm \"" + dbName + "\".");
                    }
                }

                long lineTotal = dbPrice * (long) qty;
                totalAmount += lineTotal;

                OrderItem oi = new OrderItem();
                oi.setProductId(productId);
                oi.setProductName(dbName);
                oi.setUnitPrice(dbPrice);
                oi.setQuantity(qty);
                oi.setLineTotal(lineTotal);
                verifiedItems.add(oi);
            }

            String orderCode = generateOrderCode();
            order.setOrderCode(orderCode);
            order.setTotalAmount(totalAmount);
            order.setStatus("PENDING");

            int orderId;
            try (PreparedStatement orderPs = conn.prepareStatement(insertOrderSql, Statement.RETURN_GENERATED_KEYS)) {
                orderPs.setString(1, orderCode);
                orderPs.setInt(2, order.getUserId());
                orderPs.setString(3, order.getReceiverName());
                orderPs.setString(4, order.getReceiverPhone());
                orderPs.setString(5, order.getShippingAddress());
                orderPs.setString(6, order.getPaymentMethod());
                orderPs.setString(7, order.getNote() == null ? "" : order.getNote());
                orderPs.setLong(8, totalAmount);
                orderPs.executeUpdate();
                try (ResultSet keys = orderPs.getGeneratedKeys()) {
                    if (!keys.next()) {
                        throw new SQLException("Không tạo được mã đơn hàng.");
                    }
                    orderId = keys.getInt(1);
                }
            }
            order.setId(orderId);

            try (PreparedStatement itemPs = conn.prepareStatement(insertItemSql)) {
                for (int i = 0; i < verifiedItems.size(); i++) {
                    OrderItem oi = verifiedItems.get(i);
                    oi.setOrderId(orderId);
                    itemPs.setInt(1, orderId);
                    itemPs.setInt(2, oi.getProductId());
                    itemPs.setString(3, oi.getProductName());
                    itemPs.setLong(4, oi.getUnitPrice());
                    itemPs.setInt(5, oi.getQuantity());
                    itemPs.setLong(6, oi.getLineTotal());
                    itemPs.addBatch();
                }
                itemPs.executeBatch();
            }

            conn.commit();
            order.setItems(verifiedItems);
            return order;
        } catch (SQLException e) {
            rollbackQuietly(conn);
            throw e;
        } catch (RuntimeException e) {
            rollbackQuietly(conn);
            throw e;
        } finally {
            closeQuietly(conn);
        }
    }

    public Order findById(int orderId) throws SQLException {
        String sql = "SELECT o.*, u.username FROM orders o JOIN users u ON o.user_id = u.id WHERE o.id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Order order = mapOrder(rs);
                    order.setItems(findItemsByOrderId(conn, orderId));
                    return order;
                }
            }
        }
        return null;
    }

    private List<OrderItem> findItemsByOrderId(Connection conn, int orderId) throws SQLException {
        String sql = "SELECT * FROM order_items WHERE order_id = ? ORDER BY id ASC";
        List<OrderItem> items = new ArrayList<OrderItem>();
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    items.add(mapItem(rs));
                }
            }
        }
        return items;
    }

    public List<Order> findByUserId(int userId) throws SQLException {
        String sql = "SELECT o.*, u.username FROM orders o JOIN users u ON o.user_id = u.id "
                + "WHERE o.user_id = ? ORDER BY o.created_at DESC, o.id DESC";
        List<Order> list = new ArrayList<Order>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapOrder(rs));
                }
            }
        }
        return list;
    }

    public List<Order> findAll(String status, String keyword) throws SQLException {
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT o.*, u.username FROM orders o JOIN users u ON o.user_id = u.id WHERE 1=1 ");
        List<String> params = new ArrayList<String>();
        if (status != null && !status.trim().isEmpty()) {
            sql.append(" AND o.status = ?");
            params.add(status.trim());
        }
        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append(" AND (o.order_code LIKE ? OR o.receiver_name LIKE ? OR o.receiver_phone LIKE ? OR u.username LIKE ?)");
            String pattern = "%" + keyword.trim() + "%";
            params.add(pattern);
            params.add(pattern);
            params.add(pattern);
            params.add(pattern);
        }
        sql.append(" ORDER BY o.created_at DESC, o.id DESC");

        List<Order> list = new ArrayList<Order>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setString(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapOrder(rs));
                }
            }
        }
        return list;
    }

    public List<Order> findRecent(int limit) throws SQLException {
        String sql = "SELECT o.*, u.username FROM orders o JOIN users u ON o.user_id = u.id "
                + "ORDER BY o.created_at DESC, o.id DESC LIMIT ?";
        List<Order> list = new ArrayList<Order>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapOrder(rs));
                }
            }
        }
        return list;
    }

    public boolean updateStatus(int orderId, String newStatus) throws SQLException {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            String currentStatus = null;
            try (PreparedStatement ps = conn.prepareStatement("SELECT status FROM orders WHERE id = ? FOR UPDATE")) {
                ps.setInt(1, orderId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        currentStatus = rs.getString("status");
                    }
                }
            }
            if (currentStatus == null) {
                conn.rollback();
                return false;
            }
            if ("CANCELLED".equals(currentStatus) || "COMPLETED".equals(currentStatus)) {
                conn.rollback();
                throw new IllegalStateException("Không thể thay đổi trạng thái đơn hàng đã hoàn thành hoặc đã hủy.");
            }
            if (currentStatus.equals(newStatus)) {
                conn.rollback();
                return true;
            }

            try (PreparedStatement upd = conn.prepareStatement("UPDATE orders SET status = ? WHERE id = ?")) {
                upd.setString(1, newStatus);
                upd.setInt(2, orderId);
                upd.executeUpdate();
            }

            if ("CANCELLED".equals(newStatus)) {
                restoreStockForOrder(conn, orderId);
            }

            conn.commit();
            return true;
        } catch (SQLException e) {
            rollbackQuietly(conn);
            throw e;
        } catch (RuntimeException e) {
            rollbackQuietly(conn);
            throw e;
        } finally {
            closeQuietly(conn);
        }
    }

    public boolean cancelByCustomer(int orderId, int userId) throws SQLException {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            String currentStatus = null;
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT status FROM orders WHERE id = ? AND user_id = ? FOR UPDATE")) {
                ps.setInt(1, orderId);
                ps.setInt(2, userId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        currentStatus = rs.getString("status");
                    }
                }
            }
            if (currentStatus == null) {
                conn.rollback();
                throw new IllegalStateException("Không tìm thấy đơn hàng của bạn.");
            }
            if (!"PENDING".equals(currentStatus)) {
                conn.rollback();
                throw new IllegalStateException("Chỉ có thể hủy đơn hàng khi đang ở trạng thái Chờ xác nhận.");
            }

            try (PreparedStatement upd = conn.prepareStatement(
                    "UPDATE orders SET status = 'CANCELLED' WHERE id = ?")) {
                upd.setInt(1, orderId);
                upd.executeUpdate();
            }
            restoreStockForOrder(conn, orderId);

            conn.commit();
            return true;
        } catch (SQLException e) {
            rollbackQuietly(conn);
            throw e;
        } catch (RuntimeException e) {
            rollbackQuietly(conn);
            throw e;
        } finally {
            closeQuietly(conn);
        }
    }

    private void restoreStockForOrder(Connection conn, int orderId) throws SQLException {
        List<OrderItem> items = findItemsByOrderId(conn, orderId);
        try (PreparedStatement ps = conn.prepareStatement("UPDATE products SET stock = stock + ? WHERE id = ?")) {
            for (int i = 0; i < items.size(); i++) {
                OrderItem oi = items.get(i);
                ps.setInt(1, oi.getQuantity());
                ps.setInt(2, oi.getProductId());
                ps.addBatch();
            }
            ps.executeBatch();
        }
    }

    public DashboardStats getDashboardStats(int lowStockThreshold) throws SQLException {
        DashboardStats stats = new DashboardStats();
        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT "
                            + "COALESCE(SUM(CASE WHEN status = 'COMPLETED' THEN total_amount ELSE 0 END), 0) AS revenue, "
                            + "COUNT(*) AS total_orders, "
                            + "SUM(CASE WHEN status = 'PENDING' THEN 1 ELSE 0 END) AS pending_orders "
                            + "FROM orders");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    stats.setTotalRevenue(rs.getLong("revenue"));
                    stats.setTotalOrders(rs.getInt("total_orders"));
                    stats.setPendingOrders(rs.getInt("pending_orders"));
                }
            }
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COUNT(*) AS total_products, "
                            + "SUM(CASE WHEN active = 1 AND stock <= ? THEN 1 ELSE 0 END) AS low_stock "
                            + "FROM products")) {
                ps.setInt(1, lowStockThreshold);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        stats.setTotalProducts(rs.getInt("total_products"));
                        stats.setLowStockProducts(rs.getInt("low_stock"));
                    }
                }
            }
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COUNT(*) FROM users WHERE role = 'CUSTOMER'");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    stats.setTotalCustomers(rs.getInt(1));
                }
            }
        }
        return stats;
    }

    private String generateOrderCode() {
        String datePart = new SimpleDateFormat("yyyyMMdd").format(new Date());
        int randomNum = 1000 + RANDOM.nextInt(9000);
        return "VPP" + datePart + "-" + randomNum;
    }

    private void rollbackQuietly(Connection conn) {
        if (conn != null) {
            try {
                conn.rollback();
            } catch (SQLException ignored) {
            }
        }
    }

    private void closeQuietly(Connection conn) {
        if (conn != null) {
            try {
                conn.setAutoCommit(true);
                conn.close();
            } catch (SQLException ignored) {
            }
        }
    }
}
