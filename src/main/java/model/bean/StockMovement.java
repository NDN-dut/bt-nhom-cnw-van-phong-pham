package model.bean;

import java.sql.Timestamp;

public final class StockMovement {
    private final String productSku;
    private final String productName;
    private final String actor;
    private final int before;
    private final int after;
    private final String reason;
    private final Timestamp createdAt;

    public StockMovement(String productSku, String productName, String actor,
                         int before, int after, String reason, Timestamp createdAt) {
        this.productSku = productSku;
        this.productName = productName;
        this.actor = actor;
        this.before = before;
        this.after = after;
        this.reason = reason;
        this.createdAt = createdAt;
    }

    public String getProductSku() { return productSku; }
    public String getProductName() { return productName; }
    public String getActor() { return actor; }
    public int getBefore() { return before; }
    public int getAfter() { return after; }
    public int getChange() { return after - before; }
    public String getReason() { return reason; }
    public Timestamp getCreatedAt() { return createdAt; }
}
