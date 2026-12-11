package controller;

import model.bean.ContactRequest;
import model.bo.ContactRequestBO;
import util.FormTokens;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/contact")
public class ContactServlet extends BaseServlet {
    private final ContactRequestBO contactBO=new ContactRequestBO();

    @Override
    protected void doGet(HttpServletRequest request,HttpServletResponse response) throws ServletException,IOException {
        render(request,response);
    }

    private void render(HttpServletRequest request,HttpServletResponse response) throws ServletException,IOException {
        try {
            loadStorefrontNav(request);
            request.setAttribute("contactRequestId",FormTokens.get(request.getSession(true),"contactRequestId"));
            request.setAttribute("pageTitle","Liên hệ");
            forward(request,response,"/WEB-INF/views/customer/contact.jsp");
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải trang liên hệ",e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,HttpServletResponse response) throws ServletException,IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session=request.getSession(true);
        if (!FormTokens.matches(session,"publicCsrfToken",request.getParameter("csrfToken"))) {
            response.sendError(403);
            return;
        }
        ContactRequest form=new ContactRequest();
        form.setRequestId(request.getParameter("requestId"));
        form.setFullName(request.getParameter("fullName"));
        form.setEmail(request.getParameter("email"));
        form.setPhone(request.getParameter("phone"));
        form.setSubject(request.getParameter("subject"));
        form.setMessage(request.getParameter("message"));
        request.setAttribute("contactForm",form);
        try {
            synchronized (session) {
                if (!FormTokens.isUuid(form.getRequestId())) {
                    throw new IllegalArgumentException("Biểu mẫu không hợp lệ. Vui lòng tải lại trang.");
                }
                String code=contactBO.findCode(form.getRequestId());
                if (code==null) {
                    if (!FormTokens.matches(session,"contactRequestId",form.getRequestId())) {
                        throw new IllegalArgumentException("Biểu mẫu đã hết hạn. Vui lòng tải lại trang.");
                    }
                    Long last=(Long)session.getAttribute("lastContactTime");
                    if (last!=null && System.currentTimeMillis()-last<30000) {
                        response.setStatus(429);
                        response.setHeader("Retry-After","30");
                        throw new IllegalArgumentException("Vui lòng chờ 30 giây giữa hai yêu cầu liên hệ.");
                    }
                    code=contactBO.submit(form);
                    session.setAttribute("lastContactTime",System.currentTimeMillis());
                    session.removeAttribute("contactRequestId");
                }
                session.setAttribute("contactReceipt",code);
            }
            response.sendRedirect(request.getContextPath()+"/contact?sent=1");
        } catch (IllegalArgumentException e) {
            if (response.getStatus()!=429) {
                response.setStatus(400);
            }
            request.setAttribute("errorMessage",e.getMessage());
            render(request,response);
        } catch (SQLException e) {
            throw new ServletException("Lỗi lưu yêu cầu liên hệ",e);
        }
    }
}
