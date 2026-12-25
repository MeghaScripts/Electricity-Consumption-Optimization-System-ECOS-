package com.ecos.servlet;

import com.ecos.dao.*;
import com.ecos.model.Billing;
import com.ecos.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

public class AdminServlet extends HttpServlet {

    private final UserDAO        userDAO    = new UserDAO();
    private final ApplianceDAO   applDAO    = new ApplianceDAO();
    private final EnergyUsageDAO usageDAO   = new EnergyUsageDAO();
    private final BillingDAO     billingDAO = new BillingDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login"); return;
        }
        User user = (User) session.getAttribute("user");
        if (!"admin".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/dashboard"); return;
        }

        // Toggle user status action
        String action = req.getParameter("action");
        if ("toggle".equals(action)) {
            int userId = Integer.parseInt(req.getParameter("uid"));
            userDAO.toggleUserStatus(userId);
            req.setAttribute("success", "User status updated.");
        }

        List<User>    allUsers   = userDAO.getAllUsers();
        List<Billing> allBilling = billingDAO.getAllBilling();
        int    totalUsers    = userDAO.countUsers();
        int    totalAppl     = applDAO.countAll();
        double totalUnits    = usageDAO.getTotalUnitsAllUsers();
        double totalRevenue  = billingDAO.getTotalPredictedRevenue();

        // Build chart data for top users by units
        StringBuilder userNames  = new StringBuilder("[");
        StringBuilder userScores = new StringBuilder("[");
        for (User u : allUsers) {
            if (!"admin".equals(u.getRole())) {
                userNames.append("'").append(u.getFullName()).append("',");
                userScores.append(u.getEnergyScore()).append(",");
            }
        }
        if (userNames.length() > 1) { userNames.deleteCharAt(userNames.length()-1); userScores.deleteCharAt(userScores.length()-1); }
        userNames.append("]"); userScores.append("]");

        req.setAttribute("allUsers",     allUsers);
        req.setAttribute("allBilling",   allBilling);
        req.setAttribute("totalUsers",   totalUsers);
        req.setAttribute("totalAppl",    totalAppl);
        req.setAttribute("totalUnits",   Math.round(totalUnits * 100.0) / 100.0);
        req.setAttribute("totalRevenue", Math.round(totalRevenue * 100.0) / 100.0);
        req.setAttribute("userNames",    userNames.toString());
        req.setAttribute("userScores",   userScores.toString());

        req.getRequestDispatcher("/pages/admin.jsp").forward(req, resp);
    }
}
