package util;

import javax.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;

public final class UploadUtil {
    private static final long MAX_FILE_SIZE = 5L * 1024L * 1024L; // 5MB
    private static final Set<String> ALLOWED_EXTENSIONS = new HashSet<String>(
            Arrays.asList(".jpg", ".jpeg", ".png", ".webp", ".gif", ".svg")
    );

    private UploadUtil() {
    }

    public static File getUploadRootDir() {
        String customDir = System.getProperty("vpp.upload.dir");
        if (customDir != null && !customDir.trim().isEmpty()) {
            return new File(customDir.trim());
        }
        String catalinaBase = System.getProperty("catalina.base");
        if (catalinaBase != null && !catalinaBase.trim().isEmpty()) {
            return new File(catalinaBase, "vpp-uploads");
        }
        return new File(System.getProperty("user.home"), ".van-phong-pham" + File.separator + "uploads");
    }

    public static String saveProductImage(Part filePart) throws IOException {
        if (filePart == null || filePart.getSize() <= 0) {
            return null;
        }
        if (filePart.getSize() > MAX_FILE_SIZE) {
            throw new IOException("Kích thước ảnh vượt quá giới hạn 5MB.");
        }

        String submittedName = extractFileName(filePart);
        String ext = getExtension(submittedName);
        if (!ALLOWED_EXTENSIONS.contains(ext)) {
            throw new IOException("Định dạng ảnh không hợp lệ. Chỉ chấp nhận JPG, PNG, WEBP, GIF hoặc SVG.");
        }

        File productsDir = new File(getUploadRootDir(), "products");
        if (!productsDir.exists() && !productsDir.mkdirs()) {
            throw new IOException("Không thể tạo thư mục lưu ảnh upload.");
        }

        String savedFileName = UUID.randomUUID().toString().replace("-", "") + ext;
        File destination = new File(productsDir, savedFileName);

        try (InputStream in = filePart.getInputStream()) {
            Files.copy(in, destination.toPath(), StandardCopyOption.REPLACE_EXISTING);
        }
        return "uploads/products/" + savedFileName;
    }

    private static String extractFileName(Part part) {
        String submitted = part.getSubmittedFileName();
        if (submitted != null && !submitted.trim().isEmpty()) {
            int slash = Math.max(submitted.lastIndexOf('/'), submitted.lastIndexOf('\\'));
            return slash >= 0 ? submitted.substring(slash + 1) : submitted;
        }
        String contentDisp = part.getHeader("content-disposition");
        if (contentDisp != null) {
            String[] tokens = contentDisp.split(";");
            for (int i = 0; i < tokens.length; i++) {
                String token = tokens[i].trim();
                if (token.startsWith("filename=")) {
                    String name = token.substring("filename=".length()).replace("\"", "");
                    int slash = Math.max(name.lastIndexOf('/'), name.lastIndexOf('\\'));
                    return slash >= 0 ? name.substring(slash + 1) : name;
                }
            }
        }
        return "";
    }

    private static String getExtension(String fileName) {
        if (fileName == null) {
            return "";
        }
        int dot = fileName.lastIndexOf('.');
        if (dot < 0) {
            return "";
        }
        return fileName.substring(dot).toLowerCase(Locale.ENGLISH);
    }
}
