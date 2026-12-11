package model.bean;

import java.io.Serializable;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class Order implements Serializable {
    private static final long serialVersionUID = 1L;

    private int id;
    private String orderCode;
    private int userId;
    private String username;
    private String receiverName;
    private String receiverPhone;
    private String shippingAddress;
    private String paymentMethod; // COD | BANK_TRANSFER
    private String note;
    private long totalAmount;
    private String status; // PENDING | COMPLETED | CANCELLED
    private String cancellationReason;
    private String checkoutRequestId;
    private Timestamp createdAt;
    private Timestamp updatedAt;
    private List<OrderItem> items = new ArrayList<OrderItem>();

    public Order() {
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getOrderCode() {
        return orderCode;
    }

    public void setOrderCode(String orderCode) {
        this.orderCode = orderCode;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getReceiverName() {
        return receiverName;
    }

    public void setReceiverName(String receiverName) {
        this.receiverName = receiverName;
    }

    public String getReceiverPhone() {
        return receiverPhone;
    }

    public void setReceiverPhone(String receiverPhone) {
        this.receiverPhone = receiverPhone;
    }

    public String getShippingAddress() {
        return shippingAddress;
    }

    public void setShippingAddress(String shippingAddress) {
        this.shippingAddress = shippingAddress;
    }

    public String getPaymentMethod() {
        return paymentMethod;
    }

    public void setPaymentMethod(String paymentMethod) {
        this.paymentMethod = paymentMethod;
    }

    public String getPaymentMethodLabel() {
        if ("BANK_TRANSFER".equalsIgnoreCase(paymentMethod)) {
            return "Chuyển khoản ngân hàng";
        }
        return "Thanh toán khi nhận hàng (COD)";
    }

    public String getNote() {
        return note;
    }

    public void setNote(String note) {
        this.note = note;
    }

    public long getTotalAmount() {
        return totalAmount;
    }

    public void setTotalAmount(long totalAmount) {
        this.totalAmount = totalAmount;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getStatusLabel() {
        if ("PENDING".equals(status)) {
            return "Chờ xác nhận";
        } else if ("COMPLETED".equals(status)) {
            return "Hoàn thành";
        } else if ("CANCELLED".equals(status)) {
            return "Đã hủy";
        }
        return status;
    }

    public String getStatusBadgeClass() {
        if ("PENDING".equals(status)) {
            return "badge-warning";
        } else if ("COMPLETED".equals(status)) {
            return "badge-success";
        } else if ("CANCELLED".equals(status)) {
            return "badge-danger";
        }
        return "badge-neutral";
    }

    public String getCheckoutRequestId() { return checkoutRequestId; }
    public void setCheckoutRequestId(String value) { checkoutRequestId = value; }

    public String getCancellationReason() {
        return cancellationReason;
    }

    public void setCancellationReason(String cancellationReason) {
        this.cancellationReason = cancellationReason;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    public Timestamp getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(Timestamp updatedAt) {
        this.updatedAt = updatedAt;
    }

    public List<OrderItem> getItems() {
        return items;
    }

    public void setItems(List<OrderItem> items) {
        this.items = items;
    }
}
