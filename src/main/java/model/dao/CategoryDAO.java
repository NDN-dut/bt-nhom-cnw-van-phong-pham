package model.dao;

import model.bean.Category;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class CategoryDAO {

    private Category mapRow(ResultSet rs, boolean includeCount) throws SQLException {
        Category c = new Category();
        c.setId(rs.getInt("id"));
        c.setName(rs.getString("name"));
        c.setSlug(rs.getString("slug"));
        c.setDescription(rs.getString("description"));
        c.setImagePath(rs.getString("image_path"));
        c.setDisplayOrder(rs.getInt("display_order"));
        c.setCreatedAt(rs.getTimestamp("created_at"));
        if (includeCount) {
            c.setProductCount(rs.getInt("product_count"));
        }
        return c;
    }

    public List<Category> findAllWithProductCount(boolean activeProductsOnly) throws SQLException {
        List<Category> list = new ArrayList<Category>();
        String joinCondition = activeProductsOnly
                ? "LEFT JOIN products p ON p.category_id = c.id AND p.active = 1 "
                : "LEFT JOIN products p ON p.category_id = c.id ";
        String sql = "SELECT c.*, COUNT(p.id) AS product_count "
                + "FROM categories c "
                + joinCondition
                + "GROUP BY c.id "
                + "ORDER BY c.display_order ASC, c.id ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs, true));
            }
        }
        return list;
    }

    public Category findById(int id) throws SQLException {
        String sql = "SELECT * FROM categories WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs, false);
                }
            }
        }
        return null;
    }

    public boolean existsByNameOrSlug(String name, String slug, Integer excludeId) throws SQLException {
        String sql = excludeId == null
                ? "SELECT 1 FROM categories WHERE name = ? OR slug = ?"
                : "SELECT 1 FROM categories WHERE (name = ? OR slug = ?) AND id <> ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, name);
            ps.setString(2, slug);
            if (excludeId != null) {
                ps.setInt(3, excludeId.intValue());
            }
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public int insert(Category category) throws SQLException {
        String sql = "INSERT INTO categories (name, slug, description, display_order, image_path) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, category.getName());
            ps.setString(2, category.getSlug());
            ps.setString(3, category.getDescription() == null ? "" : category.getDescription());
            ps.setInt(4, category.getDisplayOrder());
            ps.setString(5, category.getImagePath());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    int id = keys.getInt(1);
                    category.setId(id);
                    return id;
                }
            }
        }
        return 0;
    }

    public boolean update(Category category, boolean changeImage) throws SQLException {
        String sql = "UPDATE categories SET name = ?, slug = ?, description = ?, display_order = ?, "
                + "image_path = CASE WHEN ? THEN ? ELSE image_path END WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, category.getName());
            ps.setString(2, category.getSlug());
            ps.setString(3, category.getDescription() == null ? "" : category.getDescription());
            ps.setInt(4, category.getDisplayOrder());
            ps.setBoolean(5, changeImage);
            ps.setString(6, category.getImagePath());
            ps.setInt(7, category.getId());
            return ps.executeUpdate() > 0;
        }
    }

    public int countProductsInCategory(int categoryId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM products WHERE category_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, categoryId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }

    public boolean delete(int id) throws SQLException {
        String sql = "DELETE FROM categories WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }
}
