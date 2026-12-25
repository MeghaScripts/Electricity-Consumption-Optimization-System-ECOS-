<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ECOS — Login</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <style>
        .particles { position: fixed; top: 0; left: 0; width: 100%; height: 100%; pointer-events: none; overflow: hidden; z-index: 0; }
        .particle { position: absolute; width: 2px; height: 2px; background: #00d4ff; border-radius: 50%; animation: float linear infinite; opacity: 0; }
        @keyframes float { 0% { transform: translateY(100vh) scale(0); opacity: 0; } 10% { opacity: 1; } 90% { opacity: 1; } 100% { transform: translateY(-10vh) scale(1); opacity: 0; } }
        .auth-page { position: relative; z-index: 1; }
        .auth-card { position: relative; }
        .divider { display: flex; align-items: center; gap: 12px; margin: 16px 0; color: var(--text-muted); font-size: 12px; }
        .divider::before, .divider::after { content: ''; flex: 1; height: 1px; background: var(--border); }
        .demo-creds { background: var(--bg-card2); border: 1px solid var(--border); border-radius: var(--radius-sm); padding: 12px 16px; margin-bottom: 20px; }
        .demo-creds p { font-size: 11px; color: var(--text-muted); margin-bottom: 6px; font-weight: 700; letter-spacing: 1px; text-transform: uppercase; }
        .cred-row { display: flex; justify-content: space-between; font-size: 12px; margin-bottom: 3px; }
        .cred-row span:last-child { font-family: var(--font-mono); color: var(--accent); }
        .energy-bar { position: absolute; bottom: 0; left: 0; right: 0; height: 3px; background: var(--gradient-acc); border-radius: 0 0 16px 16px; }
        .glow-border { box-shadow: 0 0 40px #00d4ff15, 0 0 80px #7c3aed0a; }
    </style>
</head>
<body>
<div class="particles" id="particles"></div>
<div class="auth-page">
    <div class="auth-card glow-border">
        <div class="energy-bar"></div>
        <div class="auth-logo">
            <div class="logo-circle">⚡</div>
            <h1>ECOS</h1>
            <p>Electricity Consumption Optimization System</p>
        </div>

        <% if (request.getAttribute("error") != null) { %>
        <div class="alert alert-error">⚠️ <%= request.getAttribute("error") %></div>
        <% } %>
        <% if (request.getAttribute("success") != null) { %>
        <div class="alert alert-success">✅ <%= request.getAttribute("success") %></div>
        <% } %>

        <div class="demo-creds">
            <p>🔑 Demo Credentials</p>
            <div class="cred-row"><span>Admin:</span><span>admin@ecos.com / admin123</span></div>
            <div class="cred-row"><span>User:</span><span>rahul@ecos.com / password123</span></div>
        </div>

        <form action="<%= request.getContextPath() %>/login" method="post">
            <div class="form-group">
                <label class="form-label">📧 Email Address</label>
                <input type="email" name="email" class="form-control"
                       placeholder="you@example.com"
                       value="<%= request.getAttribute("emailVal") != null ? request.getAttribute("emailVal") : "" %>"
                       required autofocus>
            </div>
            <div class="form-group">
                <label class="form-label">🔒 Password</label>
                <input type="password" name="password" class="form-control"
                       placeholder="••••••••" required>
            </div>
            <button type="submit" class="btn btn-primary w-full" style="justify-content:center; padding:12px;">
                ⚡ Login to ECOS
            </button>
        </form>

        <div class="divider">New to ECOS?</div>
        <a href="<%= request.getContextPath() %>/register" class="btn btn-outline w-full" style="justify-content:center;">
            🚀 Create Free Account
        </a>

        <div style="text-align:center; margin-top:20px; font-size:11px; color:var(--text-muted);">
            🛡️ Secure Login &nbsp;|&nbsp; 🔐 MD5 Encrypted &nbsp;|&nbsp; ⚡ ECOS v1.0
        </div>
    </div>
</div>
<script>
    // Animated particles
    const container = document.getElementById('particles');
    for (let i = 0; i < 30; i++) {
        const p = document.createElement('div');
        p.className = 'particle';
        p.style.left = Math.random() * 100 + '%';
        p.style.animationDuration = (8 + Math.random() * 12) + 's';
        p.style.animationDelay = (Math.random() * 10) + 's';
        p.style.width = p.style.height = (1 + Math.random() * 3) + 'px';
        p.style.background = Math.random() > 0.5 ? '#00d4ff' : '#7c3aed';
        container.appendChild(p);
    }
</script>
</body>
</html>
