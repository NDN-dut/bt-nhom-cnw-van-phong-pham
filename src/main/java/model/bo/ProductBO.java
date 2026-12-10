package model.bo;

import model.bean.Product;
import model.dao.ProductDAO;
import util.ValidationUtil;

import java.sql.SQLException;
import java.util.List;

public class ProductBO {
    public static final String DEFAULT_IMAGE = "assets/images/products/default-stationery.svg";
    private final ProductDAO productDAO = new ProductDAO();

    public List<Product> getFeatured(int limit) throws SQLException {
        return productDAO.findFeatured(limit);
    }

    public List<Product> getLatest(int limit) throws SQLException {
        return productDAO.findLatest(limit);
    }

    public Product getById(int id) throws SQLException {
        return productDAO.findById(id);
    }

    public List<Product> getRelated(int categoryId, int excludeId, int limit) throws SQLException {
        return productDAO.findRelated(categoryId, excludeId, limit);
    }

    public List<Product> getLowStock(int threshold, int limit) throws SQLException {
        return productDAO.findLowStock(threshold, limit);
    }

    public List<Product> searchStorefront(Integer categoryId, String keyword, Long minPrice, Long maxPrice,
                                          String sort, int page, int pageSize) throws SQLException {
        return productDAO.search(categoryId, keyword, minPrice, maxPrice, sort, true, page, pageSize);
    }

    public int countStorefront(Integer categoryId, String keyword, Long minPrice, Long maxPrice) throws SQLException {
        return productDAO.countSearch(categoryId, keyword, minPrice, maxPrice, true);
    }

    public List<Product> searchAdmin(Integer categoryId, String keyword, String sort,
                                     int page, int pageSize) throws SQLException {
        return productDAO.search(categoryId, keyword, null, null, sort, false, page, pageSize);
    }

    public int countAdmin(Integer categoryId, String keyword) throws SQLException {
        return productDAO.countSearch(categoryId, keyword, null, null, false);
    }

    public void save(Product product) throws SQLException {
        String name = ValidationUtil.trim(product.getName());
        String sku = ValidationUtil.trim(product.getSku()).toUpperCase();
        String brand = ValidationUtil.trim(product.getBrand());
        String unit = ValidationUtil.trim(product.getUnit());
        String imageUrl = ValidationUtil.trim(product.getImageUrl());

        if (product.getCategoryId() <= 0) {
            throw new IllegalArgumentException("Vui lòng chọn danh mục sản phẩm.");
        }
        if (sku.isEmpty()) {
            throw new IllegalArgumentException("Mã sản phẩm (SKU) không được để trống.");
        }
        if (name.isEmpty()) {
            throw new IllegalArgumentException("Tên sản phẩm không được để trống.");
        }
        if (product.getPrice() <= 0) {
            throw new IllegalArgumentException("Giá bán phải lớn hơn 0.");
        }
        if (product.getStock() < 0) {
            throw new IllegalArgumentException("Số lượng tồn kho không được âm.");
        }

        Integer excludeId = product.getId() > 0 ? Integer.valueOf(product.getId()) : null;
        if (productDAO.existsBySku(sku, excludeId)) {
            throw new IllegalArgumentException("Mã SKU \"" + sku + "\" đã tồn tại.");
        }

        product.setSku(sku);
        product.setName(name);
        product.setBrand(brand);
        product.setUnit(unit.isEmpty() ? "Cái" : unit);
        product.setImageUrl(imageUrl.isEmpty() ? DEFAULT_IMAGE : imageUrl);
        product.setShortDescription(ValidationUtil.trim(product.getShortDescription()));
        product.setDescription(ValidationUtil.trim(product.getDescription()));

        if (product.getId() > 0) {
            productDAO.update(product);
        } else {
            productDAO.insert(product);
        }
    }

    public void delete(int id) throws SQLException {
        if (productDAO.countOrderItemsByProduct(id) > 0) {
            throw new IllegalArgumentException(
                    "Không thể xóa sản phẩm này vì đã có trong đơn hàng. Bạn có thể tắt 'Đang mở bán' ở mục Sửa.");
        }
        if (!productDAO.delete(id)) {
            throw new IllegalArgumentException("Không tìm thấy sản phẩm cần xóa.");
        }
    }
}
