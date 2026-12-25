package com.ecos.servlet;

import com.ecos.dao.EnergyUsageDAO;
import com.ecos.dao.OptimizationDAO;
import com.ecos.engine.RulesEngine;
import com.ecos.model.OptimizationRule;
import com.ecos.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;
import java.util.Map;

public class OptimizationServlet extends HttpServlet {

    private final RulesEngine     engine    = new RulesEngine();
    private final OptimizationDAO optDAO    = new OptimizationDAO();
    private final EnergyUsageDAO  usageDAO  = new EnergyUsageDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login"); return;
        }
        User user = (User) session.getAttribute("user");
        int uid = user.getUserId();

        // Personalized suggestions
        List<OptimizationRule> triggered = engine.evaluate(uid);
        // All rules (for reference section)
        List<OptimizationRule> allRules  = optDAO.getAllActiveRules();

        // Usage stats for context
        double currentUnits = usageDAO.getCurrentMonthUnits(uid);
        double peakUnits    = usageDAO.getPeakHourUnits(uid);
        double peakPct      = currentUnits > 0 ? Math.round((peakUnits / currentUnits) * 100) : 0;
        double energyScore  = engine.computeEnergyScore(uid);

        // Hourly distribution for peak analysis
        Map<Integer, Double> hourly = usageDAO.getHourlyDistribution(uid);
        StringBuilder hourlyLabels = new StringBuilder("[");
        StringBuilder hourlyData   = new StringBuilder("[");
        for (Map.Entry<Integer, Double> e : hourly.entrySet()) {
            hourlyLabels.append("'").append(e.getKey()).append(":00',");
            hourlyData.append(e.getValue()).append(",");
        }
        if (hourlyLabels.length() > 1) { hourlyLabels.deleteCharAt(hourlyLabels.length()-1); hourlyData.deleteCharAt(hourlyData.length()-1); }
        hourlyLabels.append("]"); hourlyData.append("]");

        req.setAttribute("triggered",    triggered);
        req.setAttribute("allRules",     allRules);
        req.setAttribute("currentUnits", Math.round(currentUnits * 100.0) / 100.0);
        req.setAttribute("peakUnits",    Math.round(peakUnits * 100.0) / 100.0);
        req.setAttribute("peakPct",      peakPct);
        req.setAttribute("energyScore",  energyScore);
        req.setAttribute("scoreLabel",   user.getScoreLabel());
        req.setAttribute("hourlyLabels", hourlyLabels.toString());
        req.setAttribute("hourlyData",   hourlyData.toString());

        req.getRequestDispatcher("/pages/optimize.jsp").forward(req, resp);
    }
}
