<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.ecos.model.*,java.util.*,java.time.LocalDate" %>
<%  if (session.getAttribute("user") == null) { response.sendRedirect(request.getContextPath() + "/login"); return; }
    List<Appliance>   appliances = (List<Appliance>)   request.getAttribute("appliances");
    List<EnergyUsage> recentLogs = (List<EnergyUsage>) request.getAttribute("recentLogs");
    String todayStr = LocalDate.now().toString();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
    <title>ECOS — Log Usage</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>
<div class="app-wrapper">
    <%@ include file="navbar.jsp" %>
    <div class="main-content">
        <div class="topbar">
            <div class="topbar-title"><span>📊</span> Energy Usage Logger</div>
            <div class="topbar-right">
                <div class="topbar-time" id="clock">--:--:--</div>
            </div>
        </div>
        <div class="page-content">
            <div class="page-title">Log Energy Usage</div>
            <div class="page-subtitle">Record how long each appliance ran to track your energy consumption accurately.</div>

            <% if (request.getAttribute("success") != null) { %><div class="alert alert-success">✅ <%= request.getAttribute("success") %></div><% } %>
            <% if (request.getAttribute("error")   != null) { %><div class="alert alert-error">⚠️ <%= request.getAttribute("error") %></div><% } %>

            <div class="grid-2">
                <!-- Log Form -->
                <div class="card">
                    <div class="card-header"><div class="card-title">⚡ New Usage Entry</div></div>
                    <div class="card-body">
                        <% if (appliances == null || appliances.isEmpty()) { %>
                        <div class="alert alert-warn">⚠️ No appliances found. <a href="<%= request.getContextPath() %>/appliances">Add appliances first</a>.</div>
                        <% } else { %>
                        <form action="<%= request.getContextPath() %>/usage" method="post" id="usageForm">
                            <div class="form-group">
                                <label class="form-label">🔌 Select Appliance *</label>
                                <select name="applianceId" class="form-control" id="appSelect" required>
                                    <option value="">-- Choose Appliance --</option>
                                    <% for (Appliance a : appliances) { %>
                                    <option value="<%= a.getApplianceId() %>"
                                            data-watt="<%= a.getWattage() %>"
                                            data-name="<%= a.getName() %>">
                                        <%= a.getCategoryIcon() %> <%= a.getName() %> (<%= a.getWattage() %>W)
                                    </option>
                                    <% } %>
                                </select>
                            </div>
                            <div class="form-group">
                                <label class="form-label">📅 Usage Date *</label>
                                <input type="date" name="usageDate" class="form-control" value="<%= todayStr %>" max="<%= todayStr %>" required>
                            </div>
                            <div class="form-grid">
                                <div class="form-group">
                                    <label class="form-label">🕐 Start Time *</label>
                                    <input type="time" name="startTime" id="startTime" class="form-control" required>
                                </div>
                                <div class="form-group">
                                    <label class="form-label">🕐 End Time *</label>
                                    <input type="time" name="endTime" id="endTime" class="form-control" required>
                                </div>
                            </div>

                            <!-- Live Estimate Box -->
                            <div style="background:var(--bg-card2);border:1px solid var(--border);border-radius:var(--radius);padding:16px;margin-bottom:16px;">
                                <div style="font-size:11px;color:var(--text-muted);font-weight:700;letter-spacing:1px;text-transform:uppercase;margin-bottom:10px;">
                                    ⚡ Live Estimate
                                </div>
                                <div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:12px;text-align:center;">
                                    <div>
                                        <div style="font-size:20px;font-weight:800;color:var(--accent);font-family:var(--font-mono);" id="estHours">0.0</div>
                                        <div style="font-size:10px;color:var(--text-muted);">HOURS</div>
                                    </div>
                                    <div>
                                        <div style="font-size:20px;font-weight:800;color:#7c3aed;font-family:var(--font-mono);" id="estUnits">0.000</div>
                                        <div style="font-size:10px;color:var(--text-muted);">kWh</div>
                                    </div>
                                    <div>
                                        <div style="font-size:20px;font-weight:800;color:#10b981;font-family:var(--font-mono);" id="estCost">₹0.00</div>
                                        <div style="font-size:10px;color:var(--text-muted);">COST</div>
                                    </div>
                                </div>
                                <div id="peakWarning" style="display:none;margin-top:10px;" class="alert alert-warn" style="margin-bottom:0;">
                                    ⚡ Peak Hour! (6PM–10PM) Higher tariff applies
                                </div>
                            </div>

                            <button type="submit" class="btn btn-primary w-full" style="justify-content:center;">
                                💾 Save Usage Log
                            </button>
                        </form>
                        <% } %>
                    </div>
                </div>

                <!-- Quick Stats -->
                <div>
                    <div class="stats-grid" style="grid-template-columns:1fr 1fr;gap:14px;margin-bottom:16px;">
                        <div class="stat-card accent-blue">
                            <span class="stat-icon">⚡</span>
                            <div class="stat-label">Month Units</div>
                            <div class="stat-value"><%= request.getAttribute("totalUnits") %><span class="stat-unit">kWh</span></div>
                        </div>
                        <div class="stat-card accent-red">
                            <span class="stat-icon">🔥</span>
                            <div class="stat-label">Peak Units</div>
                            <div class="stat-value"><%= request.getAttribute("peakUnits") %><span class="stat-unit">kWh</span></div>
                        </div>
                    </div>

                    <!-- Peak Hours Info -->
                    <div class="card">
                        <div class="card-header"><div class="card-title">⏰ Peak Hour Schedule</div></div>
                        <div class="card-body" style="padding:16px;">
                            <% String[][] peakSlots = {
                                {"🌅 Morning Peak","06:00 – 09:00","Weekdays","1.25x rate"},
                                {"☀️ Afternoon","12:00 – 14:00","Weekdays","1.20x rate"},
                                {"🌆 Evening Peak","18:00 – 22:00","All days","1.50x rate ⚠️"}
                            };
                            for (String[] slot : peakSlots) { %>
                            <div style="display:flex;justify-content:space-between;align-items:center;padding:10px 0;border-bottom:1px solid var(--border);">
                                <div>
                                    <div style="font-size:13px;font-weight:700;"><%= slot[0] %></div>
                                    <div style="font-size:11px;color:var(--text-muted);"><%= slot[2] %></div>
                                </div>
                                <div style="text-align:right;">
                                    <div style="font-size:13px;font-weight:700;color:var(--accent);font-family:var(--font-mono);"><%= slot[1] %></div>
                                    <div style="font-size:11px;color:#f59e0b;"><%= slot[3] %></div>
                                </div>
                            </div>
                            <% } %>
                            <div style="margin-top:12px;font-size:12px;color:var(--text-muted);">
                                💡 Schedule heavy appliances outside peak hours to save money.
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Recent Logs Table -->
            <div class="card">
                <div class="card-header">
                    <div class="card-title">📋 Recent Usage Logs (Last 30)</div>
                    <span class="badge badge-blue"><%= recentLogs != null ? recentLogs.size() : 0 %> Records</span>
                </div>
                <div class="card-body" style="padding:0;max-height:400px;overflow-y:auto;">
                    <% if (recentLogs == null || recentLogs.isEmpty()) { %>
                    <div style="padding:40px;text-align:center;color:var(--text-muted);">No logs yet. Start logging above!</div>
                    <% } else { %>
                    <table class="ecos-table">
                        <thead><tr><th>Date</th><th>Appliance</th><th>Category</th><th>Start</th><th>End</th><th>Hours</th><th>Units (kWh)</th><th>Cost</th><th>Peak?</th></tr></thead>
                        <tbody>
                        <% for (EnergyUsage u : recentLogs) { %>
                        <tr>
                            <td style="color:var(--text-muted);font-size:12px;"><%= u.getUsageDate() %></td>
                            <td><strong><%= u.getApplianceName() %></strong></td>
                            <td><span class="badge badge-purple"><%= u.getCategory() %></span></td>
                            <td class="text-mono" style="font-size:12px;"><%= u.getStartTime() != null ? u.getStartTime().toString().substring(0,5) : "" %></td>
                            <td class="text-mono" style="font-size:12px;"><%= u.getEndTime() != null ? u.getEndTime().toString().substring(0,5) : "" %></td>
                            <td class="text-mono"><%= String.format("%.1f", u.getHoursUsed()) %>h</td>
                            <td class="text-mono text-accent"><%= String.format("%.4f", u.getUnitsConsumed()) %></td>
                            <td class="text-mono text-green">₹<%= String.format("%.2f", u.getCostEstimate()) %></td>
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
    </div>
</div>
<script>
    function updateClock() { document.getElementById('clock').textContent = new Date().toLocaleTimeString('en-IN'); }
    setInterval(updateClock,1000); updateClock();

    function calcEstimate() {
        const sel = document.getElementById('appSelect');
        const st  = document.getElementById('startTime').value;
        const et  = document.getElementById('endTime').value;
        if (!sel.value || !st || !et) return;
        const watt = parseFloat(sel.options[sel.selectedIndex].dataset.watt) || 0;
        const [sh,sm] = st.split(':').map(Number);
        const [eh,em] = et.split(':').map(Number);
        let hours = (eh*60+em - sh*60-sm) / 60;
        if (hours <= 0) hours += 24;
        const units = (watt * hours) / 1000;
        const cost  = units * 6.60;
        document.getElementById('estHours').textContent = hours.toFixed(1);
        document.getElementById('estUnits').textContent = units.toFixed(4);
        document.getElementById('estCost').textContent  = '₹' + cost.toFixed(2);
        // Peak warning
        const isPeak = sh >= 18 && sh < 22;
        document.getElementById('peakWarning').style.display = isPeak ? 'flex' : 'none';
    }
    document.getElementById('appSelect').addEventListener('change', calcEstimate);
    document.getElementById('startTime').addEventListener('change', calcEstimate);
    document.getElementById('endTime').addEventListener('change',   calcEstimate);
</script>
</body>
</html>
