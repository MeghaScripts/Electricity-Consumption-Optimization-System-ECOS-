package com.ecos.model;

import java.sql.Timestamp;

public class User {
    private int userId;
    private String fullName;
    private String email;
    private String passwordHash;
    private String phone;
    private String address;
    private String city;
    private String role;
    private double energyScore;
    private Timestamp createdAt;
    private Timestamp lastLogin;
    private boolean isActive;

    public User() {}

    public User(int userId, String fullName, String email, String role, double energyScore) {
        this.userId = userId;
        this.fullName = fullName;
        this.email = email;
        this.role = role;
        this.energyScore = energyScore;
    }

    // ── Getters & Setters ────────────────────────────────────────────
    public int getUserId()                  { return userId; }
    public void setUserId(int v)            { this.userId = v; }

    public String getFullName()             { return fullName; }
    public void setFullName(String v)       { this.fullName = v; }

    public String getEmail()                { return email; }
    public void setEmail(String v)          { this.email = v; }

    public String getPasswordHash()         { return passwordHash; }
    public void setPasswordHash(String v)   { this.passwordHash = v; }

    public String getPhone()                { return phone; }
    public void setPhone(String v)          { this.phone = v; }

    public String getAddress()              { return address; }
    public void setAddress(String v)        { this.address = v; }

    public String getCity()                 { return city; }
    public void setCity(String v)           { this.city = v; }

    public String getRole()                 { return role; }
    public void setRole(String v)           { this.role = v; }

    public double getEnergyScore()          { return energyScore; }
    public void setEnergyScore(double v)    { this.energyScore = v; }

    public Timestamp getCreatedAt()         { return createdAt; }
    public void setCreatedAt(Timestamp v)   { this.createdAt = v; }

    public Timestamp getLastLogin()         { return lastLogin; }
    public void setLastLogin(Timestamp v)   { this.lastLogin = v; }

    public boolean isActive()               { return isActive; }
    public void setActive(boolean v)        { this.isActive = v; }

    public boolean isAdmin()                { return "admin".equals(this.role); }

    /** Energy score label */
    public String getScoreLabel() {
        if (energyScore >= 85) return "Excellent";
        if (energyScore >= 70) return "Good";
        if (energyScore >= 50) return "Average";
        return "Needs Improvement";
    }

    /** CSS color class for score badge */
    public String getScoreColor() {
        if (energyScore >= 85) return "score-green";
        if (energyScore >= 70) return "score-blue";
        if (energyScore >= 50) return "score-yellow";
        return "score-red";
    }
}
