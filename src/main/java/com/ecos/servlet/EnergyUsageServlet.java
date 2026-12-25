package com.ecos.servlet;

import com.ecos.dao.ApplianceDAO;
import com.ecos.dao.EnergyUsageDAO;
import com.ecos.model.Appliance;
import com.ecos.model.EnergyUsage;
import com.ecos.model.User;
import com.ecos.util.TariffCalculator;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Date;
import java.sql.Time;
import java.util.List;

public class EnergyUsageServlet extends HttpServlet {

    private final EnergyUsageDAO usageDAO = new EnergyUsageDAO();
    private final ApplianceDAO   applDAO  = new ApplianceDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login"); return;
        }
        User user = (User) session.getAttribute("user");
        int uid = user.getUserId();

        List<Appliance>   appliances  = applDAO.getAppliancesByUser(uid);
        List<EnergyUsage> recentLogs  = usageDAO.getRecentByUser(uid, 30);

        req.setAttribute("appliances",  appliances);
        req.setAttribute("recentLogs",  recentLogs);
        req.setAttribute("totalUnits",  usageDAO.getCurrentMonthUnits(uid));
        req.setAttribute("peakUnits",   usageDAO.getPeakHourUnits(uid));

        req.getRequestDispatcher("/pages/usage.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login"); return;
        }
        User user = (User) session.getAttribute("user");

        try {
            int    applianceId = Integer.parseInt(req.getParameter("applianceId"));
            String usageDateS  = req.getParameter("usageDate");
            String startTimeS  = req.getParameter("startTime");
            String endTimeS    = req.getParameter("endTime");

            // Calculate hours
            Time start = Time.valueOf(startTimeS + ":00");
            Time end   = Time.valueOf(endTimeS   + ":00");
            double hours = (end.getTime() - start.getTime()) / (1000.0 * 3600.0);
            if (hours <= 0) hours += 24; // overnight usage

            Appliance a = applDAO.getById(applianceId);
            if (a == null) {
                req.setAttribute("error", "Appliance not found.");
            } else {
                double units = TariffCalculator.toUnits(a.getWattage(), hours);
                double cost  = TariffCalculator.sessionCost(a.getWattage(), hours);

                // Detect peak hour (18:00 - 22:00)
                int startHour = Integer.parseInt(startTimeS.split(":")[0]);
                boolean isPeak = startHour >= 18 && startHour < 22;

                EnergyUsage eu = new EnergyUsage();
                eu.setApplianceId(applianceId);
                eu.setUserId(user.getUserId());
                eu.setUsageDate(Date.valueOf(usageDateS));
                eu.setStartTime(start);
                eu.setEndTime(end);
                eu.setHoursUsed(Math.round(hours * 100.0) / 100.0);
                eu.setUnitsConsumed(units);
                eu.setCostEstimate(cost);
                eu.setPeakHour(isPeak);

                boolean ok = usageDAO.logUsage(eu);
                if (ok) req.setAttribute("success",
                    "Usage logged! " + units + " kWh, ₹" + cost + (isPeak ? " ⚡ Peak hour!" : ""));
                else req.setAttribute("error", "Failed to log usage.");
            }
        } catch (Exception e) {
            req.setAttribute("error", "Invalid input: " + e.getMessage());
        }

        doGet(req, resp);
    }
}
