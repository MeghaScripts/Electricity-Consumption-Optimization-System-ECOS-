package com.ecos.servlet;

import com.ecos.dao.ApplianceDAO;
import com.ecos.model.Appliance;
import com.ecos.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

public class ApplianceServlet extends HttpServlet {

    private final ApplianceDAO applianceDAO = new ApplianceDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login"); return;
        }
        User user = (User) session.getAttribute("user");

        String action = req.getParameter("action");
        if ("delete".equals(action)) {
            int appId = Integer.parseInt(req.getParameter("id"));
            applianceDAO.deleteAppliance(appId, user.getUserId());
            req.setAttribute("success", "Appliance removed successfully.");
        }

        List<Appliance> appliances = applianceDAO.getAppliancesByUser(user.getUserId());
        req.setAttribute("appliances", appliances);
        req.getRequestDispatcher("/pages/appliances.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login"); return;
        }
        User user = (User) session.getAttribute("user");

        String name     = req.getParameter("name");
        String category = req.getParameter("category");
        String wattageS = req.getParameter("wattage");
        String room     = req.getParameter("room");
        String brand    = req.getParameter("brand");
        String yearS    = req.getParameter("purchaseYear");

        if (name == null || name.trim().isEmpty() || wattageS == null) {
            req.setAttribute("error", "Name and wattage are required.");
        } else {
            try {
                Appliance a = new Appliance();
                a.setUserId(user.getUserId());
                a.setName(name.trim());
                a.setCategory(category);
                a.setWattage(Double.parseDouble(wattageS));
                a.setRoom(room != null ? room.trim() : "");
                a.setBrand(brand != null ? brand.trim() : "");
                a.setPurchaseYear(yearS != null && !yearS.isEmpty() ? Integer.parseInt(yearS) : 0);
                boolean ok = applianceDAO.addAppliance(a);
                if (ok) req.setAttribute("success", "Appliance added successfully!");
                else    req.setAttribute("error", "Failed to add appliance.");
            } catch (NumberFormatException e) {
                req.setAttribute("error", "Invalid wattage value.");
            }
        }

        List<Appliance> appliances = applianceDAO.getAppliancesByUser(user.getUserId());
        req.setAttribute("appliances", appliances);
        req.getRequestDispatcher("/pages/appliances.jsp").forward(req, resp);
    }
}
