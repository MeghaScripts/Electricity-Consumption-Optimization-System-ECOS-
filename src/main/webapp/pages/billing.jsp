<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.ecos.model.*,java.util.*" %>
<%  if (session.getAttribute("user") == null) { response.sendRedirect(request.getContextPath() + "/login"); return; }
    User user = (User) session.getAttribute("user");
    List<Billing> history = (List<Billing>) request.getAttribute("history");
    Map<String, Double> catBreakdown = (Map<String,Double>) request.getAttribute("catBreakdown");
    double predictedBill = request.getAttribute("predictedBill")  != null ? (double)request.getAttribute("predictedBill")  : 0;
    double currentUnits  = request.getAttribute("currentUnits")   != null ? (double)request.getAttribute("currentUnits")   : 0;
    double predictedUnits= request.getAttribute("predictedUnits") != null ? (double)request.getAttribute("predictedUnits") : 0;
    double taxes         = request.getAttribute("taxes")          != null ? (double)request.getAttribute("taxes")          : 0;
    double fixedCharge   = request.getAttribute("fixedCharge")    != null ? (double)request.getAttribute("fixedCharge")    : 50;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
    <title>ECOS — Bill Prediction</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
</head>
<body>
<div class="app-wrapper">
    <%@ include file="navbar.jsp" %>
    <div class="main-content">
        <div class="topbar">
            <div class="topbar-title"><span>💰</span> Bill Prediction</div>
            <div class="topbar-right">
                <a href="<%= request.getContextPath() %>/billing" class="btn btn-outline btn-sm">🔄 Refresh Prediction</a>
            </div>
        </div>
        <div class="page-content">
            <div class="page-title">Smart Bill Predictor</div>
            <div class="page-subtitle">AI-powered bill estimation using Indian slab tariff model with trend analysis.</div>

            <!-- ── MAIN PREDICTION CARD ── -->
            <div style="background:linear-gradient(135deg,#0d1f3c,#1a1040);border:1px solid #00d4ff44;border-radius:16px;padding:32px;margin-bottom:24px;position:relative;overflow:hidden;">
                <div style="position:absolute;top:-20px;right:-20px;font-size:120px;opacity:0.04;">💰</div>
                <div style="display:grid;grid-template-columns:1fr 1fr 1fr 1fr;gap:24px;align-items:center;">
                    <div>
                        <div style="font-size:11px;color:var(--text-muted);font-weight:700;letter-spacing:1.5px;text-transform:uppercase;margin-bottom:6px;">Predicted Bill</div>
                        <div style="font-size:48px;font-weight:800;font-family:var(--font-mono);background:var(--gradient-acc);-webkit-background-clip:text;-webkit-text-fill-color:transparent;background-clip:text;">₹<%= String.format("%.0f", predictedBill) %></div>
                        <div style="font-size:12px;color:var(--text-muted);margin-top:4px;">For this month</div>
                    </div>
                    <div style="border-left:1px solid var(--border);padding-left:24px;">
                        <div style="font-size:11px;color:var(--text-muted);font-weight:700;letter-spacing:1px;text-transform:uppercase;margin-bottom:8px;">Breakdown</div>
                        <div style="font-size:13px;margin-bottom:6px;display:flex;justify-content:space-between;"><span>Energy Charges</span><span class="text-mono text-accent">₹<%= String.format("%.2f",(predictedBill - taxes - fixedCharge)) %></span></div>
                        <div style="font-size:13px;margin-bottom:6px;display:flex;justify-content:space-between;"><span>Fixed Charges</span><span class="text-mono">₹<%= fixedCharge %></span></div>
                        <div style="font-size:13px;margin-bottom:6px;display:flex;justify-content:space-between;"><span>Taxes (10%)</span><span class="text-mono">₹<%= String.format("%.2f",taxes) %></span></div>
                        <div style="height:1px;background:var(--border);margin:8px 0;"></div>
                        <div style="font-size:14px;font-weight:800;display:flex;justify-content:space-between;"><span>TOTAL</span><span class="text-mono text-green">₹<%= String.format("%.2f",predictedBill) %></span></div>
                    </div>
                    <div style="border-left:1px solid var(--border);padding-left:24px;">
                        <div style="font-size:11px;color:var(--text-muted);font-weight:700;letter-spacing:1px;text-transform:uppercase;margin-bottom:8px;">Usage Stats</div>
                        <div style="margin-bottom:8px;"><div style="font-size:11px;color:var(--text-muted);">Units So Far</div><div style="font-size:20px;font-weight:800;font-family:var(--font-mono);color:var(--accent);"><%= currentUnits %> kWh</div></div>
                        <div><div style="font-size:11px;color:var(--text-muted);">Predicted Month Total</div><div style="font-size:20px;font-weight:800;font-family:var(--font-mono);color:#f59e0b;"><%= predictedUnits %> kWh</div></div>
                    </div>
                    <div style="border-left:1px solid var(--border);padding-left:24px;">
                        <div style="font-size:11px;color:var(--text-muted);font-weight:700;letter-spacing:1px;text-transform:uppercase;margin-bottom:8px;">Tariff Slab</div>
                        <div style="font-size:16px;font-weight:800;color:var(--accent);margin-bottom:8px;"><%= request.getAttribute("currentSlab") %></div>
                        <% String[] slabs = {"0–100 units","101–200 units","201–300 units","301–500 units","500+ units"};
                           double[] rates = {3.15, 5.25, 6.60, 7.65, 8.10};
                           for (int i=0;i<slabs.length;i++) { %>
                        <div style="display:flex;justify-content:space-between;font-size:11px;margin-bottom:3px;color:var(--text-muted);">
                            <span><%= slabs[i] %></span>
                            <span class="text-mono">₹<%= rates[i] %>/unit</span>
                        </div>
                        <% } %>
                    </div>
                </div>
            </div>

            <!-- Charts -->
            <div class="grid-2">
                <div class="card">
                    <div class="card-header"><div class="card-title">📊 Bill History</div><span class="badge badge-blue">Last 6 Months</span></div>
                    <div class="card-body"><div class="chart-container"><canvas id="billChart"></canvas></div></div>
                </div>
                <div class="card">
                    <div class="card-header"><div class="card-title">🍩 Cost by Category</div><span class="badge badge-purple">This Month</span></div>
                    <div class="card-body"><div class="chart-container"><canvas id="catChart"></canvas></div></div>
                </div>
            </div>

            <!-- Billing History Table -->
            <div class="card">
                <div class="card-header"><div class="card-title">📋 Billing History</div></div>
                <div class="card-body" style="padding:0;">
                    <table class="ecos-table">
                        <thead><tr><th>Month</th><th>Units Used</th><th>Predicted Units</th><th>Predicted Bill</th><th>Actual Bill</th><th>Status</th></tr></thead>
                        <tbody>
                        <% if (history != null) for (Billing b : history) { %>
                        <tr>
                            <td class="text-mono fw-700"><%= b.getBillingMonth() %></td>
                            <td class="text-mono"><%= String.format("%.2f",b.getTotalUnits()) %> kWh</td>
                            <td class="text-mono text-accent"><%= String.format("%.2f",b.getPredictedUnits()) %> kWh</td>
                            <td class="text-mono">₹<%= String.format("%.2f",b.getPredictedBill()) %></td>
                            <td class="text-mono text-green"><%= b.getActualBill() > 0 ? "₹"+String.format("%.2f",b.getActualBill()) : "—" %></td>
                            <td><span class="badge <%= b.getStatusClass() %>"><%= b.getStatus() %></span></td>
                        </tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Tariff Simulator -->
            <div class="card">
                <div class="card-header"><div class="card-title">🔢 What-If Simulator</div><span class="badge badge-green">Interactive</span></div>
                <div class="card-body">
                    <div style="display:grid;grid-template-columns:1fr 1fr;gap:20px;align-items:center;">
                        <div>
                            <div class="form-group">
                                <label class="form-label">Enter Units (kWh) to Calculate Bill</label>
                                <input type="number" id="simUnits" class="form-control" placeholder="e.g. 350" min="0" max="2000">
                            </div>
                            <button onclick="calcSim()" class="btn btn-primary">⚡ Calculate</button>
                        </div>
                        <div id="simResult" style="background:var(--bg-card2);border:1px solid var(--border);border-radius:var(--radius);padding:20px;display:none;">
                            <div style="font-size:11px;color:var(--text-muted);margin-bottom:8px;font-weight:700;text-transform:uppercase;">Estimated Bill</div>
                            <div id="simBill" style="font-size:36px;font-weight:800;font-family:var(--font-mono);color:var(--accent);"></div>
                            <div id="simSlab" style="font-size:12px;color:var(--text-muted);margin-top:6px;"></div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
<script>
Chart.defaults.color = '#64748b'; Chart.defaults.borderColor = '#1e3a5f';
// Bill History
new Chart(document.getElementById('billChart'), {
    type: 'line',
    data: {
        labels: <%= request.getAttribute("billLabels") %>,
        datasets: [{
            label: 'Bill (₹)', data: <%= request.getAttribute("billData") %>,
            borderColor: '#00d4ff', backgroundColor: 'rgba(0,212,255,0.1)',
            borderWidth: 2, pointBackgroundColor: '#00d4ff', pointRadius: 5,
            tension: 0.4, fill: true
        }]
    },
    options: { responsive:true, maintainAspectRatio:false, plugins:{legend:{display:false}},
        scales:{ y:{grid:{color:'#1e3a5f55'},ticks:{callback: v=>'₹'+v}}, x:{grid:{display:false}} }
    }
});
// Category donut
new Chart(document.getElementById('catChart'), {
    type: 'doughnut',
    data: {
        labels: <%= request.getAttribute("catLabels") != null ? request.getAttribute("catLabels") : "[]" %>,
        datasets: [{ data: <%= request.getAttribute("catData") != null ? request.getAttribute("catData") : "[]" %>,
            backgroundColor: ['rgba(0,212,255,.7)','rgba(124,58,237,.7)','rgba(16,185,129,.7)','rgba(245,158,11,.7)','rgba(239,68,68,.7)'],
            borderColor:'#111827', borderWidth:3 }]
    },
    options:{ responsive:true, maintainAspectRatio:false, cutout:'65%',
        plugins:{ legend:{ position:'right', labels:{color:'#94a3b8',boxWidth:12,padding:12} } } }
});

// What-If Simulator
function calcSim() {
    const u = parseFloat(document.getElementById('simUnits').value) || 0;
    let bill = 0;
    if (u <= 100) bill = u * 3.15;
    else if (u <= 200) bill = 100*3.15 + (u-100)*5.25;
    else if (u <= 300) bill = 100*3.15 + 100*5.25 + (u-200)*6.60;
    else if (u <= 500) bill = 100*3.15 + 100*5.25 + 100*6.60 + (u-300)*7.65;
    else               bill = 100*3.15 + 100*5.25 + 100*6.60 + 200*7.65 + (u-500)*8.10;
    bill = bill * 1.10 + 50; // tax + fixed
    const slab = u<=100?'Slab 1 (₹3.15/unit)':u<=200?'Slab 2 (₹5.25/unit)':u<=300?'Slab 3 (₹6.60/unit)':u<=500?'Slab 4 (₹7.65/unit)':'Slab 5 (₹8.10/unit)';
    document.getElementById('simBill').textContent = '₹' + bill.toFixed(2);
    document.getElementById('simSlab').textContent = slab + ' · Includes ₹50 fixed + 10% tax';
    document.getElementById('simResult').style.display = 'block';
}
</script>
</body>
</html>
