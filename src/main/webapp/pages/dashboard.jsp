<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.ecos.model.*,java.util.*" %>
<%
    if (session.getAttribute("user") == null) { response.sendRedirect(request.getContextPath() + "/login"); return; }
    User user = (User) session.getAttribute("user");
    List<EnergyUsage> recentLogs = (List<EnergyUsage>) request.getAttribute("recentLogs");
    List<OptimizationRule> suggestions = (List<OptimizationRule>) request.getAttribute("suggestions");
    double energyScore = request.getAttribute("energyScore") != null ? (double)request.getAttribute("energyScore") : 75;
    String scoreColor  = (String) request.getAttribute("scoreColor");
    String scoreLabel  = (String) request.getAttribute("scoreLabel");
    int    slabProgress = request.getAttribute("slabProgress") != null ? (int)request.getAttribute("slabProgress") : 0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ECOS — Dashboard</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
</head>
<body>
<div class="app-wrapper">
    <%@ include file="navbar.jsp" %>
    <div class="main-content">
        <div class="topbar">
            <div class="topbar-title"><span>⚡</span> Dashboard</div>
            <div class="topbar-right">
                <span class="live-dot"></span>
                <span style="font-size:12px;color:var(--text-muted);">Live</span>
                <div class="topbar-time" id="clock">--:--:--</div>
                <a href="<%= request.getContextPath() %>/dashboard" class="btn btn-outline btn-sm">🔄 Refresh</a>
            </div>
        </div>
        <div class="page-content">
            <div class="page-title">Welcome back, <%= user.getFullName().split(" ")[0] %>! 👋</div>
            <div class="page-subtitle">Here's your energy consumption overview for this month.</div>

            <!-- ── STAT CARDS ── -->
            <div class="stats-grid">
                <div class="stat-card accent-blue">
                    <span class="stat-icon">⚡</span>
                    <div class="stat-label">Units This Month</div>
                    <div class="stat-value"><%= request.getAttribute("currentUnits") %><span class="stat-unit">kWh</span></div>
                    <div class="stat-change text-accent">📅 Days logged: <%= request.getAttribute("daysLogged") %></div>
                </div>
                <div class="stat-card accent-red">
                    <span class="stat-icon">🔥</span>
                    <div class="stat-label">Peak Hour Units</div>
                    <div class="stat-value"><%= request.getAttribute("peakUnits") %><span class="stat-unit">kWh</span></div>
                    <div class="stat-change text-danger"><%= request.getAttribute("peakPct") %>% of total usage</div>
                </div>
                <div class="stat-card accent-warn">
                    <span class="stat-icon">💰</span>
                    <div class="stat-label">Predicted Bill</div>
                    <div class="stat-value">₹<%= request.getAttribute("predictedBill") %></div>
                    <div class="stat-change text-warn">~<%= request.getAttribute("predictedUnits") %> units predicted</div>
                </div>
                <div class="stat-card accent-green">
                    <span class="stat-icon">🔌</span>
                    <div class="stat-label">Appliances</div>
                    <div class="stat-value"><%= request.getAttribute("appCount") %></div>
                    <div class="stat-change text-green">Active tracked devices</div>
                </div>
            </div>

            <!-- ── ENERGY SCORE + SLAB + CHARTS ── -->
            <div class="grid-2">
                <!-- Left: Score + Slab -->
                <div class="card">
                    <div class="card-header">
                        <div class="card-title">🏆 Energy Saving Score</div>
                        <span class="badge badge-<%= scoreColor != null && scoreColor.contains("green") ? "green" : scoreColor != null && scoreColor.contains("blue") ? "blue" : scoreColor != null && scoreColor.contains("yellow") ? "orange" : "red" %>"><%= scoreLabel %></span>
                    </div>
                    <div class="card-body" style="display:flex; gap:28px; align-items:center;">
                        <div class="score-ring-container">
                            <div class="score-ring <%= scoreColor %>">
                                <svg width="110" height="110" viewBox="0 0 110 110">
                                    <circle cx="55" cy="55" r="46" fill="none" stroke="#1e3a5f" stroke-width="8"/>
                                    <circle cx="55" cy="55" r="46" fill="none"
                                        stroke="<%= energyScore>=85 ? "#10b981" : energyScore>=70 ? "#00d4ff" : energyScore>=50 ? "#f59e0b" : "#ef4444" %>"
                                        stroke-width="8" stroke-linecap="round"
                                        stroke-dasharray="<%= Math.round(2*Math.PI*46*energyScore/100) %> 999"
                                        style="filter:drop-shadow(0 0 6px currentColor)"/>
                                </svg>
                                <div class="score-num"><%= Math.round(energyScore) %></div>
                            </div>
                            <div style="font-size:11px;color:var(--text-muted);text-align:center;">out of 100</div>
                        </div>
                        <div style="flex:1;">
                            <div style="margin-bottom:12px;">
                                <div style="font-size:12px;color:var(--text-muted);margin-bottom:4px;">Current Tariff Slab</div>
                                <div style="font-size:13px;font-weight:700;margin-bottom:6px;"><%= request.getAttribute("currentSlab") %></div>
                                <div class="progress-bar">
                                    <div class="progress-fill <%= slabProgress > 80 ? "warn" : "green" %>" style="width:<%= slabProgress %>%"></div>
                                </div>
                                <div style="font-size:11px;color:var(--text-muted);margin-top:4px;"><%= slabProgress %>% through current slab</div>
                            </div>
                            <div style="font-size:11px;color:var(--text-muted);">
                                <div>💡 Tip: Keep usage below next slab threshold to save more</div>
                            </div>
                        </div>
                    </div>
                </div>
                <!-- Right: Monthly Trend Chart -->
                <div class="card">
                    <div class="card-header">
                        <div class="card-title">📊 Monthly Usage Trend</div>
                        <span class="badge badge-blue">Last 6 Months</span>
                    </div>
                    <div class="card-body">
                        <div class="chart-container"><canvas id="monthlyChart"></canvas></div>
                    </div>
                </div>
            </div>

            <!-- ── HOURLY + PIE CHARTS ── -->
            <div class="grid-2">
                <div class="card">
                    <div class="card-header">
                        <div class="card-title">🕐 Hourly Distribution (Peak Analysis)</div>
                        <span class="badge badge-red">6PM-10PM = Peak</span>
                    </div>
                    <div class="card-body">
                        <div class="chart-container"><canvas id="hourlyChart"></canvas></div>
                    </div>
                </div>
                <div class="card">
                    <div class="card-header">
                        <div class="card-title">🍩 Category Breakdown</div>
                        <span class="badge badge-purple">This Month</span>
                    </div>
                    <div class="card-body">
                        <div class="chart-container"><canvas id="catChart"></canvas></div>
                    </div>
                </div>
            </div>

            <!-- ── SUGGESTIONS + RECENT LOGS ── -->
            <div class="grid-2">
                <!-- Smart Suggestions -->
                <div class="card">
                    <div class="card-header">
                        <div class="card-title">🧠 Smart Suggestions</div>
                        <% if (suggestions != null) { %>
                        <span class="badge badge-red"><%= suggestions.size() %> Active</span>
                        <% } %>
                    </div>
                    <div class="card-body" style="max-height:340px;overflow-y:auto;">
                        <% if (suggestions == null || suggestions.isEmpty()) { %>
                        <div style="text-align:center;padding:30px;color:var(--text-muted);">
                            <div style="font-size:36px;margin-bottom:8px;">🎉</div>
                            <div>Great job! No critical alerts right now.</div>
                        </div>
                        <% } else { for (OptimizationRule s : suggestions) { %>
                        <div class="suggestion-card <%= s.getPriorityClass() %>">
                            <div class="sug-icon"><%= s.getIcon() %></div>
                            <div class="sug-body">
                                <div class="sug-title"><%= s.getRuleName() %></div>
                                <div class="sug-text"><%= s.getSuggestion() %></div>
                                <span class="sug-saving">💰 Save <%= s.getSavingEstimate() %></span>
                            </div>
                        </div>
                        <% } } %>
                    </div>
                </div>
                <!-- Recent Activity -->
                <div class="card">
                    <div class="card-header">
                        <div class="card-title">📋 Recent Activity</div>
                        <a href="<%= request.getContextPath() %>/usage" class="btn btn-outline btn-sm">View All</a>
                    </div>
                    <div class="card-body" style="padding:0;">
                        <% if (recentLogs == null || recentLogs.isEmpty()) { %>
                        <div style="padding:30px;text-align:center;color:var(--text-muted);">
                            No usage logged yet. <a href="<%= request.getContextPath() %>/usage">Log some!</a>
                        </div>
                        <% } else { %>
                        <table class="ecos-table">
                            <thead><tr><th>Appliance</th><th>Date</th><th>kWh</th><th>Cost</th><th>Peak</th></tr></thead>
                            <tbody>
                            <% for (EnergyUsage u : recentLogs) { %>
                            <tr>
                                <td><strong><%= u.getApplianceName() %></strong></td>
                                <td style="color:var(--text-muted);font-size:12px;"><%= u.getUsageDate() %></td>
                                <td class="text-mono text-accent"><%= String.format("%.2f", u.getUnitsConsumed()) %></td>
                                <td class="text-mono">₹<%= String.format("%.1f", u.getCostEstimate()) %></td>
                                <td><span class="peak-indicator <%= u.isPeakHour() ? "peak-on" : "peak-off" %>">
                                    <%= u.isPeakHour() ? "⚡ Peak" : "✅ Off" %>
                                </span></td>
                            </tr>
                            <% } %>
                            </tbody>
                        </table>
                        <% } %>
                    </div>
                </div>
            </div>
        </div><!-- /page-content -->
    </div><!-- /main-content -->
</div><!-- /app-wrapper -->

<script>
// Clock
function updateClock() {
    const now = new Date();
    document.getElementById('clock').textContent = now.toLocaleTimeString('en-IN');
}
setInterval(updateClock, 1000); updateClock();

// Chart defaults
Chart.defaults.color = '#64748b';
Chart.defaults.borderColor = '#1e3a5f';

const CYAN   = 'rgba(0,212,255,';
const PURPLE = 'rgba(124,58,237,';
const GREEN  = 'rgba(16,185,129,';
const ORANGE = 'rgba(245,158,11,';
const RED    = 'rgba(239,68,68,';

// Monthly Chart
const monthlyCtx = document.getElementById('monthlyChart').getContext('2d');
new Chart(monthlyCtx, {
    type: 'bar',
    data: {
        labels: <%= request.getAttribute("chartLabels") %>,
        datasets: [{
            label: 'Units (kWh)',
            data: <%= request.getAttribute("chartData") %>,
            backgroundColor: CYAN + '0.6)',
            borderColor: CYAN + '1)',
            borderWidth: 2,
            borderRadius: 6,
            borderSkipped: false,
        }]
    },
    options: {
        responsive: true, maintainAspectRatio: false,
        plugins: { legend: { display: false } },
        scales: {
            y: { grid: { color: '#1e3a5f55' }, ticks: { color: '#64748b' } },
            x: { grid: { display: false }, ticks: { color: '#64748b' } }
        }
    }
});

// Hourly Chart
const hourLabels = [];
for (let i = 0; i < 24; i++) hourLabels.push(i + ':00');
const hourlyCtx = document.getElementById('hourlyChart').getContext('2d');
const hourlyDataArr = <%= request.getAttribute("hourlyData") %>;
const hourlyColors = hourlyDataArr.map((_, i) => (i >= 18 && i < 22) ? RED+'0.7)' : CYAN+'0.4)');
const hourlyBorders = hourlyDataArr.map((_, i) => (i >= 18 && i < 22) ? RED+'1)' : CYAN+'0.8)');
new Chart(hourlyCtx, {
    type: 'bar',
    data: {
        labels: hourLabels,
        datasets: [{
            label: 'kWh',
            data: hourlyDataArr,
            backgroundColor: hourlyColors,
            borderColor: hourlyBorders,
            borderWidth: 1,
            borderRadius: 4,
        }]
    },
    options: {
        responsive: true, maintainAspectRatio: false,
        plugins: { legend: { display: false },
            tooltip: { callbacks: {
                title: ctx => 'Hour ' + ctx[0].label,
                afterLabel: ctx => (ctx.parsed.x >= 18 && ctx.parsed.x < 22) ? '⚡ PEAK HOUR' : ''
            }}
        },
        scales: {
            y: { grid: { color: '#1e3a5f55' }, ticks: { color: '#64748b' } },
            x: { grid: { display: false }, ticks: { color: '#64748b', maxTicksLimit: 12 } }
        }
    }
});

// Category Donut Chart
const catCtx = document.getElementById('catChart').getContext('2d');
new Chart(catCtx, {
    type: 'doughnut',
    data: {
        labels: <%= request.getAttribute("catLabels") %>,
        datasets: [{
            data: <%= request.getAttribute("catData") %>,
            backgroundColor: [CYAN+'0.7)', PURPLE+'0.7)', GREEN+'0.7)', ORANGE+'0.7)', RED+'0.7)', 'rgba(156,163,175,0.7)'],
            borderColor: '#111827',
            borderWidth: 3,
        }]
    },
    options: {
        responsive: true, maintainAspectRatio: false,
        plugins: {
            legend: { position: 'right', labels: { color: '#94a3b8', boxWidth: 12, padding: 12 } }
        },
        cutout: '65%',
    }
});
</script>
</body>
</html>
