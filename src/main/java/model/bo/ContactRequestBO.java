package model.bo;

import model.bean.ContactRequest;
import model.dao.ContactRequestDAO;
import util.FormTokens;
import util.ValidationUtil;
import java.sql.SQLException;
import java.util.List;

public class ContactRequestBO {
    private final ContactRequestDAO dao=new ContactRequestDAO();

    public String findCode(String requestId) throws SQLException { return dao.findCode(requestId); }
    public int count(String q,String status) throws SQLException { return dao.count(q,status); }
    public List<ContactRequest> search(String q,String status,int page,int size) throws SQLException {
        return dao.search(q,status,page,size);
    }
    public ContactRequest find(int id) throws SQLException { return dao.find(id); }

    public String submit(ContactRequest r) throws SQLException {
        r.setFullName(ValidationUtil.trim(r.getFullName()));
        r.setEmail(ValidationUtil.trim(r.getEmail()));
        r.setPhone(ValidationUtil.trim(r.getPhone()));
        r.setSubject(ValidationUtil.trim(r.getSubject()));
        r.setMessage(ValidationUtil.trim(r.getMessage()));
        if (!FormTokens.isUuid(r.getRequestId())) {
            throw new IllegalArgumentException("Biểu mẫu đã hết hạn. Vui lòng tải lại trang.");
        }
        if (r.getFullName().isEmpty() || r.getFullName().length()>100 ||
                !ValidationUtil.isValidEmail(r.getEmail()) || r.getEmail().length()>120) {
            throw new IllegalArgumentException("Vui lòng nhập họ tên tối đa 100 ký tự và email hợp lệ.");
        }
        if (!r.getPhone().isEmpty() && !ValidationUtil.isValidPhone(r.getPhone())) {
            throw new IllegalArgumentException("Số điện thoại không hợp lệ.");
        }
        if (r.getSubject().isEmpty() || r.getSubject().length()>180 || r.getMessage().isEmpty() || r.getMessage().length()>5000) {
            throw new IllegalArgumentException("Nhập chủ đề tối đa 180 ký tự và nội dung tối đa 5.000 ký tự.");
        }
        r.setRequestCode("LH-"+r.getRequestId().replace("-","").toUpperCase(java.util.Locale.ROOT));
        return dao.create(r);
    }

    public String normalizeStatus(String status) {
        if ("NEW".equals(status) || "PROCESSING".equals(status) || "RESOLVED".equals(status)) {
            return status;
        }
        return "";
    }

    public void update(int id,String status,String note,int actor) throws SQLException {
        String cleanNote=ValidationUtil.trim(note);
        if (normalizeStatus(status).isEmpty() || cleanNote.length()>5000) {
            throw new IllegalArgumentException("Chọn trạng thái hợp lệ và ghi chú tối đa 5.000 ký tự.");
        }
        if (!dao.update(id,status,cleanNote,actor)) {
            throw new IllegalArgumentException("Không tìm thấy yêu cầu cần xử lý.");
        }
    }
}
