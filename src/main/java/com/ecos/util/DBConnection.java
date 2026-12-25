package com.ecos.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * DBConnection - Central database connection manager for ECOS
 * Uses JDBC to connect to MySQL
 */
public class DBConnection {

    // ── Change these to match your MySQL setup ──────────────────────────
    private static final String URL      = "jdbc:mysql://localhost:3306/ecos_db?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
    private static final String USER     = "root";
    private static final String PASSWORD = "root";           // ← change if needed
    // ────────────────────────────────────────────────────────────────────

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            System.err.println("[ECOS] MySQL Driver not found: " + e.getMessage());
            throw new RuntimeException("MySQL JDBC Driver not found.", e);
        }
    }

    /** Returns a new live connection. Caller must close it. */
    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }

    /** Silently closes a connection without throwing. */
    public static void close(Connection conn) {
        if (conn != null) {
            try { conn.close(); } catch (SQLException ignored) {}
        }
    }
}
