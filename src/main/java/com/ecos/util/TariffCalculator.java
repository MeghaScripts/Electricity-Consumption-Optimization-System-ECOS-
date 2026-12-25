package com.ecos.util;

/**
 * TariffCalculator
 * Implements Indian electricity slab-based tariff system (BESCOM/MSEB style).
 * This is the "ML-like" bill prediction logic.
 */
public class TariffCalculator {

    // ── Tariff slabs (₹ per unit) ─────────────────────────────────────
    private static final double SLAB1_RATE  = 3.15;   // 0 – 100 units
    private static final double SLAB2_RATE  = 5.25;   // 101 – 200 units
    private static final double SLAB3_RATE  = 6.60;   // 201 – 300 units
    private static final double SLAB4_RATE  = 7.65;   // 301 – 500 units
    private static final double SLAB5_RATE  = 8.10;   // 500+ units

    private static final double FIXED_CHARGE = 50.00;  // Fixed monthly charge
    private static final double TAX_RATE     = 0.10;   // 10% tax

    /** Calculate bill amount from total kWh units */
    public static double calculateBill(double units) {
        double bill = 0;

        if (units <= 0)   return FIXED_CHARGE;
        if (units <= 100) {
            bill = units * SLAB1_RATE;
        } else if (units <= 200) {
            bill = (100 * SLAB1_RATE) + ((units - 100) * SLAB2_RATE);
        } else if (units <= 300) {
            bill = (100 * SLAB1_RATE) + (100 * SLAB2_RATE) + ((units - 200) * SLAB3_RATE);
        } else if (units <= 500) {
            bill = (100 * SLAB1_RATE) + (100 * SLAB2_RATE) + (100 * SLAB3_RATE) + ((units - 300) * SLAB4_RATE);
        } else {
            bill = (100 * SLAB1_RATE) + (100 * SLAB2_RATE) + (100 * SLAB3_RATE) + (200 * SLAB4_RATE) + ((units - 500) * SLAB5_RATE);
        }

        double tax = bill * TAX_RATE;
        return round2(bill + tax + FIXED_CHARGE);
    }

    /**
     * Predict monthly units from partial month data.
     * Uses moving-average style projection.
     *
     * @param unitsUsedSoFar  kWh consumed this month so far
     * @param daysElapsed     how many days have passed this month
     * @param prevMonthUnits  units consumed last month (for trend factor)
     * @return predicted total units for the full month
     */
    public static double predictMonthlyUnits(double unitsUsedSoFar, int daysElapsed, double prevMonthUnits) {
        int daysInMonth = 30;
        if (daysElapsed <= 0) daysElapsed = 1;

        double dailyAvg = unitsUsedSoFar / daysElapsed;
        double linearProjection = dailyAvg * daysInMonth;

        // Blend with previous month for better accuracy (weighted average)
        double trendFactor = (prevMonthUnits > 0) ? (prevMonthUnits / daysInMonth) : dailyAvg;
        double blendedDaily = (dailyAvg * 0.7) + (trendFactor * 0.3);

        return round2(blendedDaily * daysInMonth);
    }

    /** Cost for a single appliance session */
    public static double sessionCost(double wattage, double hours) {
        double units = (wattage * hours) / 1000.0;
        // Use mid-slab rate for simplicity
        return round2(units * SLAB3_RATE);
    }

    /** Units consumed from wattage + hours */
    public static double toUnits(double wattage, double hours) {
        return round2((wattage * hours) / 1000.0);
    }

    /** Returns which tariff slab label a unit count falls in */
    public static String getSlabLabel(double units) {
        if (units <= 100)  return "Slab 1 (₹3.15/unit)";
        if (units <= 200)  return "Slab 2 (₹5.25/unit)";
        if (units <= 300)  return "Slab 3 (₹6.60/unit)";
        if (units <= 500)  return "Slab 4 (₹7.65/unit)";
        return "Slab 5 (₹8.10/unit)";
    }

    /** Percentage into the current slab */
    public static int slabProgress(double units) {
        if (units <= 100) return (int)((units / 100.0) * 100);
        if (units <= 200) return (int)(((units - 100) / 100.0) * 100);
        if (units <= 300) return (int)(((units - 200) / 100.0) * 100);
        if (units <= 500) return (int)(((units - 300) / 200.0) * 100);
        return 100;
    }

    private static double round2(double val) {
        return Math.round(val * 100.0) / 100.0;
    }

    public static double getFixedCharge() { return FIXED_CHARGE; }
    public static double getTaxRate()     { return TAX_RATE; }
}
