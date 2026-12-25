<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.ecos.model.*,java.util.*" %>
<%  if (session.getAttribute("user") == null) { response.sendRedirect(request.getContextPath() + "/login"); return; }
    User user = (User) session.getAttribute("user");
    List<Billing> history = (List<Billing>) request.getAttribute("history");
    Map<String,Double> catBreakdown = (Map<String,Double>) request.getAttribute("catBreakdown");
    double currentUnits = request.getAttribute("currentUnits") != null ? (double)request.getAttribute("currentUnits") : 0;
    double peakUnits    = request.getAttribute("peakUnits")    != null ? (double)request.getAttribute("peakUnits")    : 0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
    <title>ECOS — Reports</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
</head>
<body>
<div class="app-wrapper">
    <%@ include file="navbar.jsp" %>
    <div class="main-content">
        <div class="topbar">
            <div class="topbar-title"><span>📈</span> Energy Reports</div>
            <div class="topbar-right">
                <button onclick="window.print()" class="btn btn-outline btn-sm">🖨️ Print Report</button>
            </div>
        </div>
        <div class="page-content">
            <div class="page-title">Monthly Comparison Report</div>
            <div class="page-subtitle">Detailed analysis of energy consumption trends and cost patterns.</div>

            <!-- Summary Cards -->
            <div class="stats-grid" style="grid-template-columns:repeat(4,1fr);margin-bottom:24px;">
                <% double totalSpend = 0, avgBill = 0;
                   int months = 0;
                   if (history != null) for (Billing b : history) { totalSpend += b.getDisplayBill(); months++; }
                   avgBill = months > 0 ? totalSpend / months : 0;
                   double savingOpportunity = avgBill * 0.15;
                %>
                <div class="stat-card accent-blue"><span class="stat-icon">⚡</span><div class="stat-label">Current Month Units</div><div class="stat-value"><%= currentUnits %><span class="stat-unit">kWh</span></div></div>
                <div class="stat-card accent-red"><span class="stat-icon">🔥</span><div class="stat-label">Peak Hour Units</div><div class="stat-value"><%= peakUnits %><span class="stat-unit">kWh</span></div></div>
                <div class="stat-card accent-warn"><span class="stat-icon">💰</span><div class="stat-label">Avg Monthly Bill</div><div class="stat-value">₹<%= String.format("%.0f",avgBill) %></div></div>
                <div class="stat-card accent-green"><span class="stat-icon">💡</span><div class="stat-label">Saving Opportunity</div><div class="stat-value">₹<%= String.format("%.0f",savingOpportunity) %></div><div class="stat-change text-green">~15% reduction possible</div></div>
            </div>

            <div class="grid-2">
                <!-- Units trend -->
                <div class="card">
                    <div class="card-header"><div class="card-title">📊 Monthly Units Trend</div><span class="badge badge-blue">kWh</span></div>
                    <div class="card-body"><div class="chart-container"><canvas id="unitsChart"></canvas></div></div>
                </div>
                <!-- Bill trend -->
                <div class="card">
                    <div class="card-header"><div class="card-title">💰 Monthly Bill Trend</div><span class="badge badge-orange">₹</span></div>
                    <div class="card-body"><div class="chart-container"><canvas id="billChart"></canvas></div></div>
                </div>
            </div>

            <div class="grid-2">
                <!-- Category breakdown -->
                <div class="card">
                    <div class="card-header"><div class="card-title">🍩 Category Breakdown</div><span class="badge badge-purple">This Month</span></div>
                    <div class="card-body"><div class="chart-container"><canvas id="catChart"></canvas></div></div>
                </div>
                <!-- Insights -->
                <div class="card">
                    <div class="card-header"><div class="card-title">💡 Key Insights</div></div>
                    <div class="card-body">
                        <% if (catBreakdown != null && !catBreakdown.isEmpty()) {
                               String topCat = catBreakdown.entrySet().iterator().next().getKey();
                               double topVal = catBreakdown.entrySet().iterator().next().getValue();
                               double totalUnitsAll = catBreakdown.values().stream().mapToDouble(Double::doubleValue).sum();
                               int topPct = totalUnitsAll > 0 ? (int)((topVal/totalUnitsAll)*100) : 0;
                        %>
                        <div class="suggestion-card" style="border-color:#00d4ff44;">
                            <div class="sug-icon">🏆</div>
                            <div class="sug-body">
                                <div class="sug-title">Top Energy Consumer</div>
                                <div class="sug-text"><strong style="color:var(--accent);text-transform:capitalize;"><%= topCat %></strong> accounts for <strong><%= topPct %>%</strong> of your total usage this month. Focus optimization here for maximum savings.</div>
                            </div>
                        </div>
                        <% } %>
                        <div class="suggestion-card" style="border-color:#f59e0b44;">
                            <div class="sug-icon">⚡</div>
                            <div class="sug-body">
                                <div class="sug-title">Peak Hour Impact</div>
                                <div class="sug-text">
                                    <% double peakPct2 = currentUnits > 0 ? (peakUnits/currentUnits)*100 : 0; %>
                                    <strong style="color:#f59e0b;"><%= String.format("%.1f",peakPct2) %>%</strong> of your units were consumed during peak hours (6–10PM). Shifting just 20% of this to off-peak could save significantly.
                                </div>
                            </div>
                        </div>
                        <div class="suggestion-card" style="border-color:#10b98144;">
                            <div class="sug-icon">📈</div>
                            <div class="sug-body">
                                <div class="sug-title">Month-on-Month Trend</div>
                                <div class="sug-body">
                                    <div class="sug-text">
                                        <% if (history != null && history.size() >= 2) {
                                               double cur = history.get(0).getTotalUnits();
                                               double prv = history.get(1).getTotalUnits();
                                               double chg = prv > 0 ? ((cur-prv)/prv)*100 : 0;
                                        %>
                                        Compared to last month: <strong style="color:<%= chg<0?"#10b981":"#ef4444" %>;">
                                            <%= chg < 0 ? "▼" : "▲" %> <%= String.format("%.1f",Math.abs(chg)) %>%
                                        </strong> <%= chg < 0 ? "— Great progress! 🎉" : "— Consider reducing usage." %>
                                        <% } else { %>No previous month data yet.<% } %>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Detailed Monthly Table -->
            <div class="card">
                <div class="card-header"><div class="card-title">📋 Detailed Monthly Records</div></div>
                <div class="card-body" style="padding:0;">
                    <table class="ecos-table">
                        <thead><tr><th>Month</th><th>Units Used</th><th>Predicted Units</th><th>Predicted Bill</th><th>Actual Bill</th><th>Accuracy</th><th>Status</th></tr></thead>
                        <tbody>
                        <% if (history != null) for (Billing b : history) {
                               double acc = 0;
                               if (b.getActualBill() > 0 && b.getPredictedBill() > 0) {
                                   acc = 100 - Math.abs((b.getActualBill()-b.getPredictedBill())/b.getActualBill()*100);
                               }
                        %>
                        <tr>
                            <td class="text-mono fw-700"><%= b.getBillingMonth() %></td>
                            <td class="text-mono"><%= String.format("%.2f",b.getTotalUnits()) %> kWh</td>
                            <td class="text-mono text-accent"><%= String.format("%.2f",b.getPredictedUnits()) %> kWh</td>
                            <td class="text-mono">₹<%= String.format("%.2f",b.getPredictedBill()) %></td>
                            <td class="text-mono text-green"><%= b.getActualBill()>0?"₹"+String.format("%.2f",b.getActualBill()):"—" %></td>
                            <td><%= acc>0 ? String.format("%.1f",acc)+"%" : "—" %></td>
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
Chart.defaults.color='#64748b'; Chart.defaults.borderColor='#1e3a5f';
const monthLabels = <%= request.getAttribute("monthLabels") %>;
const monthUnits  = <%= request.getAttribute("monthUnits") %>;
const monthBills  = <%= request.getAttribute("monthBills") %>;
const catLabels   = <%= request.getAttribute("catLabels") %>;
const catData     = <%= request.getAttribute("catData") %>;

new Chart(document.getElementById('unitsChart'),{
    type:'bar', data:{ labels:monthLabels,
        datasets:[{label:'Units (kWh)',data:monthUnits,backgroundColor:'rgba(0,212,255,.6)',borderColor:'rgba(0,212,255,1)',borderWidth:2,borderRadius:6}]},
    options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{display:false}},
        scales:{y:{grid:{color:'#1e3a5f55'}},x:{grid:{display:false}}}}
});
new Chart(document.getElementById('billChart'),{
    type:'line', data:{ labels:monthLabels,
        datasets:[{label:'Bill (₹)',data:monthBills,borderColor:'#f59e0b',backgroundColor:'rgba(245,158,11,.1)',borderWidth:2,tension:.4,fill:true,pointBackgroundColor:'#f59e0b',pointRadius:5}]},
    options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{display:false}},
        scales:{y:{grid:{color:'#1e3a5f55'},ticks:{callback:v=>'₹'+v}},x:{grid:{display:false}}}}
});
new Chart(document.getElementById('catChart'),{
    type:'doughnut', data:{ labels:catLabels,
        datasets:[{data:catData,backgroundColor:['rgba(0,212,255,.7)','rgba(124,58,237,.7)','rgba(16,185,129,.7)','rgba(245,158,11,.7)','rgba(239,68,68,.7)'],borderColor:'#111827',borderWidth:3}]},
    options:{responsive:true,maintainAspectRatio:false,cutout:'65%',plugins:{legend:{position:'right',labels:{color:'#94a3b8',boxWidth:12,padding:12}}}}
});
</script>
</body>
</html>
