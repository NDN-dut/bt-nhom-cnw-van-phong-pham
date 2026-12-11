package model.bo;

import model.bean.Category;
import model.dao.CategoryDAO;
import util.ValidationUtil;

import java.sql.SQLException;
import java.util.List;

public class CategoryBO {
    private final CategoryDAO categoryDAO = new CategoryDAO();

    public List<Category> getAllForStorefront() throws SQLException {
        return categoryDAO.findAllWithProductCount(true);
    }

    public List<Category> getAllForAdmin() throws SQLException {
        return categoryDAO.findAllWithProductCount(false);
    }

    public Category findById(int id) throws SQLException {
        return categoryDAO.findById(id);
    }

    public void save(Category category, boolean changeImage) throws SQLException {
        String name = ValidationUtil.trim(category.getName());
        if (name.isEmpty()) {
            throw new IllegalArgumentException("Tên danh mục không được để trống.");
        }
        String slug = ValidationUtil.trim(category.getSlug());
        if (slug.isEmpty()) {
            slug = ValidationUtil.toSlug(name);
        } else {
            slug = ValidationUtil.toSlug(slug);
        }
        if (slug.isEmpty()) {
            throw new IllegalArgumentException("Không thể tạo đường dẫn (slug) hợp lệ từ tên danh mục.");
        }
        category.setName(name);
        category.setSlug(slug);
        category.setDescription(ValidationUtil.trim(category.getDescription()));

        Integer excludeId = category.getId() > 0 ? Integer.valueOf(category.getId()) : null;
        if (categoryDAO.existsByNameOrSlug(name, slug, excludeId)) {
            throw new IllegalArgumentException("Tên danh mục hoặc đường dẫn (slug) đã tồn tại.");
        }

        if (category.getId() > 0) {
            if (!categoryDAO.update(category, changeImage)) {
                throw new IllegalArgumentException("Không tìm thấy danh mục cần cập nhật.");
            }
        } else {
            categoryDAO.insert(category);
        }
    }

    public void delete(int id) throws SQLException {
        int productCount = categoryDAO.countProductsInCategory(id);
        if (productCount > 0) {
            throw new IllegalArgumentException(
                    "Không thể xóa danh mục này vì vẫn còn " + productCount + " sản phẩm thuộc danh mục.");
        }
        if (!categoryDAO.delete(id)) {
            throw new IllegalArgumentException("Không tìm thấy danh mục cần xóa.");
        }
    }
}
