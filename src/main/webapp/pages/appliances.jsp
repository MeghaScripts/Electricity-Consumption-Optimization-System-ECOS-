<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.ecos.model.*,java.util.*" %>
<%  if (session.getAttribute("user") == null) { response.sendRedirect(request.getContextPath() + "/login"); return; }
    User user = (User) session.getAttribute("user");
    List<Appliance> appliances = (List<Appliance>) request.getAttribute("appliances");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
    <title>ECOS — Appliances</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>
<div class="app-wrapper">
    <%@ include file="navbar.jsp" %>
    <div class="main-content">
        <div class="topbar">
            <div class="topbar-title"><span>🔌</span> Appliance Manager</div>
            <div class="topbar-right">
                <button class="btn btn-primary" onclick="document.getElementById('addModal').style.display='flex'">
                    ➕ Add Appliance
                </button>
            </div>
        </div>
        <div class="page-content">
            <div class="page-title">My Appliances</div>
            <div class="page-subtitle">Manage all your home appliances and track their energy footprint.</div>

            <% if (request.getAttribute("success") != null) { %><div class="alert alert-success">✅ <%= request.getAttribute("success") %></div><% } %>
            <% if (request.getAttribute("error")   != null) { %><div class="alert alert-error">⚠️ <%= request.getAttribute("error") %></div><% } %>

            <!-- Stats row -->
            <div class="stats-grid" style="grid-template-columns:repeat(4,1fr); margin-bottom:24px;">
                <div class="stat-card accent-blue">
                    <span class="stat-icon">🔌</span>
                    <div class="stat-label">Total Appliances</div>
                    <div class="stat-value"><%= appliances != null ? appliances.size() : 0 %></div>
                </div>
                <% double totalWatts=0, totalMonthCost=0, totalMonthUnits=0;
                   if(appliances!=null) for(Appliance a:appliances){totalWatts+=a.getWattage();totalMonthCost+=a.getMonthlyCost();totalMonthUnits+=a.getMonthlyUnits();}
                %>
                <div class="stat-card accent-purple">
                    <span class="stat-icon">⚡</span>
                    <div class="stat-label">Total Wattage</div>
                    <div class="stat-value"><%= Math.round(totalWatts) %><span class="stat-unit">W</span></div>
                </div>
                <div class="stat-card accent-green">
                    <span class="stat-icon">📊</span>
                    <div class="stat-label">Month Units</div>
                    <div class="stat-value"><%= String.format("%.1f",totalMonthUnits) %><span class="stat-unit">kWh</span></div>
                </div>
                <div class="stat-card accent-warn">
                    <span class="stat-icon">💰</span>
                    <div class="stat-label">Month Cost</div>
                    <div class="stat-value">₹<%= String.format("%.0f",totalMonthCost) %></div>
                </div>
            </div>

            <!-- Appliance Cards -->
            <% if (appliances == null || appliances.isEmpty()) { %>
            <div class="card"><div class="card-body text-center" style="padding:60px;">
                <div style="font-size:60px;margin-bottom:16px;">🔌</div>
                <div style="font-size:18px;font-weight:700;margin-bottom:8px;">No appliances yet</div>
                <div style="color:var(--text-muted);margin-bottom:20px;">Add your first appliance to start tracking energy usage</div>
                <button class="btn btn-primary" onclick="document.getElementById('addModal').style.display='flex'">➕ Add First Appliance</button>
            </div></div>
            <% } else { %>
            <div class="appliance-grid">
                <% for (Appliance a : appliances) { %>
                <div class="appliance-card">
                    <div class="flex-between" style="margin-bottom:8px;">
                        <div class="app-icon"><%= a.getCategoryIcon() %></div>
                        <span class="badge badge-blue"><%= a.getCategory() %></span>
                    </div>
                    <div class="app-name"><%= a.getName() %></div>
                    <div class="app-meta">
                        <%= a.getBrand() != null && !a.getBrand().isEmpty() ? a.getBrand() + " · " : "" %>
                        <%= a.getRoom() != null && !a.getRoom().isEmpty() ? a.getRoom() : "" %>
                        <% if (a.getAgeYears() > 0) { %> · <%= a.getAgeYears() %> yrs old<% } %>
                    </div>
                    <div class="app-stat"><span class="text-muted">Wattage</span><span class="val"><%= a.getWattage() %> W</span></div>
                    <div class="app-stat"><span class="text-muted">This Month</span><span class="val"><%= String.format("%.2f",a.getMonthlyUnits()) %> kWh</span></div>
                    <div class="app-stat"><span class="text-muted">Month Cost</span><span class="val" style="color:#10b981;">₹<%= String.format("%.1f",a.getMonthlyCost()) %></span></div>
                    <div class="app-stat"><span class="text-muted">Daily Est.</span><span class="val" style="color:#f59e0b;">₹<%= a.getDailyEstimate() %></span></div>
                    <% if (a.getAgeYears() > 7) { %>
                    <div class="alert alert-warn" style="margin-top:10px;padding:6px 10px;font-size:11px;">
                        ⚠️ Old appliance — consumes more energy
                    </div>
                    <% } %>
                    <div style="margin-top:12px;">
                        <a href="<%= request.getContextPath() %>/appliances?action=delete&id=<%= a.getApplianceId() %>"
                           class="btn btn-danger btn-sm"
                           onclick="return confirm('Remove <%= a.getName() %>?')">🗑️ Remove</a>
                    </div>
                </div>
                <% } %>
            </div>
            <% } %>
        </div>
    </div>
</div>

<!-- ADD APPLIANCE MODAL -->
<div id="addModal" style="display:none;position:fixed;inset:0;background:#000a;z-index:999;align-items:center;justify-content:center;">
    <div style="background:var(--bg-card);border:1px solid var(--border);border-radius:16px;padding:32px;width:100%;max-width:500px;box-shadow:0 0 40px #00d4ff22;animation:fadeUp .3s ease;">
        <div class="flex-between" style="margin-bottom:20px;">
            <h2 style="font-size:18px;font-weight:800;">➕ Add New Appliance</h2>
            <button onclick="document.getElementById('addModal').style.display='none'" style="background:none;border:none;color:var(--text-muted);font-size:20px;cursor:pointer;">✕</button>
        </div>
        <form action="<%= request.getContextPath() %>/appliances" method="post">
            <div class="form-group">
                <label class="form-label">Appliance Name *</label>
                <input type="text" name="name" class="form-control" placeholder="e.g. Split AC 1.5 Ton" required>
            </div>
            <div class="form-grid">
                <div class="form-group">
                    <label class="form-label">Category *</label>
                    <select name="category" class="form-control" required>
                        <option value="cooling">❄️ Cooling</option>
                        <option value="heating">🔥 Heating</option>
                        <option value="lighting">💡 Lighting</option>
                        <option value="kitchen">🍳 Kitchen</option>
                        <option value="entertainment">📺 Entertainment</option>
                        <option value="laundry">🫧 Laundry</option>
                        <option value="other">⚡ Other</option>
                    </select>
                </div>
                <div class="form-group">
                    <label class="form-label">Wattage (W) *</label>
                    <input type="number" name="wattage" class="form-control" placeholder="e.g. 1500" min="1" required>
                </div>
            </div>
            <div class="form-grid">
                <div class="form-group">
                    <label class="form-label">Room</label>
                    <input type="text" name="room" class="form-control" placeholder="Bedroom">
                </div>
                <div class="form-group">
                    <label class="form-label">Brand</label>
                    <input type="text" name="brand" class="form-control" placeholder="Samsung">
                </div>
            </div>
            <div class="form-group">
                <label class="form-label">Purchase Year</label>
                <input type="number" name="purchaseYear" class="form-control" placeholder="2020" min="2000" max="2025">
            </div>
            <div class="form-group" style="background:var(--bg-card2);border:1px solid var(--border);border-radius:var(--radius-sm);padding:12px;">
                <div style="font-size:11px;color:var(--text-muted);margin-bottom:4px;">DAILY COST ESTIMATE</div>
                <div id="costEstimate" style="font-size:22px;font-weight:800;color:var(--accent);font-family:var(--font-mono);">₹0.00</div>
                <div style="font-size:11px;color:var(--text-muted);">at 8 hrs/day usage</div>
            </div>
            <button type="submit" class="btn btn-primary w-full" style="justify-content:center;margin-top:4px;">💾 Save Appliance</button>
        </form>
    </div>
</div>
<script>
    document.querySelector('input[name="wattage"]').addEventListener('input', function() {
        const w = parseFloat(this.value) || 0;
        const daily = ((w * 8) / 1000) * 6.60;
        document.getElementById('costEstimate').textContent = '₹' + daily.toFixed(2);
    });
    window.onclick = function(e) {
        const modal = document.getElementById('addModal');
        if (e.target === modal) modal.style.display = 'none';
    };
</script>
</body>
</html>
