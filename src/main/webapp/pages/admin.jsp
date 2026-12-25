<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.ecos.model.*,java.util.*" %>
<%  if (session.getAttribute("user") == null) { response.sendRedirect(request.getContextPath() + "/login"); return; }
    User admin = (User) session.getAttribute("user");
    if (!"admin".equals(admin.getRole())) { response.sendRedirect(request.getContextPath() + "/dashboard"); return; }
    List<User>    allUsers   = (List<User>)    request.getAttribute("allUsers");
    List<Billing> allBilling = (List<Billing>) request.getAttribute("allBilling");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
    <title>ECOS — Admin Panel</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
</head>
<body>
<div class="app-wrapper">
    <%@ include file="navbar.jsp" %>
    <div class="main-content">
        <div class="topbar">
            <div class="topbar-title"><span>🛡️</span> Admin Control Panel</div>
            <div class="topbar-right">
                <span class="badge badge-red">ADMIN ACCESS</span>
                <div class="topbar-time" id="clock">--:--:--</div>
            </div>
        </div>
        <div class="page-content">
            <div class="page-title">System Administration</div>
            <div class="page-subtitle">Monitor all users, track system-wide energy consumption, and manage the platform.</div>

            <% if (request.getAttribute("success") != null) { %><div class="alert alert-success">✅ <%= request.getAttribute("success") %></div><% } %>

            <!-- System Stats -->
            <div class="stats-grid" style="grid-template-columns:repeat(4,1fr);margin-bottom:24px;">
                <div class="stat-card accent-blue">
                    <span class="stat-icon">👥</span><div class="stat-label">Total Users</div>
                    <div class="stat-value"><%= request.getAttribute("totalUsers") %></div>
                    <div class="stat-change text-accent">Registered users</div>
                </div>
                <div class="stat-card accent-purple">
                    <span class="stat-icon">🔌</span><div class="stat-label">Total Appliances</div>
                    <div class="stat-value"><%= request.getAttribute("totalAppl") %></div>
                    <div class="stat-change text-muted">Across all users</div>
                </div>
                <div class="stat-card accent-green">
                    <span class="stat-icon">⚡</span><div class="stat-label">System Units (Month)</div>
                    <div class="stat-value"><%= request.getAttribute("totalUnits") %><span class="stat-unit">kWh</span></div>
                    <div class="stat-change text-green">Total consumption</div>
                </div>
                <div class="stat-card accent-warn">
                    <span class="stat-icon">💰</span><div class="stat-label">Predicted Revenue</div>
                    <div class="stat-value">₹<%= request.getAttribute("totalRevenue") %></div>
                    <div class="stat-change text-warn">This month</div>
                </div>
            </div>

            <!-- Charts -->
            <div class="grid-2" style="margin-bottom:20px;">
                <div class="card">
                    <div class="card-header"><div class="card-title">🏆 User Energy Scores</div></div>
                    <div class="card-body"><div class="chart-container"><canvas id="scoreChart"></canvas></div></div>
                </div>
                <div class="card">
                    <div class="card-header"><div class="card-title">📊 Score Distribution</div></div>
                    <div class="card-body">
                        <% int excellent=0,good=0,avg=0,poor=0;
                           if(allUsers!=null) for(User u:allUsers){ if("admin".equals(u.getRole())) continue;
                               if(u.getEnergyScore()>=85) excellent++;
                               else if(u.getEnergyScore()>=70) good++;
                               else if(u.getEnergyScore()>=50) avg++;
                               else poor++;
                           }
                        %>
                        <div class="chart-container"><canvas id="distChart"></canvas></div>
                    </div>
                </div>
            </div>

            <!-- All Users Table -->
            <div class="card" style="margin-bottom:20px;">
                <div class="card-header">
                    <div class="card-title">👥 All Users</div>
                    <span class="badge badge-blue"><%= allUsers != null ? allUsers.size() : 0 %> Total</span>
                </div>
                <div class="card-body" style="padding:0;">
                    <table class="ecos-table">
                        <thead><tr><th>ID</th><th>Name</th><th>Email</th><th>City</th><th>Role</th><th>Energy Score</th><th>Status</th><th>Joined</th><th>Action</th></tr></thead>
                        <tbody>
                        <% if (allUsers != null) for (User u : allUsers) { %>
                        <tr>
                            <td class="text-mono text-muted">#<%= u.getUserId() %></td>
                            <td><strong><%= u.getFullName() %></strong></td>
                            <td style="color:var(--text-muted);font-size:12px;"><%= u.getEmail() %></td>
                            <td style="font-size:12px;"><%= u.getCity() != null ? u.getCity() : "—" %></td>
                            <td><span class="badge <%= "admin".equals(u.getRole())?"badge-purple":"badge-blue" %>"><%= u.getRole() %></span></td>
                            <td>
                                <div style="display:flex;align-items:center;gap:8px;">
                                    <div class="progress-bar" style="width:70px;margin:0;">
                                        <div class="progress-fill <%= u.getEnergyScore()>=70?"green":"warn" %>" style="width:<%= u.getEnergyScore() %>%"></div>
                                    </div>
                                    <span class="text-mono" style="font-size:12px;color:var(--accent);"><%= Math.round(u.getEnergyScore()) %></span>
                                </div>
                            </td>
                            <td><span class="badge <%= u.isActive()?"badge-green":"badge-red" %>"><%= u.isActive()?"Active":"Disabled" %></span></td>
                            <td style="font-size:11px;color:var(--text-muted);"><%= u.getCreatedAt()!=null?u.getCreatedAt().toString().substring(0,10):"—" %></td>
                            <td>
                                <% if (!"admin".equals(u.getRole())) { %>
                                <a href="<%= request.getContextPath() %>/admin?action=toggle&uid=<%= u.getUserId() %>"
                                   class="btn btn-sm <%= u.isActive() ? "btn-danger" : "btn-outline" %>"
                                   onclick="return confirm('<%= u.isActive()?"Disable":"Enable" %> <%= u.getFullName() %>?')">
                                    <%= u.isActive() ? "🚫 Disable" : "✅ Enable" %>
                                </a>
                                <% } else { %><span style="font-size:11px;color:var(--text-muted);">Admin</span><% } %>
                            </td>
                        </tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Billing Overview -->
            <div class="card">
                <div class="card-header">
                    <div class="card-title">💰 System Billing Overview</div>
                    <span class="badge badge-orange"><%= allBilling != null ? allBilling.size() : 0 %> Records</span>
                </div>
                <div class="card-body" style="padding:0;">
                    <table class="ecos-table">
                        <thead><tr><th>User</th><th>Month</th><th>Units</th><th>Predicted Bill</th><th>Actual Bill</th><th>Status</th></tr></thead>
                        <tbody>
                        <% if (allBilling != null) for (Billing b : allBilling) { %>
                        <tr>
                            <td><strong><%= b.getUserName() != null ? b.getUserName() : "User #"+b.getUserId() %></strong></td>
                            <td class="text-mono"><%= b.getBillingMonth() %></td>
                            <td class="text-mono"><%= String.format("%.2f",b.getTotalUnits()) %> kWh</td>
                            <td class="text-mono text-accent">₹<%= String.format("%.2f",b.getPredictedBill()) %></td>
                            <td class="text-mono text-green"><%= b.getActualBill()>0?"₹"+String.format("%.2f",b.getActualBill()):"—" %></td>
                            <td><span class="badge <%= b.getStatusClass() %>"><%= b.getStatus() %></span></td>
                        </tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>
<script>
function updateClock(){document.getElementById('clock').textContent=new Date().toLocaleTimeString('en-IN');}
setInterval(updateClock,1000);updateClock();
Chart.defaults.color='#64748b';Chart.defaults.borderColor='#1e3a5f';
new Chart(document.getElementById('scoreChart'),{
    type:'bar',
    data:{ labels:<%= request.getAttribute("userNames") %>,
        datasets:[{label:'Energy Score',data:<%= request.getAttribute("userScores") %>,
            backgroundColor:'rgba(0,212,255,.6)',borderColor:'rgba(0,212,255,1)',borderWidth:2,borderRadius:6}]},
    options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{display:false}},
        scales:{y:{min:0,max:100,grid:{color:'#1e3a5f55'}},x:{grid:{display:false}}}}
});
new Chart(document.getElementById('distChart'),{
    type:'doughnut',
    data:{labels:['Excellent (85+)','Good (70-85)','Average (50-70)','Poor (<50)'],
        datasets:[{data:[<%= excellent %>,<%= good %>,<%= avg %>,<%= poor %>],
            backgroundColor:['rgba(16,185,129,.7)','rgba(0,212,255,.7)','rgba(245,158,11,.7)','rgba(239,68,68,.7)'],
            borderColor:'#111827',borderWidth:3}]},
    options:{responsive:true,maintainAspectRatio:false,cutout:'60%',
        plugins:{legend:{position:'right',labels:{color:'#94a3b8',boxWidth:12,padding:12}}}}
});
</script>
</body>
</html>
