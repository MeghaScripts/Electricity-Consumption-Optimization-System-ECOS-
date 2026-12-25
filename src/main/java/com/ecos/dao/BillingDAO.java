package com.ecos.dao;

import com.ecos.model.Billing;
import com.ecos.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BillingDAO {

    /** Upsert predicted bill for current month */
    public boolean savePrediction(int userId, double totalUnits, double predictedUnits, double predictedBill, double taxes) {
        String month = new java.text.SimpleDateFormat("yyyy-MM").format(new java.util.Date());
        String sql = "INSERT INTO billing (user_id, billing_month, total_units, predicted_units, predicted_bill, taxes, status) " +
                     "VALUES (?,?,?,?,?,?,'predicted') " +
                     "ON DUPLICATE KEY UPDATE total_units=VALUES(total_units), predicted_units=VALUES(predicted_units), " +
                     "predicted_bill=VALUES(predicted_bill), taxes=VALUES(taxes)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, month);
            ps.setDouble(3, totalUnits);
            ps.setDouble(4, predictedUnits);
            ps.setDouble(5, predictedBill);
            ps.setDouble(6, taxes);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    /** Get billing history for a user */
    public List<Billing> getBillingHistory(int userId) {
        List<Billing> list = new ArrayList<>();
        String sql = "SELECT * FROM billing WHERE user_id = ? ORDER BY billing_month DESC";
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

    /** Get current month bill */
    public Billing getCurrentMonthBill(int userId) {
        String month = new java.text.SimpleDateFormat("yyyy-MM").format(new java.util.Date());
        String sql = "SELECT * FROM billing WHERE user_id = ? AND billing_month = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, month);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapRow(rs);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    /** Get last month units for trend calculation */
    public double getLastMonthUnits(int userId) {
        java.util.Calendar cal = java.util.Calendar.getInstance();
        cal.add(java.util.Calendar.MONTH, -1);
        String lastMonth = new java.text.SimpleDateFormat("yyyy-MM").format(cal.getTime());
        String sql = "SELECT total_units FROM billing WHERE user_id = ? AND billing_month = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, lastMonth);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getDouble(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    /** Admin: all billing records */
    public List<Billing> getAllBilling() {
        List<Billing> list = new ArrayList<>();
        String sql = "SELECT b.*, u.full_name FROM billing b JOIN users u ON b.user_id = u.user_id ORDER BY b.billing_month DESC, b.user_id";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) {
                Billing b = mapRow(rs);
                b.setUserName(rs.getString("full_name"));
                list.add(b);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    /** Total predicted bill amount this month across all users */
    public double getTotalPredictedRevenue() {
        String month = new java.text.SimpleDateFormat("yyyy-MM").format(new java.util.Date());
        String sql = "SELECT COALESCE(SUM(predicted_bill),0) FROM billing WHERE billing_month = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, month);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getDouble(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    private Billing mapRow(ResultSet rs) throws SQLException {
        Billing b = new Billing();
        b.setBillId(rs.getInt("bill_id"));
        b.setUserId(rs.getInt("user_id"));
        b.setBillingMonth(rs.getString("billing_month"));
        b.setTotalUnits(rs.getDouble("total_units"));
        b.setPredictedUnits(rs.getDouble("predicted_units"));
        b.setActualBill(rs.getDouble("actual_bill"));
        b.setPredictedBill(rs.getDouble("predicted_bill"));
        b.setFixedCharges(rs.getDouble("fixed_charges"));
        b.setTaxes(rs.getDouble("taxes"));
        b.setStatus(rs.getString("status"));
        b.setGeneratedAt(rs.getTimestamp("generated_at"));
        return b;
    }
}
