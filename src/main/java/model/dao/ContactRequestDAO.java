package model.dao;

import model.bean.ContactRequest;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ContactRequestDAO {
    private static final String SELECT="SELECT r.*,u.full_name AS handler_name FROM contact_requests r LEFT JOIN users u ON u.id=r.handled_by";

    private ContactRequest map(ResultSet rs) throws SQLException {
        ContactRequest r=new ContactRequest();
        r.setId(rs.getInt("id"));
        r.setRequestCode(rs.getString("request_code"));
        r.setFullName(rs.getString("full_name"));
        r.setEmail(rs.getString("email"));
        r.setPhone(rs.getString("phone"));
        r.setSubject(rs.getString("subject"));
        r.setMessage(rs.getString("message"));
        r.setStatus(rs.getString("status"));
        r.setAdminNote(rs.getString("admin_note"));
        r.setHandlerName(rs.getString("handler_name"));
        r.setCreatedAt(rs.getTimestamp("created_at"));
        r.setResolvedAt(rs.getTimestamp("resolved_at"));
        return r;
    }

    public String findCode(String requestId) throws SQLException {
        try (Connection c=DBConnection.getConnection(); PreparedStatement ps=c.prepareStatement(
                "SELECT request_code FROM contact_requests WHERE request_id=?")) {
            ps.setString(1,requestId);
            try (ResultSet rs=ps.executeQuery()) {
                return rs.next() ? rs.getString(1) : null;
            }
        }
    }

    public String create(ContactRequest r) throws SQLException {
        String sql="INSERT INTO contact_requests (request_code,request_id,full_name,email,phone,subject,message) VALUES (?,?,?,?,?,?,?)";
        try (Connection c=DBConnection.getConnection(); PreparedStatement ps=c.prepareStatement(sql)) {
            ps.setString(1,r.getRequestCode());
            ps.setString(2,r.getRequestId());
            ps.setString(3,r.getFullName());
            ps.setString(4,r.getEmail());
            ps.setString(5,r.getPhone());
            ps.setString(6,r.getSubject());
            ps.setString(7,r.getMessage());
            ps.executeUpdate();
            return r.getRequestCode();
        } catch (SQLIntegrityConstraintViolationException e) {
            String existing=findCode(r.getRequestId());
            if (existing!=null) {
                return existing;
            }
            throw e;
        }
    }

    public int count(String q, String status) throws SQLException {
        try (Connection c=DBConnection.getConnection(); PreparedStatement ps=c.prepareStatement(
                "SELECT COUNT(*) FROM contact_requests r WHERE (r.request_code LIKE ? OR r.full_name LIKE ? OR r.email LIKE ? OR r.subject LIKE ?) AND (?='' OR r.status=?)")) {
            bindFilters(ps,q,status);
            try (ResultSet rs=ps.executeQuery()) {
                rs.next();
                return rs.getInt(1);
            }
        }
    }

    public List<ContactRequest> search(String q, String status, int page, int size) throws SQLException {
        String sql=SELECT+" WHERE (r.request_code LIKE ? OR r.full_name LIKE ? OR r.email LIKE ? OR r.subject LIKE ?)"
                +" AND (?='' OR r.status=?) ORDER BY r.id DESC LIMIT ? OFFSET ?";
        try (Connection c=DBConnection.getConnection(); PreparedStatement ps=c.prepareStatement(sql)) {
            bindFilters(ps,q,status);
            ps.setInt(7,size);
            ps.setLong(8,(long)(page-1)*size);
            List<ContactRequest> rows=new ArrayList<>();
            try (ResultSet rs=ps.executeQuery()) {
                while (rs.next()) {
                    rows.add(map(rs));
                }
            }
            return rows;
        }
    }

    private void bindFilters(PreparedStatement ps,String q,String status) throws SQLException {
        for (int i=1;i<=4;i++) {
            ps.setString(i,"%"+q+"%");
        }
        ps.setString(5,status);
        ps.setString(6,status);
    }

    public ContactRequest find(int id) throws SQLException {
        try (Connection c=DBConnection.getConnection(); PreparedStatement ps=c.prepareStatement(SELECT+" WHERE r.id=?")) {
            ps.setInt(1,id);
            try (ResultSet rs=ps.executeQuery()) {
                return rs.next() ? map(rs) : null;
            }
        }
    }

    public boolean update(int id,String status,String note,int actor) throws SQLException {
        String sql="UPDATE contact_requests SET status=?,admin_note=?,handled_by=?,"
                +"resolved_at=CASE WHEN ?='RESOLVED' THEN COALESCE(resolved_at,CURRENT_TIMESTAMP) ELSE NULL END WHERE id=?";
        try (Connection c=DBConnection.getConnection(); PreparedStatement ps=c.prepareStatement(sql)) {
            ps.setString(1,status);
            ps.setString(2,note);
            ps.setInt(3,actor);
            ps.setString(4,status);
            ps.setInt(5,id);
            return ps.executeUpdate()>0;
        }
    }
}
