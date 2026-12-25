package com.ecos.engine;

import com.ecos.model.OptimizationRule;
import com.ecos.dao.OptimizationDAO;
import com.ecos.dao.EnergyUsageDAO;
import com.ecos.dao.ApplianceDAO;
import com.ecos.model.Appliance;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

/**
 * RulesEngine
 * Evaluates usage data against optimization rules and returns
 * personalized suggestions for a user.
 */
public class RulesEngine {

    private final OptimizationDAO optDAO    = new OptimizationDAO();
    private final EnergyUsageDAO  usageDAO  = new EnergyUsageDAO();
    private final ApplianceDAO    applDAO   = new ApplianceDAO();

    /**
     * Evaluate rules for a user and return applicable suggestions.
     * This is the "AI-like" rule engine.
     */
    public List<OptimizationRule> evaluate(int userId) {
        List<OptimizationRule> triggered = new ArrayList<>();
        List<OptimizationRule> allRules  = optDAO.getAllActiveRules();

        // Gather user context
        double currentUnits  = usageDAO.getCurrentMonthUnits(userId);
        double peakUnits     = usageDAO.getPeakHourUnits(userId);
        double peakPct       = currentUnits > 0 ? (peakUnits / currentUnits) * 100 : 0;
                Map<Integer, Double> hourly = usageDAO.getHourlyDistribution(userId);
        List<Appliance> appliances = applDAO.getAppliancesByUser(userId);

        // Check AC existence and usage
        boolean hasAC = false;
        boolean hasOldFridge = false;
        boolean hasGeyser = false;
        boolean hasWasher = false;
        double acDailyHours = 0;

        for (Appliance a : appliances) {
            if (a.getCategory().equals("cooling") && a.getWattage() >= 800) {
                hasAC = true;
                acDailyHours = a.getTotalHours() > 0 ? a.getTotalHours() / 30.0 : 0;
            }
            if (a.getCategory().equals("kitchen") && a.getAgeYears() >= 5) {
                hasOldFridge = true;
            }
            if (a.getName().toLowerCase().contains("geyser") ||
                a.getName().toLowerCase().contains("heater")) {
                hasGeyser = true;
            }
            if (a.getCategory().equals("laundry")) {
                hasWasher = true;
            }
        }

        // Peak usage window units (18-22)
        double eveningPeakUnits = 0;
        for (int h = 18; h <= 21; h++) {
            eveningPeakUnits += hourly.getOrDefault(h, 0.0);
        }

        // Evaluate each rule
        for (OptimizationRule rule : allRules) {
            boolean fire = false;
            switch (rule.getConditionType()) {
                case "peak_usage_high":
                    fire = peakPct > 35 && hasAC && eveningPeakUnits > rule.getThresholdValue();
                    break;
                case "ac_hours_high":
                    fire = hasAC && acDailyHours > rule.getThresholdValue();
                    break;
                case "geyser_peak":
                    fire = hasGeyser && peakPct > 20;
                    break;
                case "washing_peak":
                    fire = hasWasher && eveningPeakUnits > 1.0;
                    break;
                case "fridge_old":
                    fire = hasOldFridge;
                    break;
                case "units_above_300":
                    fire = currentUnits > rule.getThresholdValue();
                    break;
                case "non_led_detected":
                    fire = true; // always suggest (safe default)
                    break;
                case "fan_ac_combined":
                    fire = hasAC && acDailyHours > rule.getThresholdValue();
                    break;
                case "standby_detected":
                    fire = true;
                    break;
                case "bill_above_2000":
                    // fired from billing module - always show if units high
                    fire = currentUnits > 250;
                    break;
                default:
                    fire = false;
            }
            if (fire) triggered.add(rule);
        }

        return triggered;
    }

    /**
     * Compute energy saving score (0-100) for a user.
     * Higher is better.
     */
    public double computeEnergyScore(int userId) {
        double score = 100.0;

        double currentUnits = usageDAO.getCurrentMonthUnits(userId);
        double peakUnits    = usageDAO.getPeakHourUnits(userId);
        double peakPct      = currentUnits > 0 ? (peakUnits / currentUnits) * 100 : 0;

        // Deduct for high total usage
        if (currentUnits > 400) score -= 25;
        else if (currentUnits > 300) score -= 15;
        else if (currentUnits > 200) score -= 8;

        // Deduct for heavy peak-hour usage
        if (peakPct > 50) score -= 20;
        else if (peakPct > 35) score -= 12;
        else if (peakPct > 20) score -= 5;

        // Check appliance age
        List<Appliance> appliances = applDAO.getAppliancesByUser(userId);
        for (Appliance a : appliances) {
            if (a.getAgeYears() > 8) score -= 3;  // old appliances penalty
        }

        // Reward for logging (engaged users)
        int daysLogged = usageDAO.getDaysLoggedThisMonth(userId);
        if (daysLogged >= 20) score += 5;
        else if (daysLogged >= 10) score += 2;

        return Math.max(0, Math.min(100, Math.round(score * 10.0) / 10.0));
    }
}
