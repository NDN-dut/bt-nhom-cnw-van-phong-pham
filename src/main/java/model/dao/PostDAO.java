package model.dao;

import model.bean.Post;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class PostDAO {
    private static final String SELECT = "SELECT p.*, u.full_name AS author_name FROM posts p JOIN users u ON u.id=p.author_id";
    private static final String PUBLIC = " AND p.status='PUBLISHED' AND p.published_at<=CURRENT_TIMESTAMP";

    private Post map(ResultSet rs) throws SQLException {
        Post p = new Post();
        p.setId(rs.getInt("id"));
        p.setTitle(rs.getString("title"));
        p.setSlug(rs.getString("slug"));
        p.setSummary(rs.getString("summary"));
        p.setContent(rs.getString("content"));
        p.setCoverImage(rs.getString("cover_image"));
        p.setAuthorId(rs.getInt("author_id"));
        p.setAuthorName(rs.getString("author_name"));
        p.setStatus(rs.getString("status"));
        p.setPublishedAt(rs.getTimestamp("published_at"));
        return p;
    }

    public int count(String keyword, boolean publicOnly) throws SQLException {
        String sql = "SELECT COUNT(*) FROM posts p WHERE (p.title LIKE ? OR p.summary LIKE ?)" + (publicOnly ? PUBLIC : "");
        try (Connection c=DBConnection.getConnection(); PreparedStatement ps=c.prepareStatement(sql)) {
            ps.setString(1, "%"+keyword+"%");
            ps.setString(2, "%"+keyword+"%");
            try (ResultSet rs=ps.executeQuery()) {
                rs.next();
                return rs.getInt(1);
            }
        }
    }

    public List<Post> search(String keyword, boolean publicOnly, int page, int size) throws SQLException {
        String sql=SELECT+" WHERE (p.title LIKE ? OR p.summary LIKE ?)"+(publicOnly ? PUBLIC : "")
                +" ORDER BY COALESCE(p.published_at,p.created_at) DESC,p.id DESC LIMIT ? OFFSET ?";
        try (Connection c=DBConnection.getConnection(); PreparedStatement ps=c.prepareStatement(sql)) {
            ps.setString(1,"%"+keyword+"%");
            ps.setString(2,"%"+keyword+"%");
            ps.setInt(3,size);
            ps.setLong(4,(long)(page-1)*size);
            List<Post> posts=new ArrayList<>();
            try (ResultSet rs=ps.executeQuery()) {
                while (rs.next()) {
                    posts.add(map(rs));
                }
            }
            return posts;
        }
    }

    public Post findBySlug(String slug) throws SQLException {
        return find("p.slug = ?"+PUBLIC, slug);
    }

    public Post findById(int id) throws SQLException {
        return find("p.id = ?", Integer.valueOf(id));
    }

    private Post find(String condition, Object value) throws SQLException {
        try (Connection c=DBConnection.getConnection(); PreparedStatement ps=c.prepareStatement(SELECT+" WHERE "+condition)) {
            ps.setObject(1,value);
            try (ResultSet rs=ps.executeQuery()) {
                return rs.next() ? map(rs) : null;
            }
        }
    }

    public void save(Post post) throws SQLException {
        String sql;
        if (post.getId()>0) {
            sql="UPDATE posts SET title=?,slug=?,summary=?,content=?,cover_image=?,status=?,"
                    +"published_at=CASE WHEN ?='PUBLISHED' THEN COALESCE(published_at,CURRENT_TIMESTAMP) ELSE published_at END WHERE id=?";
        } else {
            sql="INSERT INTO posts (title,slug,summary,content,cover_image,status,published_at,author_id)"
                    +" VALUES (?,?,?,?,?,?,CASE WHEN ?='PUBLISHED' THEN CURRENT_TIMESTAMP ELSE NULL END,?)";
        }
        try (Connection c=DBConnection.getConnection(); PreparedStatement ps=c.prepareStatement(sql)) {
            ps.setString(1,post.getTitle());
            ps.setString(2,post.getSlug());
            ps.setString(3,post.getSummary());
            ps.setString(4,post.getContent());
            ps.setString(5,post.getCoverImage());
            ps.setString(6,post.getStatus());
            ps.setString(7,post.getStatus());
            ps.setInt(8,post.getId()>0 ? post.getId() : post.getAuthorId());
            if (ps.executeUpdate()==0) {
                throw new IllegalArgumentException("Bài viết không còn tồn tại.");
            }
        } catch (SQLIntegrityConstraintViolationException e) {
            if (e.getErrorCode()==1062) {
                throw new IllegalArgumentException("Đường dẫn bài viết đã được sử dụng.");
            }
            throw e;
        }
    }
}
