package controller.admin;

import controller.BaseServlet;
import model.bean.OrderDateRange;
import model.bo.OrderBO;
import util.ValidationUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/admin/reports")
public class AdminReportServlet extends BaseServlet {
    private static final long serialVersionUID = 1L;
    private final OrderBO orderBO = new OrderBO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String from = ValidationUtil.trim(request.getParameter("from"));
        String to = ValidationUtil.trim(request.getParameter("to"));
        request.setAttribute("fromDate", from);
        request.setAttribute("toDate", to);
        request.setAttribute("pageTitle", "Báo cáo bán hàng");
        request.setAttribute("adminMenu", "reports");
        try {
            request.setAttribute("report", orderBO.getSalesReport(OrderDateRange.parse(from, to)));
        } catch (IllegalArgumentException e) {
            request.setAttribute("filterError", e.getMessage());
        } catch (SQLException e) {
            throw new ServletException("Lỗi tải báo cáo bán hàng", e);
        }
        forward(request, response, "/WEB-INF/views/admin/reports.jsp");
    }
}
