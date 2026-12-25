package com.ecos.servlet;

import com.ecos.dao.*;
import com.ecos.engine.RulesEngine;
import com.ecos.model.*;
import com.ecos.util.TariffCalculator;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.*;

public class DashboardServlet extends HttpServlet {

    private final EnergyUsageDAO usageDAO   = new EnergyUsageDAO();
    private final ApplianceDAO   applDAO    = new ApplianceDAO();
    private final BillingDAO     billingDAO = new BillingDAO();
    private final UserDAO        userDAO    = new UserDAO();
    private final RulesEngine    engine     = new RulesEngine();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        User user = (User) session.getAttribute("user");
        int uid = user.getUserId();

        // ── Core metrics ────────────────────────────────────────────────
        double currentUnits = usageDAO.getCurrentMonthUnits(uid);
        double peakUnits    = usageDAO.getPeakHourUnits(uid);
        double currentCost  = usageDAO.getCurrentMonthCost(uid);
        int    appCount     = applDAO.countByUser(uid);
        int    daysLogged   = usageDAO.getDaysLoggedThisMonth(uid);

        // ── Bill prediction ─────────────────────────────────────────────
        double lastMonthUnits    = billingDAO.getLastMonthUnits(uid);
        double predictedUnits    = TariffCalculator.predictMonthlyUnits(currentUnits, daysLogged, lastMonthUnits);
        double predictedBill     = TariffCalculator.calculateBill(predictedUnits);
        double taxes             = predictedBill * TariffCalculator.getTaxRate();

        // Save prediction to DB
        billingDAO.savePrediction(uid, currentUnits, predictedUnits, predictedBill, taxes);

        // ── Energy score ────────────────────────────────────────────────
        double score = engine.computeEnergyScore(uid);
        userDAO.updateEnergyScore(uid, score);
        user.setEnergyScore(score);
        session.setAttribute("user", user);

        // ── Chart data: monthly units (last 6 months) ────────────────
        Map<String, Double> monthlyUnits = usageDAO.getMonthlyUnits(uid);
        StringBuilder chartLabels = new StringBuilder("[");
        StringBuilder chartData   = new StringBuilder("[");
        for (Map.Entry<String, Double> e : monthlyUnits.entrySet()) {
            chartLabels.append("'").append(e.getKey()).append("',");
            chartData.append(e.getValue()).append(",");
        }
        if (chartLabels.length() > 1) { chartLabels.deleteCharAt(chartLabels.length()-1); chartData.deleteCharAt(chartData.length()-1); }
        chartLabels.append("]"); chartData.append("]");

        // ── Chart data: hourly distribution ─────────────────────────
        Map<Integer, Double> hourly = usageDAO.getHourlyDistribution(uid);
        StringBuilder hourlyData = new StringBuilder("[");
        for (int h = 0; h < 24; h++) hourlyData.append(hourly.getOrDefault(h, 0.0)).append(",");
        if (hourlyData.length() > 1) hourlyData.deleteCharAt(hourlyData.length()-1);
        hourlyData.append("]");

        // ── Category breakdown ─────────────────────────────────────
        Map<String, Double> catMap = usageDAO.getCategoryBreakdown(uid);
        StringBuilder catLabels = new StringBuilder("[");
        StringBuilder catData   = new StringBuilder("[");
        for (Map.Entry<String, Double> e : catMap.entrySet()) {
            catLabels.append("'").append(capitalize(e.getKey())).append("',");
            catData.append(e.getValue()).append(",");
        }
        if (catLabels.length() > 1) { catLabels.deleteCharAt(catLabels.length()-1); catData.deleteCharAt(catData.length()-1); }
        catLabels.append("]"); catData.append("]");

        // ── Recent activity ─────────────────────────────────────────
        List<EnergyUsage> recentLogs = usageDAO.getRecentByUser(uid, 8);

        // ── Suggestions ─────────────────────────────────────────────
        List<OptimizationRule> suggestions = engine.evaluate(uid);

        // ── Peak % ──────────────────────────────────────────────────
        double peakPct = currentUnits > 0 ? Math.round((peakUnits / currentUnits) * 100) : 0;

        // ── Current slab ─────────────────────────────────────────────
        String currentSlab = TariffCalculator.getSlabLabel(currentUnits);
        int    slabProgress = TariffCalculator.slabProgress(currentUnits);

        // Set all attributes
        req.setAttribute("currentUnits",   Math.round(currentUnits * 100.0) / 100.0);
        req.setAttribute("peakUnits",      Math.round(peakUnits * 100.0) / 100.0);
        req.setAttribute("peakPct",        peakPct);
        req.setAttribute("currentCost",    Math.round(currentCost * 100.0) / 100.0);
        req.setAttribute("predictedBill",  predictedBill);
        req.setAttribute("predictedUnits", Math.round(predictedUnits * 100.0) / 100.0);
        req.setAttribute("appCount",       appCount);
        req.setAttribute("energyScore",    score);
        req.setAttribute("scoreLabel",     user.getScoreLabel());
        req.setAttribute("scoreColor",     user.getScoreColor());
        req.setAttribute("currentSlab",    currentSlab);
        req.setAttribute("slabProgress",   slabProgress);
        req.setAttribute("chartLabels",    chartLabels.toString());
        req.setAttribute("chartData",      chartData.toString());
        req.setAttribute("hourlyData",     hourlyData.toString());
        req.setAttribute("catLabels",      catLabels.toString());
        req.setAttribute("catData",        catData.toString());
        req.setAttribute("recentLogs",     recentLogs);
        req.setAttribute("suggestions",    suggestions);
        req.setAttribute("daysLogged",     daysLogged);

        req.getRequestDispatcher("/pages/dashboard.jsp").forward(req, resp);
    }

    private String capitalize(String s) {
        if (s == null || s.isEmpty()) return s;
        return Character.toUpperCase(s.charAt(0)) + s.substring(1);
    }
}
