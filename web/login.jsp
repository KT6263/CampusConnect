<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Login – CampusConnect</title>
  <link rel="stylesheet" href="assets/css/style.css" />
</head>
<body>
  <nav class="navbar">
    <div class="container nav-inner">
      <a class="brand" href="index.html">CampusConnect</a>
      <button class="btn" type="button" onclick="toggleTheme()">Theme</button>
    </div>
  </nav>

  <div class="container" style="max-width:460px; padding:60px 20px;">
    <div class="card">
      <h2 style="margin-bottom:8px;">Sign In</h2>
      <p style="color:var(--muted); margin-bottom:18px;">Demo Password for sample accounts: <strong>Pass@123</strong></p>

      <% if (request.getAttribute("error") != null) { %>
        <p style="color:#f87171; margin-bottom:12px;"><%= request.getAttribute("error") %></p>
      <% } %>
      <% if (request.getAttribute("message") != null) { %>
        <p style="color:#4ade80; margin-bottom:12px;"><%= request.getAttribute("message") %></p>
      <% } %>

      <form id="loginForm" action="<%= request.getContextPath() %>/login" method="post" onsubmit="return validateAuthForm('loginForm')">
        <label>Email Address</label>
        <input type="email" name="email" required placeholder="aarav.student@campusconnect.edu" />

        <label>Password</label>
        <input type="password" name="password" required placeholder="Enter password" />

        <button class="btn btn-primary" style="width:100%;" type="submit">Login</button>
      </form>

      <div style="margin-top:18px; font-size:0.88rem; color:var(--muted);">
        <div><strong>Student:</strong> aarav.student@campusconnect.edu</div>
        <div><strong>Recruiter:</strong> hr@nexacore.io</div>
        <div><strong>Admin:</strong> admin@campusconnect.edu</div>
      </div>
    </div>
  </div>

  <script src="assets/js/app.js"></script>
</body>
</html>
