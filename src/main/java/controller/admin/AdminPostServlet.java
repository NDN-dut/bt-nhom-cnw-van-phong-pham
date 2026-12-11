package controller.admin;

import controller.BaseServlet;
import model.bean.Post;
import model.bo.PostBO;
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

@WebServlet("/admin/posts")
@MultipartConfig(fileSizeThreshold=1024*1024,maxFileSize=5*1024*1024,maxRequestSize=6*1024*1024)
public class AdminPostServlet extends BaseServlet {
    private final PostBO postBO=new PostBO();
    private static final int PAGE_SIZE=10;

    @Override
    protected void doGet(HttpServletRequest request,HttpServletResponse response) throws ServletException,IOException {
        try {
            request.setAttribute("adminMenu","posts");
            String action=request.getParameter("action");
            if ("create".equals(action) || "edit".equals(action)) {
                Post post=new Post();
                post.setStatus("DRAFT");
                if ("edit".equals(action)) {
                    post=postBO.findById(ValidationUtil.parseInt(request.getParameter("id"),0));
                    if (post==null) {
                        response.sendError(404);
                        return;
                    }
                }
                request.setAttribute("post",post);
                request.setAttribute("pageTitle",post.getId()>0 ? "Chỉnh sửa bài viết" : "Thêm bài viết");
            } else {
                String keyword=ValidationUtil.trim(request.getParameter("q"));
                int total=postBO.count(keyword,false);
                int pages=Math.max(1,(total+PAGE_SIZE-1)/PAGE_SIZE);
                int page=Math.min(pages,Math.max(1,ValidationUtil.parseInt(request.getParameter("page"),1)));
                request.setAttribute("posts",postBO.search(keyword,false,page,PAGE_SIZE));
                request.setAttribute("keyword",keyword);
                request.setAttribute("currentPage",page);
                request.setAttribute("totalPages",pages);
                request.setAttribute("pageTitle","Quản lý bài viết");
            }
            forward(request,response,"/WEB-INF/views/admin/posts.jsp");
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải quản lý bài viết",e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,HttpServletResponse response) throws ServletException,IOException {
        Post post=new Post();
        String uploaded=null;
        String previousCover=ProductBO.DEFAULT_IMAGE;
        try {
            post.setId(ValidationUtil.parseInt(request.getParameter("id"),0));
            if (post.getId()>0) {
                Post previous=postBO.findById(post.getId());
                if (previous==null) {
                    response.sendError(404);
                    return;
                }
                previousCover=previous.getCoverImage();
                post.setCoverImage(previousCover);
            }
            post.setTitle(request.getParameter("title"));
            post.setSlug(request.getParameter("slug"));
            post.setSummary(request.getParameter("summary"));
            post.setContent(request.getParameter("content"));
            post.setStatus(request.getParameter("status"));
            post.setAuthorId(getCurrentUser(request).getId());
            Part image=request.getPart("coverImage");
            uploaded=UploadUtil.saveCategoryImage(image);
            if (uploaded!=null) {
                post.setCoverImage(uploaded);
            }
            if ("1".equals(request.getParameter("removeCover")) && uploaded==null) {
                post.setCoverImage(ProductBO.DEFAULT_IMAGE);
            }
            postBO.save(post);
        } catch (IllegalArgumentException e) {
            UploadUtil.deleteCategoryImage(uploaded);
            post.setCoverImage(previousCover);
            request.setAttribute("post",post);
            request.setAttribute("errorMessage",e.getMessage());
            request.setAttribute("adminMenu","posts");
            request.setAttribute("pageTitle","Chỉnh sửa bài viết");
            forward(request,response,"/WEB-INF/views/admin/posts.jsp");
            return;
        } catch (IOException e) {
            UploadUtil.deleteCategoryImage(uploaded);
            throw new ServletException("Không thể lưu ảnh bìa",e);
        } catch (SQLException e) {
            UploadUtil.deleteCategoryImage(uploaded);
            throw new ServletException("Lỗi lưu bài viết",e);
        }
        setFlashSuccess(request,"Đã lưu bài viết.");
        response.sendRedirect(request.getContextPath()+"/admin/posts");
    }
}
