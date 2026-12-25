<%@ page import="com.ecos.model.User" %>
<%
    User navUser = (User) session.getAttribute("user");
    String navRole = (navUser != null) ? navUser.getRole() : "user";
    String currentURI = request.getRequestURI();
    String ctx = request.getContextPath();
    String initials = "";
    if (navUser != null) {
        String[] parts = navUser.getFullName().split(" ");
        for (String p : parts) if (!p.isEmpty()) initials += p.charAt(0);
        if (initials.length() > 2) initials = initials.substring(0, 2);
    }
%>
<div class="sidebar">
    <div class="sidebar-logo">
        <div class="logo-icon">⚡</div>
        <div>
            <div class="logo-text">ECOS</div>
            <span class="logo-sub">Energy Optimizer</span>
        </div>
    </div>
    <nav class="sidebar-nav">
        <div class="nav-section-label">Main</div>
        <a href="<%= ctx %>/dashboard" class="nav-item <%= currentURI.contains("dashboard") ? "active" : "" %>">
            <span class="nav-icon">🏠</span> Dashboard
        </a>
        <a href="<%= ctx %>/appliances" class="nav-item <%= currentURI.contains("appliances") ? "active" : "" %>">
            <span class="nav-icon">🔌</span> Appliances
        </a>
        <a href="<%= ctx %>/usage" class="nav-item <%= currentURI.contains("usage") ? "active" : "" %>">
            <span class="nav-icon">📊</span> Log Usage
        </a>
        <div class="nav-section-label">Analytics</div>
        <a href="<%= ctx %>/billing" class="nav-item <%= currentURI.contains("billing") ? "active" : "" %>">
            <span class="nav-icon">💰</span> Bill Prediction
        </a>
        <a href="<%= ctx %>/optimize" class="nav-item <%= currentURI.contains("optimize") ? "active" : "" %>">
            <span class="nav-icon">🧠</span> Optimization
        </a>
        <a href="<%= ctx %>/report" class="nav-item <%= currentURI.contains("report") ? "active" : "" %>">
            <span class="nav-icon">📈</span> Reports
        </a>
        <% if ("admin".equals(navRole)) { %>
        <div class="nav-section-label">Admin</div>
        <a href="<%= ctx %>/admin" class="nav-item <%= currentURI.contains("admin") ? "active" : "" %>">
            <span class="nav-icon">🛡️</span> Admin Panel
        </a>
        <% } %>
        <div class="nav-section-label">Account</div>
        <a href="<%= ctx %>/logout" class="nav-item">
            <span class="nav-icon">🚪</span> Logout
        </a>
    </nav>
    <div class="sidebar-footer">
        <div class="user-chip">
            <div class="avatar"><%= initials.toUpperCase() %></div>
            <div class="user-info">
                <div class="user-name"><%= navUser != null ? navUser.getFullName() : "Guest" %></div>
                <div class="user-role"><%= navRole %></div>
            </div>
        </div>
    </div>
</div>
