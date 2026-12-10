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

    /**
     * Tao don hang don gian: kiem tra ton kho -> luu don hang -> luu chi tiet -> tru ton kho.
     */
    public Order createOrder(Order order, List<CartItem> cartItems) throws SQLException {
        String checkStockSql = "SELECT name, price, stock, active FROM products WHERE id = ?";
        String insertOrderSql = "INSERT INTO orders (order_code, user_id, receiver_name, receiver_phone, "
                + "shipping_address, payment_method, note, total_amount, status) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'PENDING')";
        String insertItemSql = "INSERT INTO order_items (order_id, product_id, product_name, unit_price, quantity, line_total) "
                + "VALUES (?, ?, ?, ?, ?, ?)";
        String deductStockSql = "UPDATE products SET stock = stock - ? WHERE id = ?";

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            List<OrderItem> items = new ArrayList<OrderItem>();
            long totalAmount = 0L;

            // Buoc 1: Kiem tra ton kho va tinh tong tien
            for (int i = 0; i < cartItems.size(); i++) {
                CartItem ci = cartItems.get(i);
                int productId = ci.getProduct().getId();
                int qty = ci.getQuantity();

                try (PreparedStatement ps = conn.prepareStatement(checkStockSql)) {
                    ps.setInt(1, productId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next() || !rs.getBoolean("active")) {
                            throw new IllegalStateException("Sản phẩm không tồn tại hoặc đã ngừng bán.");
                        }
                        String name = rs.getString("name");
                        long price = rs.getLong("price");
                        int stock = rs.getInt("stock");
                        if (stock < qty) {
                            throw new IllegalStateException("Sản phẩm \"" + name + "\" chỉ còn " + stock + " trong kho.");
                        }
                        long lineTotal = price * (long) qty;
                        totalAmount += lineTotal;

                        OrderItem oi = new OrderItem();
                        oi.setProductId(productId);
                        oi.setProductName(name);
                        oi.setUnitPrice(price);
                        oi.setQuantity(qty);
                        oi.setLineTotal(lineTotal);
                        items.add(oi);
                    }
                }
            }

            // Buoc 2: Luu don hang
            String orderCode = generateOrderCode();
            order.setOrderCode(orderCode);
            order.setTotalAmount(totalAmount);
            order.setStatus("PENDING");

            int orderId;
            try (PreparedStatement ps = conn.prepareStatement(insertOrderSql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, orderCode);
                ps.setInt(2, order.getUserId());
                ps.setString(3, order.getReceiverName());
                ps.setString(4, order.getReceiverPhone());
                ps.setString(5, order.getShippingAddress());
                ps.setString(6, order.getPaymentMethod());
                ps.setString(7, order.getNote() == null ? "" : order.getNote());
                ps.setLong(8, totalAmount);
                ps.executeUpdate();
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    keys.next();
                    orderId = keys.getInt(1);
                }
            }
            order.setId(orderId);

            // Buoc 3: Luu chi tiet don hang va tru ton kho
            for (int i = 0; i < items.size(); i++) {
                OrderItem oi = items.get(i);
                oi.setOrderId(orderId);
                try (PreparedStatement ps = conn.prepareStatement(insertItemSql)) {
                    ps.setInt(1, orderId);
                    ps.setInt(2, oi.getProductId());
                    ps.setString(3, oi.getProductName());
                    ps.setLong(4, oi.getUnitPrice());
                    ps.setInt(5, oi.getQuantity());
                    ps.setLong(6, oi.getLineTotal());
                    ps.executeUpdate();
                }
                try (PreparedStatement ps = conn.prepareStatement(deductStockSql)) {
                    ps.setInt(1, oi.getQuantity());
                    ps.setInt(2, oi.getProductId());
                    ps.executeUpdate();
                }
            }

            conn.commit();
            order.setItems(items);
            return order;
        } catch (SQLException | RuntimeException e) {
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

            String currentStatus = getCurrentStatus(conn, orderId, null);
            if (currentStatus == null) {
                conn.rollback();
                return false;
            }
            if (!"PENDING".equals(currentStatus)) {
                conn.rollback();
                throw new IllegalStateException("Đơn hàng đã hoàn thành hoặc đã hủy, không thể thay đổi trạng thái.");
            }

            try (PreparedStatement ps = conn.prepareStatement("UPDATE orders SET status = ? WHERE id = ?")) {
                ps.setString(1, newStatus);
                ps.setInt(2, orderId);
                ps.executeUpdate();
            }

            if ("CANCELLED".equals(newStatus)) {
                restoreStockForOrder(conn, orderId);
            }

            conn.commit();
            return true;
        } catch (SQLException | RuntimeException e) {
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

            String currentStatus = getCurrentStatus(conn, orderId, Integer.valueOf(userId));
            if (currentStatus == null) {
                conn.rollback();
                throw new IllegalStateException("Không tìm thấy đơn hàng của bạn.");
            }
            if (!"PENDING".equals(currentStatus)) {
                conn.rollback();
                throw new IllegalStateException("Chỉ có thể hủy đơn hàng khi đang ở trạng thái Chờ xác nhận.");
            }

            try (PreparedStatement ps = conn.prepareStatement("UPDATE orders SET status = 'CANCELLED' WHERE id = ?")) {
                ps.setInt(1, orderId);
                ps.executeUpdate();
            }
            restoreStockForOrder(conn, orderId);

            conn.commit();
            return true;
        } catch (SQLException | RuntimeException e) {
            rollbackQuietly(conn);
            throw e;
        } finally {
            closeQuietly(conn);
        }
    }

    private String getCurrentStatus(Connection conn, int orderId, Integer userId) throws SQLException {
        String sql = userId == null
                ? "SELECT status FROM orders WHERE id = ?"
                : "SELECT status FROM orders WHERE id = ? AND user_id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            if (userId != null) {
                ps.setInt(2, userId.intValue());
            }
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getString("status") : null;
            }
        }
    }

    private void restoreStockForOrder(Connection conn, int orderId) throws SQLException {
        List<OrderItem> items = findItemsByOrderId(conn, orderId);
        for (int i = 0; i < items.size(); i++) {
            OrderItem oi = items.get(i);
            try (PreparedStatement ps = conn.prepareStatement("UPDATE products SET stock = stock + ? WHERE id = ?")) {
                ps.setInt(1, oi.getQuantity());
                ps.setInt(2, oi.getProductId());
                ps.executeUpdate();
            }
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
