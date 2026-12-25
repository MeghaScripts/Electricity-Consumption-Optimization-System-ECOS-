package com.ecos.model;

import java.sql.Timestamp;

public class Billing {
    private int billId;
    private int userId;
    private String billingMonth;
    private double totalUnits;
    private double predictedUnits;
    private double actualBill;
    private double predictedBill;
    private double fixedCharges;
    private double taxes;
    private String status;
    private Timestamp generatedAt;

    // For display
    private String userName;

    public Billing() {}

    // ── Getters & Setters ────────────────────────────────────────────
    public int getBillId()                   { return billId; }
    public void setBillId(int v)             { this.billId = v; }

    public int getUserId()                   { return userId; }
    public void setUserId(int v)             { this.userId = v; }

    public String getBillingMonth()          { return billingMonth; }
    public void setBillingMonth(String v)    { this.billingMonth = v; }

    public double getTotalUnits()            { return totalUnits; }
    public void setTotalUnits(double v)      { this.totalUnits = v; }

    public double getPredictedUnits()        { return predictedUnits; }
    public void setPredictedUnits(double v)  { this.predictedUnits = v; }

    public double getActualBill()            { return actualBill; }
    public void setActualBill(double v)      { this.actualBill = v; }

    public double getPredictedBill()         { return predictedBill; }
    public void setPredictedBill(double v)   { this.predictedBill = v; }

    public double getFixedCharges()          { return fixedCharges; }
    public void setFixedCharges(double v)    { this.fixedCharges = v; }

    public double getTaxes()                 { return taxes; }
    public void setTaxes(double v)           { this.taxes = v; }

    public String getStatus()                { return status; }
    public void setStatus(String v)          { this.status = v; }

    public Timestamp getGeneratedAt()        { return generatedAt; }
    public void setGeneratedAt(Timestamp v)  { this.generatedAt = v; }

    public String getUserName()              { return userName; }
    public void setUserName(String v)        { this.userName = v; }

    /** Returns the best available bill amount */
    public double getDisplayBill() {
        return actualBill > 0 ? actualBill : predictedBill;
    }

    /** CSS class for status badge */
    public String getStatusClass() {
        switch (status == null ? "" : status) {
            case "paid":      return "badge-green";
            case "actual":    return "badge-blue";
            case "predicted": return "badge-orange";
            default:          return "badge-gray";
        }
    }
}
