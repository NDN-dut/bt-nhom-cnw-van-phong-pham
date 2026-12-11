package controller;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet(urlPatterns={"/pages","/about","/shopping-guide","/shipping-returns","/faq","/buy-now"})
public class InformationServlet extends BaseServlet {
    @Override
    protected void doGet(HttpServletRequest request,HttpServletResponse response) throws ServletException,IOException {
        String path=request.getServletPath();
        if ("/buy-now".equals(path)) {
            response.sendRedirect(request.getContextPath()+"/products");
            return;
        }
        String title;
        switch (path) {
            case "/shopping-guide": title="Hướng dẫn mua hàng"; break;
            case "/shipping-returns": title="Giao hàng & đổi trả"; break;
            case "/faq": title="Câu hỏi thường gặp"; break;
            default: title="Giới thiệu";
        }
        try {
            loadStorefrontNav(request);
            request.setAttribute("infoPath",path);
            request.setAttribute("pageTitle",title);
            forward(request,response,"/WEB-INF/views/customer/information.jsp");
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải thông tin cửa hàng",e);
        }
    }
}
