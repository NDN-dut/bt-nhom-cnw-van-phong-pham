-- Run on the existing database after importing schema.sql.
-- Select van_phong_pham as the active schema before running this file.
SET @add_cancellation_reason = IF(
    EXISTS (SELECT 1 FROM information_schema.columns
            WHERE table_schema = DATABASE() AND table_name = 'orders'
              AND column_name = 'cancellation_reason'),
    'SELECT ''cancellation_reason already exists'' AS migration_status',
    'ALTER TABLE orders ADD COLUMN cancellation_reason VARCHAR(255) NULL AFTER status'
);
PREPARE admin_migration FROM @add_cancellation_reason;
EXECUTE admin_migration;
DEALLOCATE PREPARE admin_migration;

CREATE TABLE IF NOT EXISTS stock_movements (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NULL,
    product_sku VARCHAR(40) NOT NULL,
    product_name VARCHAR(180) NOT NULL,
    actor_id INT NOT NULL,
    stock_before INT NOT NULL,
    stock_after INT NOT NULL,
    reason VARCHAR(255) NOT NULL,
    request_id CHAR(36) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_stock_movement_request (request_id),
    INDEX idx_stock_movements_product (product_id, id),
    CONSTRAINT fk_stock_movements_product FOREIGN KEY (product_id)
        REFERENCES products(id) ON DELETE SET NULL,
    CONSTRAINT fk_stock_movements_actor FOREIGN KEY (actor_id) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
