package controller;

import util.UploadUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.util.Locale;

@WebServlet("/uploads/*")
public class UploadedFileServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String pathInfo = request.getPathInfo();
        if (pathInfo == null || pathInfo.trim().isEmpty() || "/".equals(pathInfo)) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        File rootDir = UploadUtil.getUploadRootDir().getCanonicalFile();
        File requestedFile = new File(rootDir, pathInfo).getCanonicalFile();

        if (!requestedFile.getPath().startsWith(rootDir.getPath() + File.separator)
                || !requestedFile.exists() || !requestedFile.isFile()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        String name = requestedFile.getName().toLowerCase(Locale.ENGLISH);
        String contentType = getServletContext().getMimeType(name);
        if (contentType == null) {
            if (name.endsWith(".svg")) {
                contentType = "image/svg+xml";
            } else if (name.endsWith(".webp")) {
                contentType = "image/webp";
            } else if (name.endsWith(".png")) {
                contentType = "image/png";
            } else if (name.endsWith(".gif")) {
                contentType = "image/gif";
            } else {
                contentType = "image/jpeg";
            }
        }

        response.setContentType(contentType);
        response.setContentLengthLong(requestedFile.length());
        response.setHeader("Cache-Control", "public, max-age=86400");
        Files.copy(requestedFile.toPath(), response.getOutputStream());
    }
}
