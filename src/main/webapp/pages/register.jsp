<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ECOS — Register</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <style>
        .energy-bar { position: absolute; bottom: 0; left: 0; right: 0; height: 3px; background: var(--gradient-acc); border-radius: 0 0 16px 16px; }
        .auth-card { max-width: 500px; position: relative; }
    </style>
</head>
<body>
<div class="auth-page">
    <div class="auth-card" style="box-shadow: 0 0 40px #00d4ff15;">
        <div class="energy-bar"></div>
        <div class="auth-logo">
            <div class="logo-circle">⚡</div>
            <h1>Join ECOS</h1>
            <p>Start saving electricity today</p>
        </div>

        <% if (request.getAttribute("error") != null) { %>
        <div class="alert alert-error">⚠️ <%= request.getAttribute("error") %></div>
        <% } %>

        <form action="<%= request.getContextPath() %>/register" method="post">
            <div class="form-group">
                <label class="form-label">👤 Full Name</label>
                <input type="text" name="fullName" class="form-control" placeholder="Rahul Sharma" required autofocus>
            </div>
            <div class="form-grid">
                <div class="form-group">
                    <label class="form-label">📧 Email</label>
                    <input type="email" name="email" class="form-control" placeholder="you@example.com" required>
                </div>
                <div class="form-group">
                    <label class="form-label">📱 Phone</label>
                    <input type="tel" name="phone" class="form-control" placeholder="9900000000">
                </div>
            </div>
            <div class="form-group">
                <label class="form-label">🏙️ City</label>
                <select name="city" class="form-control">
                    <option value="Bangalore">Bangalore</option>
                    <option value="Mumbai">Mumbai</option>
                    <option value="Delhi">Delhi</option>
                    <option value="Hyderabad">Hyderabad</option>
                    <option value="Chennai">Chennai</option>
                    <option value="Pune">Pune</option>
                    <option value="Kolkata">Kolkata</option>
                    <option value="Other">Other</option>
                </select>
            </div>
            <div class="form-grid">
                <div class="form-group">
                    <label class="form-label">🔒 Password</label>
                    <input type="password" name="password" id="pwd" class="form-control" placeholder="Min 6 chars" required>
                </div>
                <div class="form-group">
                    <label class="form-label">🔒 Confirm Password</label>
                    <input type="password" name="confirmPassword" id="cpwd" class="form-control" placeholder="Repeat password" required>
                </div>
            </div>
            <div id="pwdMsg" style="font-size:12px; margin-bottom:12px; display:none;"></div>

            <button type="submit" class="btn btn-primary w-full" style="justify-content:center; padding:12px;">
                🚀 Create My Account
            </button>
        </form>

        <div style="text-align:center; margin-top:20px;">
            <span style="font-size:13px; color:var(--text-muted);">Already have an account?</span>
            <a href="<%= request.getContextPath() %>/login" class="btn btn-outline btn-sm" style="margin-left:8px;">Login</a>
        </div>
    </div>
</div>
<script>
    const pwd = document.getElementById('pwd');
    const cpwd = document.getElementById('cpwd');
    const msg = document.getElementById('pwdMsg');
    function checkPwd() {
        if (cpwd.value.length === 0) { msg.style.display='none'; return; }
        msg.style.display = 'block';
        if (pwd.value === cpwd.value) {
            msg.textContent = '✅ Passwords match';
            msg.style.color = '#10b981';
        } else {
            msg.textContent = '❌ Passwords do not match';
            msg.style.color = '#ef4444';
        }
    }
    cpwd.addEventListener('input', checkPwd);
    pwd.addEventListener('input', checkPwd);
</script>
</body>
</html>
