package controller.admin;

import controller.BaseServlet;
import model.bean.ContactRequest;
import model.bo.ContactRequestBO;
import util.ValidationUtil;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/admin/contacts")
public class AdminContactServlet extends BaseServlet {
    private final ContactRequestBO contactBO=new ContactRequestBO();
    private static final int PAGE_SIZE=10;

    @Override
    protected void doGet(HttpServletRequest request,HttpServletResponse response) throws ServletException,IOException {
        try {
            request.setAttribute("adminMenu","contacts");
            request.setAttribute("pageTitle","Yêu cầu liên hệ");
            int id=ValidationUtil.parseInt(request.getParameter("id"),0);
            if (id>0) {
                ContactRequest contact=contactBO.find(id);
                if (contact==null) {
                    response.sendError(404);
                    return;
                }
                request.setAttribute("contact",contact);
            } else {
                String q=ValidationUtil.trim(request.getParameter("q"));
                String status=contactBO.normalizeStatus(request.getParameter("status"));
                int total=contactBO.count(q,status);
                int pages=Math.max(1,(total+PAGE_SIZE-1)/PAGE_SIZE);
                int page=Math.min(pages,Math.max(1,ValidationUtil.parseInt(request.getParameter("page"),1)));
                request.setAttribute("contacts",contactBO.search(q,status,page,PAGE_SIZE));
                request.setAttribute("keyword",q);
                request.setAttribute("statusFilter",status);
                request.setAttribute("totalRequests",total);
                request.setAttribute("totalPages",pages);
                request.setAttribute("currentPage",page);
            }
            forward(request,response,"/WEB-INF/views/admin/contacts.jsp");
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải yêu cầu liên hệ",e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,HttpServletResponse response) throws ServletException,IOException {
        int id=ValidationUtil.parseInt(request.getParameter("id"),0);
        try {
            contactBO.update(id,request.getParameter("status"),request.getParameter("adminNote"),getCurrentUser(request).getId());
            setFlashSuccess(request,"Đã cập nhật yêu cầu liên hệ.");
        } catch (IllegalArgumentException e) {
            setFlashError(request,e.getMessage());
        } catch (SQLException e) {
            throw new ServletException("Lỗi cập nhật yêu cầu",e);
        }
        response.sendRedirect(request.getContextPath()+"/admin/contacts?id="+id);
    }
}
