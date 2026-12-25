package com.ecos.model;

import java.sql.Date;
import java.sql.Time;
import java.sql.Timestamp;

public class EnergyUsage {
    private int usageId;
    private int applianceId;
    private int userId;
    private Date usageDate;
    private Time startTime;
    private Time endTime;
    private double hoursUsed;
    private double unitsConsumed;
    private double costEstimate;
    private boolean isPeakHour;
    private Timestamp loggedAt;

    // For display (joined fields)
    private String applianceName;
    private String category;
    private double wattage;

    public EnergyUsage() {}

    // ── Getters & Setters ────────────────────────────────────────────
    public int getUsageId()                  { return usageId; }
    public void setUsageId(int v)            { this.usageId = v; }

    public int getApplianceId()              { return applianceId; }
    public void setApplianceId(int v)        { this.applianceId = v; }

    public int getUserId()                   { return userId; }
    public void setUserId(int v)             { this.userId = v; }

    public Date getUsageDate()               { return usageDate; }
    public void setUsageDate(Date v)         { this.usageDate = v; }

    public Time getStartTime()               { return startTime; }
    public void setStartTime(Time v)         { this.startTime = v; }

    public Time getEndTime()                 { return endTime; }
    public void setEndTime(Time v)           { this.endTime = v; }

    public double getHoursUsed()             { return hoursUsed; }
    public void setHoursUsed(double v)       { this.hoursUsed = v; }

    public double getUnitsConsumed()         { return unitsConsumed; }
    public void setUnitsConsumed(double v)   { this.unitsConsumed = v; }

    public double getCostEstimate()          { return costEstimate; }
    public void setCostEstimate(double v)    { this.costEstimate = v; }

    public boolean isPeakHour()             { return isPeakHour; }
    public void setPeakHour(boolean v)      { this.isPeakHour = v; }

    public Timestamp getLoggedAt()           { return loggedAt; }
    public void setLoggedAt(Timestamp v)     { this.loggedAt = v; }

    public String getApplianceName()         { return applianceName; }
    public void setApplianceName(String v)   { this.applianceName = v; }

    public String getCategory()              { return category; }
    public void setCategory(String v)        { this.category = v; }

    public double getWattage()               { return wattage; }
    public void setWattage(double v)         { this.wattage = v; }
}
