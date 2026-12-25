package com.ecos.dao;

import com.ecos.model.EnergyUsage;
import com.ecos.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class EnergyUsageDAO {

    /** Log a new usage entry */
    public boolean logUsage(EnergyUsage u) {
        String sql = "INSERT INTO energy_usage " +
                     "(appliance_id, user_id, usage_date, start_time, end_time, hours_used, units_consumed, cost_estimate, is_peak_hour) " +
                     "VALUES (?,?,?,?,?,?,?,?,?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, u.getApplianceId());
            ps.setInt(2, u.getUserId());
            ps.setDate(3, u.getUsageDate());
            ps.setTime(4, u.getStartTime());
            ps.setTime(5, u.getEndTime());
            ps.setDouble(6, u.getHoursUsed());
            ps.setDouble(7, u.getUnitsConsumed());
            ps.setDouble(8, u.getCostEstimate());
            ps.setBoolean(9, u.isPeakHour());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    /** Get recent logs for a user (last N records) */
    public List<EnergyUsage> getRecentByUser(int userId, int limit) {
        List<EnergyUsage> list = new ArrayList<>();
        String sql = "SELECT eu.*, a.name AS appliance_name, a.category, a.wattage " +
                     "FROM energy_usage eu JOIN appliances a ON eu.appliance_id = a.appliance_id " +
                     "WHERE eu.user_id = ? ORDER BY eu.usage_date DESC, eu.logged_at DESC LIMIT ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, limit);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    /** Get monthly usage summary for a user: {month -> total units} for last 6 months */
    public Map<String, Double> getMonthlyUnits(int userId) {
        Map<String, Double> map = new LinkedHashMap<>();
        String sql = "SELECT DATE_FORMAT(usage_date,'%b %Y') AS mon, " +
                     "DATE_FORMAT(usage_date,'%Y-%m') AS mon_key, " +
                     "SUM(units_consumed) AS total " +
                     "FROM energy_usage WHERE user_id = ? " +
                     "AND usage_date >= DATE_SUB(NOW(), INTERVAL 6 MONTH) " +
                     "GROUP BY mon_key ORDER BY mon_key";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) map.put(rs.getString("mon"), rs.getDouble("total"));
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return map;
    }

    /** Units consumed this month */
    public double getCurrentMonthUnits(int userId) {
        String sql = "SELECT COALESCE(SUM(units_consumed),0) FROM energy_usage " +
                     "WHERE user_id = ? AND DATE_FORMAT(usage_date,'%Y-%m') = DATE_FORMAT(NOW(),'%Y-%m')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getDouble(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    /** Peak hour units this month */
    public double getPeakHourUnits(int userId) {
        String sql = "SELECT COALESCE(SUM(units_consumed),0) FROM energy_usage " +
                     "WHERE user_id = ? AND is_peak_hour = TRUE " +
                     "AND DATE_FORMAT(usage_date,'%Y-%m') = DATE_FORMAT(NOW(),'%Y-%m')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getDouble(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    /** Hourly distribution: hour -> total units (for chart) */
    public Map<Integer, Double> getHourlyDistribution(int userId) {
        Map<Integer, Double> map = new LinkedHashMap<>();
        for (int i = 0; i < 24; i++) map.put(i, 0.0);
        String sql = "SELECT HOUR(start_time) AS hr, SUM(units_consumed) AS total " +
                     "FROM energy_usage WHERE user_id = ? " +
                     "AND usage_date >= DATE_SUB(NOW(), INTERVAL 30 DAY) " +
                     "GROUP BY hr ORDER BY hr";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) map.put(rs.getInt("hr"), rs.getDouble("total"));
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return map;
    }

    /** Category breakdown for current month */
    public Map<String, Double> getCategoryBreakdown(int userId) {
        Map<String, Double> map = new LinkedHashMap<>();
        String sql = "SELECT a.category, SUM(eu.units_consumed) AS total " +
                     "FROM energy_usage eu JOIN appliances a ON eu.appliance_id = a.appliance_id " +
                     "WHERE eu.user_id = ? AND DATE_FORMAT(eu.usage_date,'%Y-%m') = DATE_FORMAT(NOW(),'%Y-%m') " +
                     "GROUP BY a.category ORDER BY total DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) map.put(rs.getString("category"), rs.getDouble("total"));
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return map;
    }

    /** Total cost this month */
    public double getCurrentMonthCost(int userId) {
        String sql = "SELECT COALESCE(SUM(cost_estimate),0) FROM energy_usage " +
                     "WHERE user_id = ? AND DATE_FORMAT(usage_date,'%Y-%m') = DATE_FORMAT(NOW(),'%Y-%m')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getDouble(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    /** Count distinct days logged this month */
    public int getDaysLoggedThisMonth(int userId) {
        String sql = "SELECT COUNT(DISTINCT usage_date) FROM energy_usage " +
                     "WHERE user_id = ? AND DATE_FORMAT(usage_date,'%Y-%m') = DATE_FORMAT(NOW(),'%Y-%m')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 1;
    }

    /** Admin: total units across all users this month */
    public double getTotalUnitsAllUsers() {
        String sql = "SELECT COALESCE(SUM(units_consumed),0) FROM energy_usage " +
                     "WHERE DATE_FORMAT(usage_date,'%Y-%m') = DATE_FORMAT(NOW(),'%Y-%m')";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            if (rs.next()) return rs.getDouble(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    private EnergyUsage mapRow(ResultSet rs) throws SQLException {
        EnergyUsage e = new EnergyUsage();
        e.setUsageId(rs.getInt("usage_id"));
        e.setApplianceId(rs.getInt("appliance_id"));
        e.setUserId(rs.getInt("user_id"));
        e.setUsageDate(rs.getDate("usage_date"));
        e.setStartTime(rs.getTime("start_time"));
        e.setEndTime(rs.getTime("end_time"));
        e.setHoursUsed(rs.getDouble("hours_used"));
        e.setUnitsConsumed(rs.getDouble("units_consumed"));
        e.setCostEstimate(rs.getDouble("cost_estimate"));
        e.setPeakHour(rs.getBoolean("is_peak_hour"));
        e.setLoggedAt(rs.getTimestamp("logged_at"));
        try { e.setApplianceName(rs.getString("appliance_name")); } catch (SQLException ignored) {}
        try { e.setCategory(rs.getString("category"));            } catch (SQLException ignored) {}
        try { e.setWattage(rs.getDouble("wattage"));              } catch (SQLException ignored) {}
        return e;
    }
}
