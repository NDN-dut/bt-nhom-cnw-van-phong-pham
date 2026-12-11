package model.dao;

import model.bean.Product;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class ProductDAO {

    private Product mapRow(ResultSet rs) throws SQLException {
        Product p = new Product();
        p.setId(rs.getInt("id"));
        p.setCategoryId(rs.getInt("category_id"));
        p.setCategoryName(rs.getString("category_name"));
        p.setSku(rs.getString("sku"));
        p.setName(rs.getString("name"));
        p.setBrand(rs.getString("brand"));
        p.setUnit(rs.getString("unit"));
        p.setPrice(rs.getLong("price"));
        p.setStock(rs.getInt("stock"));
        p.setImageUrl(rs.getString("image_url"));
        p.setShortDescription(rs.getString("short_description"));
        p.setDescription(rs.getString("description"));
        p.setFeatured(rs.getBoolean("featured"));
        p.setActive(rs.getBoolean("active"));
        p.setCreatedAt(rs.getTimestamp("created_at"));
        p.setUpdatedAt(rs.getTimestamp("updated_at"));
        return p;
    }

    public List<Product> findFeatured(int limit) throws SQLException {
        String sql = "SELECT p.*, c.name AS category_name "
                + "FROM products p JOIN categories c ON p.category_id = c.id "
                + "WHERE p.active = 1 AND p.featured = 1 "
                + "ORDER BY p.id DESC LIMIT ?";
        List<Product> list = new ArrayList<Product>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public Product findById(int id) throws SQLException {
        String sql = "SELECT p.*, c.name AS category_name "
                + "FROM products p JOIN categories c ON p.category_id = c.id "
                + "WHERE p.id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        }
        return null;
    }

    public List<Product> findRelated(int categoryId, int excludeProductId, int limit) throws SQLException {
        String sql = "SELECT p.*, c.name AS category_name "
                + "FROM products p JOIN categories c ON p.category_id = c.id "
                + "WHERE p.active = 1 AND p.category_id = ? AND p.id <> ? "
                + "ORDER BY p.featured DESC, p.id DESC LIMIT ?";
        List<Product> list = new ArrayList<Product>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, categoryId);
            ps.setInt(2, excludeProductId);
            ps.setInt(3, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<Product> findLowStock(int threshold, int limit) throws SQLException {
        String sql = "SELECT p.*, c.name AS category_name "
                + "FROM products p JOIN categories c ON p.category_id = c.id "
                + "WHERE p.active = 1 AND p.stock <= ? "
                + "ORDER BY p.stock ASC, p.id ASC LIMIT ?";
        List<Product> list = new ArrayList<Product>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, threshold);
            ps.setInt(2, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<Product> search(Integer categoryId, String keyword, Long minPrice, Long maxPrice,
                                String sort, boolean activeOnly, int page, int pageSize) throws SQLException {
        return search(categoryId, keyword, minPrice, maxPrice, sort, activeOnly, null, page, pageSize);
    }

    public List<Product> searchInventory(String keyword, String stockFilter, int page, int pageSize)
            throws SQLException {
        return search(null, keyword, null, null, "stock_asc", false, stockFilter, page, pageSize);
    }

    private List<Product> search(Integer categoryId, String keyword, Long minPrice, Long maxPrice,
                                 String sort, boolean activeOnly, String stockFilter, int page, int pageSize)
            throws SQLException {
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT p.*, c.name AS category_name ")
           .append("FROM products p JOIN categories c ON p.category_id = c.id WHERE 1=1 ");
        List<Object> params = new ArrayList<Object>();
        appendSearchConditions(sql, params, categoryId, keyword, minPrice, maxPrice, activeOnly);

        appendStockFilter(sql, params, stockFilter);
        sql.append(" ORDER BY ").append(resolveOrderBy(sort));
        sql.append(" LIMIT ? OFFSET ?");
        int safePage = Math.max(1, page);
        int offset = (safePage - 1) * pageSize;
        params.add(Integer.valueOf(pageSize));
        params.add(Integer.valueOf(offset));

        List<Product> list = new ArrayList<Product>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            bindParameters(ps, params);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public int countSearch(Integer categoryId, String keyword, Long minPrice, Long maxPrice,
                           boolean activeOnly) throws SQLException {
        return countSearch(categoryId, keyword, minPrice, maxPrice, activeOnly, null);
    }

    public int countInventory(String keyword, String stockFilter) throws SQLException {
        return countSearch(null, keyword, null, null, false, stockFilter);
    }

    private int countSearch(Integer categoryId, String keyword, Long minPrice, Long maxPrice,
                            boolean activeOnly, String stockFilter) throws SQLException {
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT COUNT(*) FROM products p WHERE 1=1 ");
        List<Object> params = new ArrayList<Object>();
        appendSearchConditions(sql, params, categoryId, keyword, minPrice, maxPrice, activeOnly);
        appendStockFilter(sql, params, stockFilter);

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            bindParameters(ps, params);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }

    private void appendSearchConditions(StringBuilder sql, List<Object> params, Integer categoryId,
                                        String keyword, Long minPrice, Long maxPrice, boolean activeOnly) {
        if (activeOnly) {
            sql.append(" AND p.active = 1");
        }
        if (categoryId != null && categoryId.intValue() > 0) {
            sql.append(" AND p.category_id = ?");
            params.add(categoryId);
        }
        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append(" AND (p.name LIKE ? OR p.sku LIKE ? OR p.brand LIKE ? OR p.short_description LIKE ?)");
            String pattern = "%" + keyword.trim() + "%";
            params.add(pattern);
            params.add(pattern);
            params.add(pattern);
            params.add(pattern);
        }
        if (minPrice != null) {
            sql.append(" AND p.price >= ?");
            params.add(minPrice);
        }
        if (maxPrice != null) {
            sql.append(" AND p.price <= ?");
            params.add(maxPrice);
        }
    }

    private void appendStockFilter(StringBuilder sql, List<Object> params, String stockFilter) {
        if ("empty".equals(stockFilter)) {
            sql.append(" AND p.stock = 0");
        } else if ("low".equals(stockFilter)) {
            sql.append(" AND p.stock BETWEEN 1 AND ?");
            params.add(InventoryDAO.LOW_STOCK_THRESHOLD);
        }
    }

    private String resolveOrderBy(String sort) {
        if ("price_asc".equals(sort)) {
            return "p.price ASC, p.id DESC";
        } else if ("price_desc".equals(sort)) {
            return "p.price DESC, p.id DESC";
        } else if ("name_asc".equals(sort)) {
            return "p.name ASC";
        } else if ("stock_asc".equals(sort)) {
            return "p.stock ASC, p.id DESC";
        }
        return "p.featured DESC, p.created_at DESC, p.id DESC";
    }

    private void bindParameters(PreparedStatement ps, List<Object> params) throws SQLException {
        for (int i = 0; i < params.size(); i++) {
            Object val = params.get(i);
            int idx = i + 1;
            if (val instanceof Integer) {
                ps.setInt(idx, ((Integer) val).intValue());
            } else if (val instanceof Long) {
                ps.setLong(idx, ((Long) val).longValue());
            } else {
                ps.setString(idx, String.valueOf(val));
            }
        }
    }

    public boolean existsBySku(String sku, Integer excludeId) throws SQLException {
        String sql = excludeId == null
                ? "SELECT 1 FROM products WHERE sku = ?"
                : "SELECT 1 FROM products WHERE sku = ? AND id <> ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, sku);
            if (excludeId != null) {
                ps.setInt(2, excludeId.intValue());
            }
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public int insert(Product product, int actorId) throws SQLException {
        String sql = "INSERT INTO products (category_id, sku, name, brand, unit, price, stock, image_url, "
                + "short_description, description, featured, active) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setInt(1, product.getCategoryId());
                ps.setString(2, product.getSku());
                ps.setString(3, product.getName());
                ps.setString(4, product.getBrand() == null ? "" : product.getBrand());
                ps.setString(5, product.getUnit() == null || product.getUnit().isEmpty() ? "Cái" : product.getUnit());
                ps.setLong(6, product.getPrice());
                ps.setInt(7, product.getStock());
                ps.setString(8, product.getImageUrl());
                ps.setString(9, product.getShortDescription() == null ? "" : product.getShortDescription());
                ps.setString(10, product.getDescription() == null ? "" : product.getDescription());
                ps.setBoolean(11, product.isFeatured());
                ps.setBoolean(12, product.isActive());
                ps.executeUpdate();
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (!keys.next()) {
                        throw new SQLException("Could not read new product id.");
                    }
                    int id = keys.getInt(1);
                    if (product.getStock() > 0) {
                        InventoryDAO.recordMovement(conn, id, actorId, 0, product.getStock(), "Tồn đầu khi tạo sản phẩm", null);
                    }
                    conn.commit();
                    product.setId(id);
                    return id;
                }
            } catch (SQLException | RuntimeException e) {
                conn.rollback();
                throw e;
            }
        }
    }

    public boolean update(Product product) throws SQLException {
        String sql = "UPDATE products SET category_id = ?, sku = ?, name = ?, brand = ?, unit = ?, "
                + "price = ?, image_url = ?, short_description = ?, description = ?, "
                + "featured = ?, active = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, product.getCategoryId());
            ps.setString(2, product.getSku());
            ps.setString(3, product.getName());
            ps.setString(4, product.getBrand() == null ? "" : product.getBrand());
            ps.setString(5, product.getUnit() == null || product.getUnit().isEmpty() ? "Cái" : product.getUnit());
            ps.setLong(6, product.getPrice());
            ps.setString(7, product.getImageUrl());
            ps.setString(8, product.getShortDescription() == null ? "" : product.getShortDescription());
            ps.setString(9, product.getDescription() == null ? "" : product.getDescription());
            ps.setBoolean(10, product.isFeatured());
            ps.setBoolean(11, product.isActive());
            ps.setInt(12, product.getId());
            return ps.executeUpdate() > 0;
        }
    }

    public int countOrderItemsByProduct(int productId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM order_items WHERE product_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, productId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }

    public boolean delete(int id) throws SQLException {
        String sql = "DELETE FROM products WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }
}
