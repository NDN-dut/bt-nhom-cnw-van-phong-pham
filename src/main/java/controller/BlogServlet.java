package controller;

import model.bean.Post;
import model.bo.PostBO;
import util.ValidationUtil;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet(urlPatterns={"/blogs","/blogs/*"})
public class BlogServlet extends BaseServlet {
    private final PostBO postBO=new PostBO();
    private static final int PAGE_SIZE=6;

    @Override
    protected void doGet(HttpServletRequest request,HttpServletResponse response) throws ServletException,IOException {
        try {
            loadStorefrontNav(request);
            String path=request.getPathInfo();
            if (path!=null && !"/".equals(path)) {
                Post post=postBO.findPublic(path.substring(1));
                if (post==null) {
                    response.sendError(404);
                    return;
                }
                request.setAttribute("post",post);
                request.setAttribute("articlePage",true);
                request.setAttribute("pageTitle",post.getTitle());
            } else {
                String keyword=ValidationUtil.trim(request.getParameter("q"));
                int total=postBO.count(keyword,true);
                int pages=Math.max(1,(total+PAGE_SIZE-1)/PAGE_SIZE);
                int page=Math.min(pages,Math.max(1,ValidationUtil.parseInt(request.getParameter("page"),1)));
                request.setAttribute("posts",postBO.search(keyword,true,page,PAGE_SIZE));
                request.setAttribute("totalPosts",total);
                request.setAttribute("keyword",keyword);
                request.setAttribute("currentPage",page);
                request.setAttribute("totalPages",pages);
                request.setAttribute("pageTitle","Bài viết");
            }
            forward(request,response,"/WEB-INF/views/customer/blogs.jsp");
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải bài viết",e);
        }
    }
}
