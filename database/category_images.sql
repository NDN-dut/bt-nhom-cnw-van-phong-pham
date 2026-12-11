-- Upgrade the existing local database. Safe to run again after changing category images.
USE van_phong_pham;

SET @add_category_image = IF(
    EXISTS (SELECT 1 FROM information_schema.columns
            WHERE table_schema = DATABASE() AND table_name = 'categories'
              AND column_name = 'image_path'),
    'SELECT ''categories.image_path already exists'' AS migration_status',
    'ALTER TABLE categories ADD COLUMN image_path VARCHAR(255) NULL AFTER description'
);
PREPARE category_image_migration FROM @add_category_image;
EXECUTE category_image_migration;
DEALLOCATE PREPARE category_image_migration;
