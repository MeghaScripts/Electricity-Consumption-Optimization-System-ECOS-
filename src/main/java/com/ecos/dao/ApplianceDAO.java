package com.ecos.dao;

import com.ecos.model.Appliance;
import com.ecos.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ApplianceDAO {

    /** Add a new appliance */
    public boolean addAppliance(Appliance a) {
        String sql = "INSERT INTO appliances (user_id, name, category, wattage, room, brand, purchase_year) VALUES (?,?,?,?,?,?,?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, a.getUserId());
            ps.setString(2, a.getName());
            ps.setString(3, a.getCategory());
            ps.setDouble(4, a.getWattage());
            ps.setString(5, a.getRoom());
            ps.setString(6, a.getBrand());
            ps.setInt(7, a.getPurchaseYear());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    /** Get all active appliances for a user */
    public List<Appliance> getAppliancesByUser(int userId) {
        List<Appliance> list = new ArrayList<>();
        String sql = "SELECT a.*, " +
                     "COALESCE(SUM(eu.units_consumed),0) AS monthly_units, " +
                     "COALESCE(SUM(eu.cost_estimate),0)  AS monthly_cost, " +
                     "COALESCE(SUM(eu.hours_used),0)     AS total_hours " +
                     "FROM appliances a " +
                     "LEFT JOIN energy_usage eu ON a.appliance_id = eu.appliance_id " +
                     "  AND DATE_FORMAT(eu.usage_date,'%Y-%m') = DATE_FORMAT(NOW(),'%Y-%m') " +
                     "WHERE a.user_id = ? AND a.is_active = TRUE " +
                     "GROUP BY a.appliance_id ORDER BY a.category, a.name";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    /** Get a single appliance by ID */
    public Appliance getById(int applianceId) {
        String sql = "SELECT * FROM appliances WHERE appliance_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, applianceId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapRow(rs);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    /** Delete (soft-delete) an appliance */
    public boolean deleteAppliance(int applianceId, int userId) {
        String sql = "UPDATE appliances SET is_active = FALSE WHERE appliance_id = ? AND user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, applianceId);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    /** Total appliance count for a user */
    public int countByUser(int userId) {
        String sql = "SELECT COUNT(*) FROM appliances WHERE user_id = ? AND is_active = TRUE";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    /** Total appliances across all users (admin) */
    public int countAll() {
        String sql = "SELECT COUNT(*) FROM appliances WHERE is_active = TRUE";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    private Appliance mapRow(ResultSet rs) throws SQLException {
        Appliance a = new Appliance();
        a.setApplianceId(rs.getInt("appliance_id"));
        a.setUserId(rs.getInt("user_id"));
        a.setName(rs.getString("name"));
        a.setCategory(rs.getString("category"));
        a.setWattage(rs.getDouble("wattage"));
        a.setRoom(rs.getString("room"));
        a.setBrand(rs.getString("brand"));
        a.setPurchaseYear(rs.getInt("purchase_year"));
        a.setActive(rs.getBoolean("is_active"));
        // Optional joined columns (won't throw if not in SELECT)
        try { a.setMonthlyUnits(rs.getDouble("monthly_units")); } catch (SQLException ignored) {}
        try { a.setMonthlyCost(rs.getDouble("monthly_cost"));  } catch (SQLException ignored) {}
        try { a.setTotalHours(rs.getDouble("total_hours"));    } catch (SQLException ignored) {}
        return a;
    }
}
