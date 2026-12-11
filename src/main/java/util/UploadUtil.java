package util;

import javax.imageio.ImageIO;
import javax.imageio.ImageReader;
import javax.imageio.stream.ImageInputStream;
import javax.imageio.stream.MemoryCacheImageInputStream;
import javax.servlet.http.Part;
import java.awt.Color;
import java.awt.Graphics2D;
import java.awt.RenderingHints;
import java.awt.image.BufferedImage;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Iterator;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;

public final class UploadUtil {
    private static final long MAX_FILE_SIZE = 5L * 1024L * 1024L; // 5MB
    private static final int CATEGORY_IMAGE_SIZE = 480;
    private static final long MAX_CATEGORY_PIXELS = 16_000_000L;
    private static final String CATEGORY_IMAGE_PATH = "uploads/categories/";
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

    public static String saveCategoryImage(Part part) throws IOException {
        if (part == null || part.getSubmittedFileName() == null || part.getSubmittedFileName().isEmpty()) {
            return null;
        }
        if (part.getSize() > MAX_FILE_SIZE) {
            throw new IllegalArgumentException("Ảnh danh mục không được vượt quá 5 MB.");
        }
        String extension = getExtension(part.getSubmittedFileName());
        boolean png = ".png".equals(extension);
        if (!png && !".jpg".equals(extension) && !".jpeg".equals(extension)) {
            throw new IllegalArgumentException("Ảnh danh mục phải là tệp JPG hoặc PNG.");
        }

        BufferedImage source = readCategoryImage(part, png ? "png" : "JPEG");
        BufferedImage square = new BufferedImage(CATEGORY_IMAGE_SIZE, CATEGORY_IMAGE_SIZE, BufferedImage.TYPE_INT_RGB);
        Graphics2D graphics = square.createGraphics();
        try {
            graphics.setColor(Color.WHITE);
            graphics.fillRect(0, 0, CATEGORY_IMAGE_SIZE, CATEGORY_IMAGE_SIZE);
            graphics.setRenderingHint(RenderingHints.KEY_INTERPOLATION, RenderingHints.VALUE_INTERPOLATION_BICUBIC);
            double scale = (double) CATEGORY_IMAGE_SIZE / Math.max(source.getWidth(), source.getHeight());
            int width = Math.max(1, (int) Math.round(source.getWidth() * scale));
            int height = Math.max(1, (int) Math.round(source.getHeight() * scale));
            graphics.drawImage(source, (CATEGORY_IMAGE_SIZE - width) / 2, (CATEGORY_IMAGE_SIZE - height) / 2,
                    width, height, null);
        } finally {
            graphics.dispose();
        }

        File directory = new File(getUploadRootDir(), "categories");
        Files.createDirectories(directory.toPath());
        String fileName = UUID.randomUUID().toString() + ".jpg";
        File destination = new File(directory, fileName);
        try {
            if (!ImageIO.write(square, "JPEG", destination)) {
                throw new IOException("Không thể tạo tệp ảnh danh mục.");
            }
        } catch (IOException e) {
            deleteCategoryImage(CATEGORY_IMAGE_PATH + fileName);
            throw e;
        }
        return CATEGORY_IMAGE_PATH + fileName;
    }

    private static BufferedImage readCategoryImage(Part part, String format) throws IOException {
        try (InputStream stream = part.getInputStream(); ImageInputStream input = new MemoryCacheImageInputStream(stream)) {
            Iterator<ImageReader> readers = ImageIO.getImageReaders(input);
            if (!readers.hasNext()) {
                throw new IllegalArgumentException("Tệp ảnh bị hỏng hoặc không đúng định dạng.");
            }
            ImageReader reader = readers.next();
            try {
                reader.setInput(input, true, true);
                if (!format.equalsIgnoreCase(reader.getFormatName())) {
                    throw new IllegalArgumentException("Nội dung tệp không khớp với định dạng ảnh đã chọn.");
                }
                if ((long) reader.getWidth(0) * reader.getHeight(0) > MAX_CATEGORY_PIXELS) {
                    throw new IllegalArgumentException("Ảnh danh mục không được vượt quá 16 megapixel.");
                }
                return reader.read(0);
            } finally {
                reader.dispose();
            }
        } catch (IOException e) {
            throw new IllegalArgumentException("Không thể đọc tệp ảnh danh mục.", e);
        }
    }

    public static void deleteCategoryImage(String path) {
        if (path == null || !path.matches("uploads/categories/[a-f0-9-]{36}\\.jpg")) {
            return;
        }
        try {
            Files.deleteIfExists(new File(getUploadRootDir(), path.substring("uploads/".length())).toPath());
        } catch (IOException e) {
            java.util.logging.Logger.getLogger(UploadUtil.class.getName()).log(
                    java.util.logging.Level.WARNING, "Không thể dọn tệp ảnh danh mục: " + path, e);
        }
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
