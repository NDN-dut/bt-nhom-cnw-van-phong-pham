package controller.admin;

import controller.BaseServlet;
import model.bean.Product;
import model.bo.ProductBO;
import util.UploadUtil;
import util.ValidationUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/admin/products")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,
        maxFileSize = 5 * 1024 * 1024,
        maxRequestSize = 10 * 1024 * 1024
)
public class AdminProductServlet extends BaseServlet {
    private static final long serialVersionUID = 1L;
    private static final int PAGE_SIZE = 10;
    private final ProductBO productBO = new ProductBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = ValidationUtil.trim(request.getParameter("action"));
        try {
            request.setAttribute("adminMenu", "products");
            request.setAttribute("categories", categoryBO.getAllForAdmin());

            if ("create".equals(action) || "edit".equals(action)) {
                Product product = new Product();
                product.setActive(true);
                product.setUnit("Cái");
                product.setImageUrl(ProductBO.DEFAULT_IMAGE);

                if ("edit".equals(action)) {
                    int id = ValidationUtil.parseInt(request.getParameter("id"), 0);
                    product = productBO.getById(id);
                    if (product == null) {
                        setFlashError(request, "Không tìm thấy sản phẩm cần chỉnh sửa.");
                        response.sendRedirect(request.getContextPath() + "/admin/products");
                        return;
                    }
                }
                request.setAttribute("product", product);
                request.setAttribute("pageTitle", product.getId() > 0 ? "Chỉnh sửa sản phẩm" : "Thêm sản phẩm mới");
                forward(request, response, "/WEB-INF/views/admin/product-form.jsp");
                return;
            }

            int catRaw = ValidationUtil.parseInt(request.getParameter("category"), 0);
            Integer categoryId = catRaw > 0 ? Integer.valueOf(catRaw) : null;
            String keyword = ValidationUtil.trim(request.getParameter("q"));
            String sort = ValidationUtil.trim(request.getParameter("sort"));
            int page = Math.max(1, ValidationUtil.parseInt(request.getParameter("page"), 1));

            int totalProducts = productBO.countAdmin(categoryId, keyword);
            int totalPages = Math.max(1, (int) Math.ceil((double) totalProducts / PAGE_SIZE));
            if (page > totalPages) {
                page = totalPages;
            }

            List<Product> products = productBO.searchAdmin(categoryId, keyword, sort, page, PAGE_SIZE);
            request.setAttribute("products", products);
            request.setAttribute("categoryId", categoryId);
            request.setAttribute("keyword", keyword);
            request.setAttribute("sort", sort);
            request.setAttribute("currentPage", Integer.valueOf(page));
            request.setAttribute("totalPages", Integer.valueOf(totalPages));
            request.setAttribute("totalProducts", Integer.valueOf(totalProducts));
            request.setAttribute("pageTitle", "Quản lý sản phẩm");
            forward(request, response, "/WEB-INF/views/admin/products.jsp");
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải dữ liệu quản lý sản phẩm", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = ValidationUtil.trim(request.getParameter("action"));

        if ("delete".equals(action)) {
            int id = ValidationUtil.parseInt(request.getParameter("id"), 0);
            try {
                String result = productBO.deleteOrDeactivate(id);
                if ("DELETED".equals(result)) {
                    setFlashSuccess(request, "Đã xóa sản phẩm khỏi hệ thống.");
                } else if ("DEACTIVATED".equals(result)) {
                    setFlashSuccess(request, "Sản phẩm đã có trong đơn hàng nên đã được chuyển sang trạng thái Ẩn (Ngừng bán).");
                } else {
                    setFlashError(request, "Không tìm thấy sản phẩm cần xóa.");
                }
            } catch (SQLException e) {
                throw new ServletException("Lỗi xóa sản phẩm", e);
            }
            response.sendRedirect(request.getContextPath() + "/admin/products");
            return;
        }

        // Save (create / update)
        Product product = new Product();
        product.setId(ValidationUtil.parseInt(request.getParameter("id"), 0));
        product.setCategoryId(ValidationUtil.parseInt(request.getParameter("categoryId"), 0));
        product.setSku(request.getParameter("sku"));
        product.setName(request.getParameter("name"));
        product.setBrand(request.getParameter("brand"));
        product.setUnit(request.getParameter("unit"));
        Long parsedPrice = ValidationUtil.parseLongOrNull(request.getParameter("price"));
        product.setPrice(parsedPrice == null ? 0L : parsedPrice.longValue());
        product.setStock(ValidationUtil.parseInt(request.getParameter("stock"), -1));
        product.setShortDescription(request.getParameter("shortDescription"));
        product.setDescription(request.getParameter("description"));
        product.setFeatured("on".equals(request.getParameter("featured")) || "1".equals(request.getParameter("featured")));
        product.setActive("on".equals(request.getParameter("active")) || "1".equals(request.getParameter("active")));

        String manualImageUrl = ValidationUtil.trim(request.getParameter("imageUrl"));
        product.setImageUrl(manualImageUrl);

        try {
            Part imagePart = null;
            if (request.getContentType() != null && request.getContentType().toLowerCase().startsWith("multipart/")) {
                imagePart = request.getPart("imageFile");
            }
            if (imagePart != null && imagePart.getSize() > 0) {
                String uploadedPath = UploadUtil.saveProductImage(imagePart);
                if (uploadedPath != null) {
                    product.setImageUrl(uploadedPath);
                }
            }
            boolean isEdit = product.getId() > 0;
            productBO.save(product);
            setFlashSuccess(request, isEdit ? "Cập nhật sản phẩm thành công." : "Thêm sản phẩm mới thành công.");
            response.sendRedirect(request.getContextPath() + "/admin/products");
        } catch (IllegalArgumentException | IOException e) {
            try {
                request.setAttribute("categories", categoryBO.getAllForAdmin());
            } catch (SQLException ignored) {
            }
            request.setAttribute("errorMessage", e.getMessage());
            request.setAttribute("product", product);
            request.setAttribute("adminMenu", "products");
            request.setAttribute("pageTitle", product.getId() > 0 ? "Chỉnh sửa sản phẩm" : "Thêm sản phẩm mới");
            forward(request, response, "/WEB-INF/views/admin/product-form.jsp");
        } catch (SQLException e) {
            throw new ServletException("Lỗi lưu sản phẩm", e);
        }
    }
}
