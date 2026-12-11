package model.dao;

import model.bean.CartItem;
import model.bean.DashboardStats;
import model.bean.Order;
import model.bean.OrderItem;
import model.bean.OrderDateRange;
import model.bean.SalesReport;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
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
        o.setCancellationReason(rs.getString("cancellation_reason"));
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
        String checkStockSql = "SELECT name, price, stock, active FROM products WHERE id = ? FOR UPDATE";
        String insertOrderSql = "INSERT INTO orders (order_code, user_id, receiver_name, receiver_phone, "
                + "shipping_address, payment_method, note, total_amount, status, checkout_request_id) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'PENDING', ?)";
        String insertItemSql = "INSERT INTO order_items (order_id, product_id, product_name, unit_price, quantity, line_total) "
                + "VALUES (?, ?, ?, ?, ?, ?)";

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            Map<Integer, OrderItem> itemsByProduct = new HashMap<>();
            long totalAmount = 0L;

            // Lock products in a consistent order across checkouts and cancellations.
            List<CartItem> lockOrder = new ArrayList<>(cartItems);
            lockOrder.sort(Comparator.comparingInt(item -> item.getProduct().getId()));
            for (CartItem ci : lockOrder) {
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
                        itemsByProduct.put(productId, oi);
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
                ps.setString(9, order.getCheckoutRequestId());
                ps.executeUpdate();
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    keys.next();
                    orderId = keys.getInt(1);
                }
            }
            order.setId(orderId);

            // Keep the original cart order for the order detail.
            List<OrderItem> items = new ArrayList<>();
            for (CartItem cartItem : cartItems) {
                OrderItem oi = itemsByProduct.get(cartItem.getProduct().getId());
                items.add(oi);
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
                InventoryDAO.changeStock(conn, oi.getProductId(), -oi.getQuantity(),
                        order.getUserId(), "Đặt hàng " + orderCode, null);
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

    public Order findByCheckoutRequest(int userId, String requestId) throws SQLException {
        String sql = "SELECT o.*, u.username FROM orders o JOIN users u ON o.user_id=u.id"
                + " WHERE o.user_id=? AND o.checkout_request_id=?";
        try (Connection conn=DBConnection.getConnection(); PreparedStatement ps=conn.prepareStatement(sql)) {
            ps.setInt(1,userId);
            ps.setString(2,requestId);
            try (ResultSet rs=ps.executeQuery()) {
                return rs.next() ? mapOrder(rs) : null;
            }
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

    public List<Order> findAll(String status, String keyword, OrderDateRange dates, int page, int pageSize)
            throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT o.*, u.username FROM orders o JOIN users u ON o.user_id = u.id WHERE 1=1");
        List<String> params = new ArrayList<>();
        appendOrderFilters(sql, params, status, keyword, dates);
        sql.append(" ORDER BY o.created_at DESC, o.id DESC LIMIT ? OFFSET ?");
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            int index = bindStrings(ps, params);
            ps.setInt(index++, pageSize);
            ps.setLong(index, (long) (page - 1) * pageSize);
            List<Order> orders = new ArrayList<>();
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    orders.add(mapOrder(rs));
                }
            }
            return orders;
        }
    }

    public int countOrders(String status, String keyword, OrderDateRange dates) throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT COUNT(*) FROM orders o JOIN users u ON o.user_id = u.id WHERE 1=1");
        List<String> params = new ArrayList<>();
        appendOrderFilters(sql, params, status, keyword, dates);
        try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            bindStrings(ps, params);
            try (ResultSet rs = ps.executeQuery()) {
                rs.next();
                return rs.getInt(1);
            }
        }
    }

    private void appendOrderFilters(StringBuilder sql, List<String> params, String status, String keyword,
                                    OrderDateRange dates) {
        if (!status.isEmpty()) {
            sql.append(" AND o.status = ?");
            params.add(status);
        }
        if (!keyword.isEmpty()) {
            sql.append(" AND (o.order_code LIKE ? OR o.receiver_name LIKE ? OR o.receiver_phone LIKE ? OR u.username LIKE ?)");
            String pattern = "%" + keyword + "%";
            for (int i = 0; i < 4; i++) {
                params.add(pattern);
            }
        }
        appendDateRange(sql, params, dates);
    }

    private void appendDateRange(StringBuilder sql, List<String> params, OrderDateRange dates) {
        if (dates.getFrom() != null) {
            sql.append(" AND o.created_at >= ?");
            params.add(dates.getFrom().toString());
        }
        if (dates.getTo() != null) {
            sql.append(" AND o.created_at < ?");
            params.add(dates.getTo().plusDays(1).toString());
        }
    }

    private int bindStrings(PreparedStatement ps, List<String> params) throws SQLException {
        int index = 1;
        for (String value : params) {
            ps.setString(index++, value);
        }
        return index;
    }

    public SalesReport getSalesReport(OrderDateRange dates) throws SQLException {
        StringBuilder period = new StringBuilder();
        List<String> params = new ArrayList<>();
        appendDateRange(period, params, dates);
        String summarySql = "SELECT COALESCE(SUM(CASE WHEN o.status = 'COMPLETED' THEN o.total_amount END), 0) AS revenue,"
                + " COUNT(CASE WHEN o.status = 'PENDING' THEN 1 END) AS pending,"
                + " COUNT(CASE WHEN o.status = 'COMPLETED' THEN 1 END) AS completed,"
                + " COUNT(CASE WHEN o.status = 'CANCELLED' THEN 1 END) AS cancelled"
                + " FROM orders o WHERE 1=1" + period;
        try (Connection conn = DBConnection.getConnection()) {
            conn.setReadOnly(true);
            conn.setTransactionIsolation(Connection.TRANSACTION_REPEATABLE_READ);
            conn.setAutoCommit(false);
            try (PreparedStatement ps = conn.prepareStatement(summarySql)) {
                bindStrings(ps, params);
                SalesReport report;
                try (ResultSet rs = ps.executeQuery()) {
                    rs.next();
                    report = new SalesReport(rs.getLong("revenue"), rs.getLong("pending"), rs.getLong("completed"),
                            rs.getLong("cancelled"), findTopProducts(conn, period, params));
                }
                conn.commit();
                return report;
            } catch (SQLException | RuntimeException e) {
                conn.rollback();
                throw e;
            }
        }
    }

    private List<SalesReport.ProductSales> findTopProducts(Connection conn, StringBuilder period,
                                                          List<String> params) throws SQLException {
        String sql = "SELECT p.id, p.sku, p.name, SUM(i.quantity) AS quantity, SUM(i.line_total) AS revenue"
                + " FROM orders o JOIN order_items i ON o.id = i.order_id JOIN products p ON i.product_id = p.id"
                + " WHERE o.status = 'COMPLETED'" + period
                + " GROUP BY p.id, p.sku, p.name ORDER BY quantity DESC, revenue DESC, p.id ASC LIMIT 10";
        List<SalesReport.ProductSales> products = new ArrayList<>();
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            bindStrings(ps, params);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    products.add(new SalesReport.ProductSales(rs.getInt("id"), rs.getString("sku"),
                            rs.getString("name"), rs.getLong("quantity"), rs.getLong("revenue")));
                }
            }
        }
        return products;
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

    public boolean updateStatus(int orderId, String newStatus, String reason, int actorId) throws SQLException {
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

            try (PreparedStatement ps = conn.prepareStatement(
                    "UPDATE orders SET status = ?, cancellation_reason = ? WHERE id = ?")) {
                ps.setString(1, newStatus);
                ps.setString(2, reason);
                ps.setInt(3, orderId);
                ps.executeUpdate();
            }

            if ("CANCELLED".equals(newStatus)) {
                restoreStockForOrder(conn, orderId, actorId);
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

            try (PreparedStatement ps = conn.prepareStatement(
                    "UPDATE orders SET status = 'CANCELLED', cancellation_reason = ? WHERE id = ?")) {
                ps.setString(1, "Khách hàng tự hủy đơn.");
                ps.setInt(2, orderId);
                ps.executeUpdate();
            }
            restoreStockForOrder(conn, orderId, userId);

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
                ? "SELECT status FROM orders WHERE id = ? FOR UPDATE"
                : "SELECT status FROM orders WHERE id = ? AND user_id = ? FOR UPDATE";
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

    private void restoreStockForOrder(Connection conn, int orderId, int actorId) throws SQLException {
        List<OrderItem> items = findItemsByOrderId(conn, orderId);
        items.sort(Comparator.comparingInt(OrderItem::getProductId));
        for (OrderItem item : items) {
            InventoryDAO.changeStock(conn, item.getProductId(), item.getQuantity(), actorId,
                    "Hoàn kho khi hủy đơn #" + orderId, null);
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
