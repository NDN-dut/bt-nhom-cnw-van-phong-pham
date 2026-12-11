package model.bo;

import model.bean.Post;
import model.dao.PostDAO;
import util.ValidationUtil;
import java.sql.SQLException;
import java.util.List;

public class PostBO {
    private final PostDAO dao=new PostDAO();
    public int count(String keyword, boolean publicOnly) throws SQLException { return dao.count(keyword, publicOnly); }
    public List<Post> search(String keyword, boolean publicOnly, int page, int size) throws SQLException {
        return dao.search(keyword,publicOnly,page,size);
    }
    public Post findById(int id) throws SQLException { return dao.findById(id); }
    public Post findPublic(String slug) throws SQLException { return dao.findBySlug(slug); }

    public void save(Post p) throws SQLException {
        p.setTitle(ValidationUtil.trim(p.getTitle()));
        p.setSlug(ValidationUtil.toSlug(ValidationUtil.isEmpty(p.getSlug()) ? p.getTitle() : p.getSlug()));
        p.setSummary(ValidationUtil.trim(p.getSummary()));
        p.setContent(ValidationUtil.trim(p.getContent()));
        if (p.getTitle().isEmpty() || p.getTitle().length()>180 || p.getSlug().isEmpty() || p.getSlug().length()>200) {
            throw new IllegalArgumentException("Tiêu đề tối đa 180 ký tự và đường dẫn tối đa 200 ký tự.");
        }
        if (p.getSummary().isEmpty() || p.getSummary().length()>500 || p.getContent().isEmpty() || p.getContent().length()>50000) {
            throw new IllegalArgumentException("Nhập mô tả tối đa 500 ký tự và nội dung tối đa 50.000 ký tự.");
        }
        if (!"DRAFT".equals(p.getStatus()) && !"PUBLISHED".equals(p.getStatus())) {
            throw new IllegalArgumentException("Trạng thái bài viết không hợp lệ.");
        }
        if (ValidationUtil.isEmpty(p.getCoverImage())) {
            p.setCoverImage(ProductBO.DEFAULT_IMAGE);
        }
        dao.save(p);
    }
}
