package model.bo;

import model.bean.CartItem;
import model.bean.DashboardStats;
import model.bean.Order;
import model.bean.OrderDateRange;
import model.bean.SalesReport;
import model.bean.User;
import model.dao.OrderDAO;
import util.ValidationUtil;

import java.sql.SQLException;
import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

public class OrderBO {
    private static final Set<String> VALID_STATUSES = new HashSet<String>(
            Arrays.asList("PENDING", "COMPLETED", "CANCELLED")
    );

    private final OrderDAO orderDAO = new OrderDAO();
    private final CartBO cartBO = new CartBO();

    public Order placeOrder(User user, Map<Integer, CartItem> cart, String receiverName,
                            String receiverPhone, String shippingAddress,
                            String paymentMethod, String note) throws SQLException {
        return placeOrder(user, cart, receiverName, receiverPhone, shippingAddress, paymentMethod, note, null);
    }

    public Order findByCheckoutRequest(int userId, String requestId) throws SQLException {
        return orderDAO.findByCheckoutRequest(userId, requestId);
    }

    public Order placeOrder(User user, Map<Integer, CartItem> cart, String receiverName,
                            String receiverPhone, String shippingAddress, String paymentMethod,
                            String note, String requestId) throws SQLException {
        if (user == null) {
            throw new IllegalArgumentException("Vui lòng đăng nhập để đặt hàng.");
        }
        if (cart == null || cart.isEmpty()) {
            throw new IllegalArgumentException("Giỏ hàng của bạn đang trống.");
        }

        String cleanName = ValidationUtil.trim(receiverName);
        String cleanPhone = ValidationUtil.trim(receiverPhone);
        String cleanAddress = ValidationUtil.trim(shippingAddress);
        String cleanMethod = "BANK_TRANSFER".equalsIgnoreCase(paymentMethod) ? "BANK_TRANSFER" : "COD";
        String cleanNote = ValidationUtil.trim(note);

        if (cleanName.isEmpty()) {
            throw new IllegalArgumentException("Vui lòng nhập họ tên người nhận hàng.");
        }
        if (!ValidationUtil.isValidPhone(cleanPhone)) {
            throw new IllegalArgumentException("Số điện thoại người nhận không hợp lệ.");
        }
        if (cleanAddress.isEmpty()) {
            throw new IllegalArgumentException("Vui lòng nhập địa chỉ giao hàng.");
        }

        Order order = new Order();
        order.setUserId(user.getId());
        order.setCheckoutRequestId(requestId);
        order.setReceiverName(cleanName);
        order.setReceiverPhone(cleanPhone);
        order.setShippingAddress(cleanAddress);
        order.setPaymentMethod(cleanMethod);
        order.setNote(cleanNote);

        try {
            return orderDAO.createOrder(order, cartBO.toList(cart));
        } catch (java.sql.SQLIntegrityConstraintViolationException e) {
            Order existing = orderDAO.findByCheckoutRequest(user.getId(), requestId);
            if (existing != null) {
                return existing;
            }
            throw e;
        }
    }

    public List<Order> getOrdersByUser(int userId) throws SQLException {
        return orderDAO.findByUserId(userId);
    }

    public Order getOrderDetailForUser(int orderId, int userId) throws SQLException {
        Order order = orderDAO.findById(orderId);
        if (order == null || order.getUserId() != userId) {
            return null;
        }
        return order;
    }

    public void cancelByCustomer(int orderId, int userId) throws SQLException {
        orderDAO.cancelByCustomer(orderId, userId);
    }

    public List<Order> getAllForAdmin(String status, String keyword, OrderDateRange dates, int page, int pageSize)
            throws SQLException {
        return orderDAO.findAll(status, keyword, dates, page, pageSize);
    }

    public int countForAdmin(String status, String keyword, OrderDateRange dates) throws SQLException {
        return orderDAO.countOrders(status, keyword, dates);
    }

    public String normalizeStatusFilter(String status) {
        String clean = ValidationUtil.trim(status);
        return VALID_STATUSES.contains(clean) ? clean : "";
    }

    public SalesReport getSalesReport(OrderDateRange dates) throws SQLException {
        return orderDAO.getSalesReport(dates);
    }

    public Order getOrderDetailForAdmin(int orderId) throws SQLException {
        return orderDAO.findById(orderId);
    }

    public List<Order> getRecentOrders(int limit) throws SQLException {
        return orderDAO.findRecent(limit);
    }

    public void updateStatusByAdmin(int orderId, String newStatus, String reason, int actorId) throws SQLException {
        if (!"COMPLETED".equals(newStatus) && !"CANCELLED".equals(newStatus)) {
            throw new IllegalArgumentException("Trạng thái đơn hàng không hợp lệ.");
        }
        String cancellationReason = null;
        if ("CANCELLED".equals(newStatus)) {
            cancellationReason = ValidationUtil.trim(reason);
            if (cancellationReason.isEmpty() || cancellationReason.length() > 255) {
                throw new IllegalArgumentException("Vui lòng nhập lý do hủy trong tối đa 255 ký tự.");
            }
        }
        if (!orderDAO.updateStatus(orderId, newStatus, cancellationReason, actorId)) {
            throw new IllegalArgumentException("Không tìm thấy đơn hàng cần cập nhật.");
        }
    }

    public DashboardStats getDashboardStats() throws SQLException {
        return orderDAO.getDashboardStats(InventoryBO.LOW_STOCK_THRESHOLD);
    }
}
