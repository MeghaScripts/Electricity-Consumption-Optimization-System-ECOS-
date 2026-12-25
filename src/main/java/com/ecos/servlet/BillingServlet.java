package com.ecos.servlet;

import com.ecos.dao.BillingDAO;
import com.ecos.dao.EnergyUsageDAO;
import com.ecos.model.Billing;
import com.ecos.model.User;
import com.ecos.util.TariffCalculator;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;
import java.util.Map;

public class BillingServlet extends HttpServlet {

    private final BillingDAO     billingDAO = new BillingDAO();
    private final EnergyUsageDAO usageDAO   = new EnergyUsageDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login"); return;
        }
        User user = (User) session.getAttribute("user");
        int uid = user.getUserId();

        // Refresh prediction
        double currentUnits   = usageDAO.getCurrentMonthUnits(uid);
        int    daysLogged     = usageDAO.getDaysLoggedThisMonth(uid);
        double lastMonthUnits = billingDAO.getLastMonthUnits(uid);
        double predictedUnits = TariffCalculator.predictMonthlyUnits(currentUnits, daysLogged, lastMonthUnits);
        double predictedBill  = TariffCalculator.calculateBill(predictedUnits);
        double taxes          = predictedBill * TariffCalculator.getTaxRate();
        billingDAO.savePrediction(uid, currentUnits, predictedUnits, predictedBill, taxes);

        List<Billing> history    = billingDAO.getBillingHistory(uid);
        Billing       current    = billingDAO.getCurrentMonthBill(uid);

        // Chart: month -> bill amount for history
        StringBuilder billLabels = new StringBuilder("[");
        StringBuilder billData   = new StringBuilder("[");
        for (Billing b : history) {
            billLabels.append("'").append(b.getBillingMonth()).append("',");
            billData.append(b.getDisplayBill()).append(",");
        }
        if (billLabels.length() > 1) { billLabels.deleteCharAt(billLabels.length()-1); billData.deleteCharAt(billData.length()-1); }
        billLabels.append("]"); billData.append("]");

        // Category cost breakdown
        Map<String, Double> catBreakdown = usageDAO.getCategoryBreakdown(uid);

        req.setAttribute("history",        history);
        req.setAttribute("currentBill",    current);
        req.setAttribute("predictedBill",  predictedBill);
        req.setAttribute("predictedUnits", Math.round(predictedUnits * 100.0) / 100.0);
        req.setAttribute("currentUnits",   Math.round(currentUnits * 100.0) / 100.0);
        req.setAttribute("currentSlab",    TariffCalculator.getSlabLabel(currentUnits));
        req.setAttribute("billLabels",     billLabels.toString());
        req.setAttribute("billData",       billData.toString());
        req.setAttribute("catBreakdown",   catBreakdown);
        req.setAttribute("fixedCharge",    TariffCalculator.getFixedCharge());
        req.setAttribute("taxes",          Math.round(taxes * 100.0) / 100.0);

        req.getRequestDispatcher("/pages/billing.jsp").forward(req, resp);
    }
}
