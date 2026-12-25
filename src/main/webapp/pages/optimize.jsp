<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.ecos.model.*,java.util.*" %>
<%  if (session.getAttribute("user") == null) { response.sendRedirect(request.getContextPath() + "/login"); return; }
    User user = (User) session.getAttribute("user");
    List<OptimizationRule> triggered = (List<OptimizationRule>) request.getAttribute("triggered");
    List<OptimizationRule> allRules  = (List<OptimizationRule>) request.getAttribute("allRules");
    double energyScore = request.getAttribute("energyScore") != null ? (double)request.getAttribute("energyScore") : 75;
    double peakPct     = request.getAttribute("peakPct")     != null ? (double)request.getAttribute("peakPct")     : 0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
    <title>ECOS — Optimization</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
</head>
<body>
<div class="app-wrapper">
    <%@ include file="navbar.jsp" %>
    <div class="main-content">
        <div class="topbar">
            <div class="topbar-title"><span>🧠</span> AI Optimization Engine</div>
            <div class="topbar-right">
                <span class="badge badge-green">Rule Engine Active</span>
            </div>
        </div>
        <div class="page-content">
            <div class="page-title">Smart Energy Optimization</div>
            <div class="page-subtitle">AI-powered rule engine analyzes your usage patterns and generates personalized saving suggestions.</div>

            <!-- Score + Stats -->
            <div class="stats-grid" style="grid-template-columns:repeat(4,1fr);margin-bottom:24px;">
                <div class="stat-card accent-<%= energyScore>=85?"green":energyScore>=70?"blue":energyScore>=50?"warn":"red" %>">
                    <span class="stat-icon">🏆</span>
                    <div class="stat-label">Energy Score</div>
                    <div class="stat-value"><%= Math.round(energyScore) %><span class="stat-unit">/100</span></div>
                    <div class="stat-change"><%= user.getScoreLabel() %></div>
                </div>
                <div class="stat-card accent-red">
                    <span class="stat-icon">🔥</span>
                    <div class="stat-label">Peak Hour Usage</div>
                    <div class="stat-value"><%= Math.round(peakPct) %><span class="stat-unit">%</span></div>
                    <div class="stat-change text-muted">of total consumption</div>
                </div>
                <div class="stat-card accent-warn">
                    <span class="stat-icon">⚠️</span>
                    <div class="stat-label">Active Alerts</div>
                    <div class="stat-value"><%= triggered != null ? triggered.size() : 0 %></div>
                    <div class="stat-change text-warn">Needs attention</div>
                </div>
                <div class="stat-card accent-green">
                    <span class="stat-icon">💰</span>
                    <div class="stat-label">Potential Savings</div>
                    <div class="stat-value">₹500+</div>
                    <div class="stat-change text-green">per month possible</div>
                </div>
            </div>

            <div class="grid-2">
                <!-- Personalized Suggestions -->
                <div>
                    <div class="card" style="margin-bottom:20px;">
                        <div class="card-header">
                            <div class="card-title">🎯 Personalized Alerts</div>
                            <span class="badge badge-red"><%= triggered!=null?triggered.size():0 %> Active</span>
                        </div>
                        <div class="card-body" style="max-height:420px;overflow-y:auto;">
                            <% if (triggered == null || triggered.isEmpty()) { %>
                            <div style="text-align:center;padding:40px;color:var(--text-muted);">
                                <div style="font-size:48px;margin-bottom:12px;">🎉</div>
                                <div style="font-size:16px;font-weight:700;margin-bottom:6px;">All Clear!</div>
                                <div style="font-size:13px;">No critical alerts based on your current usage. Keep it up!</div>
                            </div>
                            <% } else { for (OptimizationRule r : triggered) { %>
                            <div class="suggestion-card <%= r.getPriorityClass() %>">
                                <div class="sug-icon"><%= r.getIcon() %></div>
                                <div class="sug-body">
                                    <div class="flex-between">
                                        <div class="sug-title"><%= r.getRuleName() %></div>
                                        <span class="badge badge-<%= "high".equals(r.getPriority())?"red":"medium".equals(r.getPriority())?"orange":"green" %>"><%= r.getPriority() %></span>
                                    </div>
                                    <div class="sug-text"><%= r.getSuggestion() %></div>
                                    <span class="sug-saving">💰 Potential Saving: <%= r.getSavingEstimate() %></span>
                                </div>
                            </div>
                            <% } } %>
                        </div>
                    </div>
                </div>

                <!-- Peak Hour Chart + Score -->
                <div>
                    <div class="card" style="margin-bottom:16px;">
                        <div class="card-header"><div class="card-title">🕐 Hourly Usage Pattern</div><span class="badge badge-red">Peak: 6–10PM</span></div>
                        <div class="card-body"><div class="chart-container-sm"><canvas id="hourlyChart"></canvas></div></div>
                    </div>
                    <div class="card">
                        <div class="card-header"><div class="card-title">🏆 Energy Score Breakdown</div></div>
                        <div class="card-body">
                            <% String[][] scoreFactors = {
                                {"Total Consumption","Keep units < 200/month","25"},
                                {"Peak Hour Usage","Use below 20% during peak","20"},
                                {"Appliance Age","Newer appliances = higher score","15"},
                                {"Usage Logging","Log daily for max accuracy","10"},
                                {"Slab Management","Stay in low-cost slabs","30"}
                            };
                            int[] vals = {
                                energyScore >= 85 ? 25 : energyScore >= 70 ? 18 : energyScore >= 50 ? 12 : 5,
                                peakPct < 20 ? 20 : peakPct < 35 ? 12 : 5,
                                energyScore >= 80 ? 15 : 10,
                                10, 30
                            };
                            for (int i=0;i<scoreFactors.length;i++) { %>
                            <div style="margin-bottom:12px;">
                                <div class="flex-between" style="margin-bottom:4px;">
                                    <span style="font-size:12px;font-weight:600;"><%= scoreFactors[i][0] %></span>
                                    <span style="font-size:12px;font-family:var(--font-mono);color:var(--accent);"><%= vals[i] %>/<%= scoreFactors[i][2] %></span>
                                </div>
                                <div class="progress-bar">
                                    <div class="progress-fill <%= vals[i] >= Integer.parseInt(scoreFactors[i][2]) * 0.8 ? "green" : "warn" %>"
                                         style="width:<%= (vals[i]*100/Integer.parseInt(scoreFactors[i][2])) %>%"></div>
                                </div>
                                <div style="font-size:10px;color:var(--text-muted);margin-top:2px;"><%= scoreFactors[i][1] %></div>
                            </div>
                            <% } %>
                        </div>
                    </div>
                </div>
            </div>

            <!-- All Rules Reference -->
            <div class="card">
                <div class="card-header">
                    <div class="card-title">📚 All Optimization Rules Reference</div>
                    <span class="badge badge-blue"><%= allRules!=null?allRules.size():0 %> Rules</span>
                </div>
                <div class="card-body" style="padding:0;">
                    <table class="ecos-table">
                        <thead><tr><th>Icon</th><th>Rule Name</th><th>Category</th><th>Priority</th><th>Potential Saving</th><th>Description</th></tr></thead>
                        <tbody>
                        <% if (allRules != null) for (OptimizationRule r : allRules) { %>
                        <tr>
                            <td style="font-size:20px;"><%= r.getIcon() %></td>
                            <td><strong><%= r.getRuleName() %></strong></td>
                            <td><span class="badge badge-purple"><%= r.getRuleCategory() %></span></td>
                            <td><span class="badge badge-<%= "high".equals(r.getPriority())?"red":"medium".equals(r.getPriority())?"orange":"green" %>"><%= r.getPriority() %></span></td>
                            <td class="text-green fw-700"><%= r.getSavingEstimate() %></td>
                            <td style="font-size:12px;color:var(--text-muted);max-width:300px;"><%= r.getSuggestion() %></td>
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
const labels=[]; for(let i=0;i<24;i++) labels.push(i+':00');
const hData=<%= request.getAttribute("hourlyData") %>;
new Chart(document.getElementById('hourlyChart'),{
    type:'bar',
    data:{ labels, datasets:[{ label:'kWh', data:hData,
        backgroundColor:hData.map((_,i)=>(i>=18&&i<22)?'rgba(239,68,68,.7)':'rgba(0,212,255,.4)'),
        borderColor:hData.map((_,i)=>(i>=18&&i<22)?'rgba(239,68,68,1)':'rgba(0,212,255,.8)'),
        borderWidth:1, borderRadius:4 }] },
    options:{ responsive:true, maintainAspectRatio:false,
        plugins:{legend:{display:false}},
        scales:{ y:{grid:{color:'#1e3a5f55'}}, x:{grid:{display:false},ticks:{maxTicksLimit:12}} } }
});
</script>
</body>
</html>
