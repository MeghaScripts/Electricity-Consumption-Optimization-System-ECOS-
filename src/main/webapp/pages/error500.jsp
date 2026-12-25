<%@ page contentType="text/html;charset=UTF-8" isErrorPage="true" %>
<!DOCTYPE html>
<html lang="en">
<head><meta charset="UTF-8"><title>ECOS — Server Error</title>
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css"></head>
<body>
<div class="auth-page">
    <div style="text-align:center;">
        <div style="font-size:80px;margin-bottom:16px;">⚠️</div>
        <h1 style="font-size:48px;font-weight:800;color:#ef4444;">500</h1>
        <div style="font-size:18px;font-weight:700;margin-bottom:8px;">Server Error</div>
        <div style="color:var(--text-muted);margin-bottom:24px;">Something went wrong. Please try again.</div>
        <a href="<%= request.getContextPath() %>/dashboard" class="btn btn-primary">🏠 Back to Dashboard</a>
    </div>
</div>
</body></html>
