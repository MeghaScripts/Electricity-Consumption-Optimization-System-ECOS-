<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head><meta charset="UTF-8"><title>ECOS — 404</title>
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css"></head>
<body>
<div class="auth-page">
    <div style="text-align:center;">
        <div style="font-size:80px;margin-bottom:16px;">⚡</div>
        <h1 style="font-size:72px;font-weight:800;background:var(--gradient-acc);-webkit-background-clip:text;-webkit-text-fill-color:transparent;background-clip:text;">404</h1>
        <div style="font-size:18px;font-weight:700;margin-bottom:8px;">Page Not Found</div>
        <div style="color:var(--text-muted);margin-bottom:24px;">The energy page you're looking for doesn't exist.</div>
        <a href="<%= request.getContextPath() %>/dashboard" class="btn btn-primary">🏠 Back to Dashboard</a>
    </div>
</div>
</body></html>
