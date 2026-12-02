<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.campusconnect.model.*, com.campusconnect.util.DBConnection, java.sql.*" %>
<%
  User currentUser = (User) session.getAttribute("user");
  if (currentUser == null || !"ADMIN".equals(currentUser.getRole())) {
      response.sendRedirect(request.getContextPath() + "/login.jsp");
      return;
  }

  String action = request.getParameter("action");
  String idParam = request.getParameter("id");
  if (action != null && idParam != null) {
      int id = Integer.parseInt(idParam);
      try (Connection conn = DBConnection.getConnection()) {
          if ("approveCompany".equals(action)) {
              try (PreparedStatement ps = conn.prepareStatement("UPDATE companies SET approval_status = 'APPROVED' WHERE company_id = ?")) {
                  ps.setInt(1, id);
                  ps.executeUpdate();
              }
              try (PreparedStatement ps2 = conn.prepareStatement("UPDATE users SET is_approved = 1 WHERE user_id = (SELECT user_id FROM companies WHERE company_id = ?)")) {
                  ps2.setInt(1, id);
                  ps2.executeUpdate();
              }
          } else if ("approveJob".equals(action)) {
              try (PreparedStatement ps = conn.prepareStatement("UPDATE jobs SET approval_status = 'APPROVED' WHERE job_id = ?")) {
                  ps.setInt(1, id);
                  ps.executeUpdate();
              }
          }
      }
  }

  int totalStudents = 0, totalCompanies = 0, totalJobs = 0, totalSelected = 0;
  try (Connection conn = DBConnection.getConnection();
       Statement st = conn.createStatement()) {
      try (ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM students")) { if (rs.next()) totalStudents = rs.getInt(1); }
      try (ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM companies")) { if (rs.next()) totalCompanies = rs.getInt(1); }
      try (ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM jobs")) { if (rs.next()) totalJobs = rs.getInt(1); }
      try (ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM applications WHERE status = 'SELECTED'")) { if (rs.next()) totalSelected = rs.getInt(1); }
  }
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <title>Admin Dashboard – CampusConnect</title>
  <link rel="stylesheet" href="assets/css/style.css" />
</head>
<body>
  <nav class="navbar">
    <div class="container nav-inner">
      <a class="brand" href="index.html">CampusConnect</a>
      <div style="display:flex; gap:10px; align-items:center;">
        <span>Admin: <strong><%= currentUser.getFullName() %></strong></span>
        <button class="btn" type="button" onclick="toggleTheme()">Theme</button>
        <a class="btn" href="<%= request.getContextPath() %>/logout">Logout</a>
      </div>
    </div>
  </nav>

  <div class="container" style="padding:32px 20px;">
    <h2>Placement Admin Overview</h2>
    <div class="grid grid-3" style="grid-template-columns:repeat(auto-fit,minmax(200px,1fr)); margin:18px 0 32px;">
      <div class="card"><h3><%= totalStudents %></h3><p style="color:var(--muted);">Registered Students</p></div>
      <div class="card"><h3><%= totalCompanies %></h3><p style="color:var(--muted);">Companies</p></div>
      <div class="card"><h3><%= totalJobs %></h3><p style="color:var(--muted);">Job Postings</p></div>
      <div class="card"><h3><%= totalSelected %></h3><p style="color:var(--muted);">Total Selected</p></div>
    </div>

    <h3>Pending Companies</h3>
    <div class="card" style="margin:12px 0 28px; overflow-x:auto;">
      <table>
        <thead><tr><th>Company</th><th>Industry</th><th>Location</th><th>Action</th></tr></thead>
        <tbody>
        <%
          try (Connection conn = DBConnection.getConnection();
               PreparedStatement ps = conn.prepareStatement("SELECT * FROM companies WHERE approval_status = 'PENDING'");
               ResultSet rs = ps.executeQuery()) {
              while (rs.next()) {
        %>
          <tr>
            <td><%= rs.getString("company_name") %></td>
            <td><%= rs.getString("industry") %></td>
            <td><%= rs.getString("headquarters") %></td>
            <td><a class="btn btn-primary" href="admin-dashboard.jsp?action=approveCompany&id=<%= rs.getInt("company_id") %>">Approve</a></td>
          </tr>
        <%
              }
          }
        %>
        </tbody>
      </table>
    </div>

    <h3>Pending Job Approvals</h3>
    <div class="card" style="margin-top:12px; overflow-x:auto;">
      <table>
        <thead><tr><th>Job Title</th><th>Type</th><th>CTC</th><th>Action</th></tr></thead>
        <tbody>
        <%
          try (Connection conn = DBConnection.getConnection();
               PreparedStatement ps = conn.prepareStatement("SELECT * FROM jobs WHERE approval_status = 'PENDING'");
               ResultSet rs = ps.executeQuery()) {
              while (rs.next()) {
        %>
          <tr>
            <td><%= rs.getString("title") %></td>
            <td><%= rs.getString("job_type") %></td>
            <td><%= rs.getString("salary_lpa") %></td>
            <td><a class="btn btn-primary" href="admin-dashboard.jsp?action=approveJob&id=<%= rs.getInt("job_id") %>">Approve</a></td>
          </tr>
        <%
              }
          }
        %>
        </tbody>
      </table>
    </div>
  </div>
  <script src="assets/js/app.js"></script>
</body>
</html>
