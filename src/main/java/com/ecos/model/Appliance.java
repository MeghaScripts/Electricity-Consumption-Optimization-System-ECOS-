package com.ecos.model;

import java.sql.Timestamp;

public class Appliance {
    private int applianceId;
    private int userId;
    private String name;
    private String category;
    private double wattage;
    private String room;
    private String brand;
    private int purchaseYear;
    private boolean isActive;
    private Timestamp createdAt;

    // Extra fields for display (joined from usage)
    private double monthlyUnits;
    private double monthlyCost;
    private double totalHours;

    public Appliance() {}

    // ── Getters & Setters ────────────────────────────────────────────
    public int getApplianceId()              { return applianceId; }
    public void setApplianceId(int v)        { this.applianceId = v; }

    public int getUserId()                   { return userId; }
    public void setUserId(int v)             { this.userId = v; }

    public String getName()                  { return name; }
    public void setName(String v)            { this.name = v; }

    public String getCategory()              { return category; }
    public void setCategory(String v)        { this.category = v; }

    public double getWattage()               { return wattage; }
    public void setWattage(double v)         { this.wattage = v; }

    public String getRoom()                  { return room; }
    public void setRoom(String v)            { this.room = v; }

    public String getBrand()                 { return brand; }
    public void setBrand(String v)           { this.brand = v; }

    public int getPurchaseYear()             { return purchaseYear; }
    public void setPurchaseYear(int v)       { this.purchaseYear = v; }

    public boolean isActive()               { return isActive; }
    public void setActive(boolean v)        { this.isActive = v; }

    public Timestamp getCreatedAt()          { return createdAt; }
    public void setCreatedAt(Timestamp v)    { this.createdAt = v; }

    public double getMonthlyUnits()          { return monthlyUnits; }
    public void setMonthlyUnits(double v)    { this.monthlyUnits = v; }

    public double getMonthlyCost()           { return monthlyCost; }
    public void setMonthlyCost(double v)     { this.monthlyCost = v; }

    public double getTotalHours()            { return totalHours; }
    public void setTotalHours(double v)      { this.totalHours = v; }

    /** Returns emoji icon for category */
    public String getCategoryIcon() {
        switch (category == null ? "" : category) {
            case "cooling":        return "❄️";
            case "heating":        return "🔥";
            case "lighting":       return "💡";
            case "kitchen":        return "🍳";
            case "entertainment":  return "📺";
            case "laundry":        return "🫧";
            default:               return "⚡";
        }
    }

    /** Age of appliance */
    public int getAgeYears() {
        if (purchaseYear <= 0) return 0;
        return java.time.Year.now().getValue() - purchaseYear;
    }

    /** Daily estimated cost at 8 hrs/day usage */
    public double getDailyEstimate() {
        return Math.round(((wattage * 8.0) / 1000.0) * 6.60 * 100.0) / 100.0;
    }
}
