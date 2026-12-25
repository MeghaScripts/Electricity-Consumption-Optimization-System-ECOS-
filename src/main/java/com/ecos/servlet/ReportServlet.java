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

public class ReportServlet extends HttpServlet {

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

        List<Billing>        history      = billingDAO.getBillingHistory(uid);
        Map<String, Double>  monthlyUnits = usageDAO.getMonthlyUnits(uid);
        Map<String, Double>  catBreakdown = usageDAO.getCategoryBreakdown(uid);
        double               currentUnits = usageDAO.getCurrentMonthUnits(uid);
        double               peakUnits    = usageDAO.getPeakHourUnits(uid);

        // Comparison data: build arrays for chart
        StringBuilder monthLabels = new StringBuilder("[");
        StringBuilder monthUnits  = new StringBuilder("[");
        StringBuilder monthBills  = new StringBuilder("[");
        for (Billing b : history) {
            monthLabels.append("'").append(b.getBillingMonth()).append("',");
            monthUnits.append(b.getTotalUnits()).append(",");
            monthBills.append(b.getDisplayBill()).append(",");
        }
        if (monthLabels.length()>1){monthLabels.deleteCharAt(monthLabels.length()-1);monthUnits.deleteCharAt(monthUnits.length()-1);monthBills.deleteCharAt(monthBills.length()-1);}
        monthLabels.append("]"); monthUnits.append("]"); monthBills.append("]");

        // Category chart
        StringBuilder catL = new StringBuilder("[");
        StringBuilder catD = new StringBuilder("[");
        for (Map.Entry<String,Double> e : catBreakdown.entrySet()) {
            catL.append("'").append(e.getKey()).append("',");
            catD.append(e.getValue()).append(",");
        }
        if (catL.length()>1){catL.deleteCharAt(catL.length()-1);catD.deleteCharAt(catD.length()-1);}
        catL.append("]"); catD.append("]");

        req.setAttribute("history",      history);
        req.setAttribute("monthlyUnits", monthlyUnits);
        req.setAttribute("catBreakdown", catBreakdown);
        req.setAttribute("currentUnits", Math.round(currentUnits*100)/100.0);
        req.setAttribute("peakUnits",    Math.round(peakUnits*100)/100.0);
        req.setAttribute("monthLabels",  monthLabels.toString());
        req.setAttribute("monthUnits",   monthUnits.toString());
        req.setAttribute("monthBills",   monthBills.toString());
        req.setAttribute("catLabels",    catL.toString());
        req.setAttribute("catData",      catD.toString());

        req.getRequestDispatcher("/pages/report.jsp").forward(req, resp);
    }
}
