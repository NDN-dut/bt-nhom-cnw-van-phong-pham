package model.bean;

import java.util.List;

public final class SalesReport {
    private final long revenue;
    private final long pending;
    private final long completed;
    private final long cancelled;
    private final List<ProductSales> products;

    public SalesReport(long revenue, long pending, long completed, long cancelled, List<ProductSales> products) {
        this.revenue = revenue;
        this.pending = pending;
        this.completed = completed;
        this.cancelled = cancelled;
        this.products = products;
    }

    public long getRevenue() { return revenue; }
    public long getPending() { return pending; }
    public long getCompleted() { return completed; }
    public long getCancelled() { return cancelled; }
    public List<ProductSales> getProducts() { return products; }

    public static final class ProductSales {
        private final int productId;
        private final String sku;
        private final String name;
        private final long quantity;
        private final long revenue;

        public ProductSales(int productId, String sku, String name, long quantity, long revenue) {
            this.productId = productId;
            this.sku = sku;
            this.name = name;
            this.quantity = quantity;
            this.revenue = revenue;
        }

        public int getProductId() { return productId; }
        public String getSku() { return sku; }
        public String getName() { return name; }
        public long getQuantity() { return quantity; }
        public long getRevenue() { return revenue; }
    }
}
