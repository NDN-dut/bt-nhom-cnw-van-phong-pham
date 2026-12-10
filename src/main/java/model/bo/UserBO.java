package model.bo;

import model.bean.User;
import model.dao.UserDAO;
import util.PasswordUtil;
import util.ValidationUtil;

import java.sql.SQLException;
import java.util.List;

public class UserBO {
    private final UserDAO userDAO = new UserDAO();

    public User authenticate(String username, String plainPassword) throws SQLException {
        String cleanUsername = ValidationUtil.trim(username);
        if (cleanUsername.isEmpty() || plainPassword == null || plainPassword.isEmpty()) {
            throw new IllegalArgumentException("Vui lòng nhập đầy đủ tên đăng nhập và mật khẩu.");
        }
        User user = userDAO.findByUsername(cleanUsername);
        if (user == null || !PasswordUtil.verifyPassword(plainPassword, user.getPasswordHash())) {
            throw new IllegalArgumentException("Tên đăng nhập hoặc mật khẩu không chính xác.");
        }
        if (!user.isActive()) {
            throw new IllegalArgumentException("Tài khoản của bạn hiện đang bị khóa. Vui lòng liên hệ quản trị viên.");
        }
        return user;
    }

    public User register(String username, String password, String confirmPassword,
                         String fullName, String email, String phone, String address) throws SQLException {
        String cleanUsername = ValidationUtil.trim(username);
        String cleanFullName = ValidationUtil.trim(fullName);
        String cleanEmail = ValidationUtil.trim(email).toLowerCase();
        String cleanPhone = ValidationUtil.trim(phone);
        String cleanAddress = ValidationUtil.trim(address);

        if (!ValidationUtil.isValidUsername(cleanUsername)) {
            throw new IllegalArgumentException("Tên đăng nhập phải từ 4-30 ký tự (chữ cái, số, dấu gạch dưới hoặc dấu chấm).");
        }
        if (password == null || password.length() < 6) {
            throw new IllegalArgumentException("Mật khẩu phải có ít nhất 6 ký tự.");
        }
        if (!password.equals(confirmPassword)) {
            throw new IllegalArgumentException("Xác nhận mật khẩu không khớp.");
        }
        if (cleanFullName.isEmpty()) {
            throw new IllegalArgumentException("Vui lòng nhập họ và tên.");
        }
        if (!ValidationUtil.isValidEmail(cleanEmail)) {
            throw new IllegalArgumentException("Địa chỉ email không hợp lệ.");
        }
        if (!cleanPhone.isEmpty() && !ValidationUtil.isValidPhone(cleanPhone)) {
            throw new IllegalArgumentException("Số điện thoại không hợp lệ.");
        }
        if (userDAO.existsByUsername(cleanUsername)) {
            throw new IllegalArgumentException("Tên đăng nhập \"" + cleanUsername + "\" đã được sử dụng.");
        }
        if (userDAO.existsByEmail(cleanEmail, null)) {
            throw new IllegalArgumentException("Email \"" + cleanEmail + "\" đã được đăng ký trước đó.");
        }

        User user = new User();
        user.setUsername(cleanUsername);
        user.setPasswordHash(PasswordUtil.hashPassword(password));
        user.setFullName(cleanFullName);
        user.setEmail(cleanEmail);
        user.setPhone(cleanPhone);
        user.setAddress(cleanAddress);
        user.setRole("CUSTOMER");
        user.setActive(true);

        userDAO.insert(user);
        return userDAO.findById(user.getId());
    }

    public User updateProfile(int userId, String fullName, String email,
                              String phone, String address) throws SQLException {
        String cleanFullName = ValidationUtil.trim(fullName);
        String cleanEmail = ValidationUtil.trim(email).toLowerCase();
        String cleanPhone = ValidationUtil.trim(phone);
        String cleanAddress = ValidationUtil.trim(address);

        if (cleanFullName.isEmpty()) {
            throw new IllegalArgumentException("Họ và tên không được để trống.");
        }
        if (!ValidationUtil.isValidEmail(cleanEmail)) {
            throw new IllegalArgumentException("Địa chỉ email không hợp lệ.");
        }
        if (!cleanPhone.isEmpty() && !ValidationUtil.isValidPhone(cleanPhone)) {
            throw new IllegalArgumentException("Số điện thoại không hợp lệ.");
        }
        if (userDAO.existsByEmail(cleanEmail, Integer.valueOf(userId))) {
            throw new IllegalArgumentException("Email này đã được sử dụng bởi tài khoản khác.");
        }

        User existing = userDAO.findById(userId);
        if (existing == null) {
            throw new IllegalArgumentException("Không tìm thấy tài khoản.");
        }
        existing.setFullName(cleanFullName);
        existing.setEmail(cleanEmail);
        existing.setPhone(cleanPhone);
        existing.setAddress(cleanAddress);
        userDAO.updateProfile(existing);
        return userDAO.findById(userId);
    }

    public void changePassword(int userId, String currentPassword,
                               String newPassword, String confirmPassword) throws SQLException {
        if (ValidationUtil.isEmpty(currentPassword)) {
            throw new IllegalArgumentException("Vui lòng nhập mật khẩu hiện tại.");
        }
        if (newPassword == null || newPassword.length() < 6) {
            throw new IllegalArgumentException("Mật khẩu mới phải có ít nhất 6 ký tự.");
        }
        if (!newPassword.equals(confirmPassword)) {
            throw new IllegalArgumentException("Mật khẩu xác nhận không khớp.");
        }
        User user = userDAO.findById(userId);
        if (user == null) {
            throw new IllegalArgumentException("Không tìm thấy tài khoản.");
        }
        if (!PasswordUtil.verifyPassword(currentPassword, user.getPasswordHash())) {
            throw new IllegalArgumentException("Mật khẩu hiện tại không chính xác.");
        }
        userDAO.updatePassword(userId, PasswordUtil.hashPassword(newPassword));
    }

    public User findById(int id) throws SQLException {
        return userDAO.findById(id);
    }

    public List<User> findAll(String keyword) throws SQLException {
        return userDAO.findAll(keyword);
    }

    public void updateRoleAndStatus(int targetUserId, int currentAdminId,
                                    String role, boolean active) throws SQLException {
        if (!"ADMIN".equals(role) && !"CUSTOMER".equals(role)) {
            throw new IllegalArgumentException("Vai trò người dùng không hợp lệ.");
        }
        if (targetUserId == currentAdminId) {
            if (!active) {
                throw new IllegalArgumentException("Không thể tự khóa tài khoản quản trị đang đăng nhập.");
            }
            if (!"ADMIN".equals(role)) {
                throw new IllegalArgumentException("Không thể tự hạ quyền quản trị của chính mình.");
            }
        }
        if (!userDAO.updateRoleAndStatus(targetUserId, role, active)) {
            throw new IllegalArgumentException("Không tìm thấy tài khoản cần cập nhật.");
        }
    }
}
