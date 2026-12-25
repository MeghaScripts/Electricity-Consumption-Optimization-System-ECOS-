package com.ecos.dao;

import com.ecos.model.OptimizationRule;
import com.ecos.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class OptimizationDAO {

    public List<OptimizationRule> getAllActiveRules() {
        List<OptimizationRule> list = new ArrayList<>();
        String sql = "SELECT * FROM optimization_rules WHERE is_active = TRUE ORDER BY FIELD(priority,'high','medium','low')";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<OptimizationRule> getRulesByCategory(String category) {
        List<OptimizationRule> list = new ArrayList<>();
        String sql = "SELECT * FROM optimization_rules WHERE rule_category = ? AND is_active = TRUE";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, category);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    private OptimizationRule mapRow(ResultSet rs) throws SQLException {
        OptimizationRule r = new OptimizationRule();
        r.setRuleId(rs.getInt("rule_id"));
        r.setRuleName(rs.getString("rule_name"));
        r.setRuleCategory(rs.getString("rule_category"));
        r.setConditionType(rs.getString("condition_type"));
        r.setThresholdValue(rs.getDouble("threshold_value"));
        r.setSuggestion(rs.getString("suggestion"));
        r.setSavingEstimate(rs.getString("saving_estimate"));
        r.setIcon(rs.getString("icon"));
        r.setPriority(rs.getString("priority"));
        r.setActive(rs.getBoolean("is_active"));
        return r;
    }
}
