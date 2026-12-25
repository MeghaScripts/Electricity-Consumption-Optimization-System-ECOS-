package com.ecos.model;

public class OptimizationRule {
    private int ruleId;
    private String ruleName;
    private String ruleCategory;
    private String conditionType;
    private double thresholdValue;
    private String suggestion;
    private String savingEstimate;
    private String icon;
    private String priority;
    private boolean isActive;

    public OptimizationRule() {}

    // ── Getters & Setters ────────────────────────────────────────────
    public int getRuleId()                   { return ruleId; }
    public void setRuleId(int v)             { this.ruleId = v; }

    public String getRuleName()              { return ruleName; }
    public void setRuleName(String v)        { this.ruleName = v; }

    public String getRuleCategory()          { return ruleCategory; }
    public void setRuleCategory(String v)    { this.ruleCategory = v; }

    public String getConditionType()         { return conditionType; }
    public void setConditionType(String v)   { this.conditionType = v; }

    public double getThresholdValue()        { return thresholdValue; }
    public void setThresholdValue(double v)  { this.thresholdValue = v; }

    public String getSuggestion()            { return suggestion; }
    public void setSuggestion(String v)      { this.suggestion = v; }

    public String getSavingEstimate()        { return savingEstimate; }
    public void setSavingEstimate(String v)  { this.savingEstimate = v; }

    public String getIcon()                  { return icon; }
    public void setIcon(String v)            { this.icon = v; }

    public String getPriority()              { return priority; }
    public void setPriority(String v)        { this.priority = v; }

    public boolean isActive()               { return isActive; }
    public void setActive(boolean v)        { this.isActive = v; }

    public String getPriorityClass() {
        switch (priority == null ? "" : priority) {
            case "high":   return "priority-high";
            case "medium": return "priority-medium";
            case "low":    return "priority-low";
            default:       return "";
        }
    }
}
