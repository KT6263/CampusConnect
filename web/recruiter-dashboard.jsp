<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.campusconnect.model.*" %>
<%
  User currentUser = (User) session.getAttribute("user");
  if (currentUser == null || !"RECRUITER".equals(currentUser.getRole())) {
      response.sendRedirect(request.getContextPath() + "/login.jsp");
      return;
  }
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <title>Recruiter Dashboard – CampusConnect</title>
  <link rel="stylesheet" href="assets/css/style.css" />
</head>
<body>
  <nav class="navbar">
    <div class="container nav-inner">
      <a class="brand" href="index.html">CampusConnect</a>
      <div style="display:flex; gap:10px; align-items:center;">
        <span>Recruiter: <strong><%= currentUser.getFullName() %></strong></span>
        <button class="btn" type="button" onclick="toggleTheme()">Theme</button>
        <a class="btn" href="<%= request.getContextPath() %>/logout">Logout</a>
      </div>
    </div>
  </nav>

  <div class="container" style="padding:32px 20px; max-width:760px;">
    <h2>Post a New Job / Internship</h2>
    <% if ("1".equals(request.getParameter("jobPosted"))) { %>
      <p style="color:#4ade80; margin:10px 0;">Job submitted for Admin approval!</p>
    <% } %>

    <form class="card" action="<%= request.getContextPath() %>/recruiter/post-job" method="post" style="margin-top:16px;">
      <label>Job Title</label>
      <input type="text" name="title" required placeholder="Backend Java Developer" />

      <label>Job Type</label>
      <select name="jobType">
        <option value="FULL_TIME">FULL_TIME</option>
        <option value="INTERNSHIP">INTERNSHIP</option>
      </select>

      <label>Location</label>
      <input type="text" name="location" required placeholder="Bengaluru" />

      <label>Salary / Stipend</label>
      <input type="text" name="salaryLpa" required placeholder="8.5 LPA" />

      <label>Required Skills</label>
      <input type="text" name="requiredSkills" required placeholder="Java, Servlets, JSP, MySQL" />

      <label>Application Deadline</label>
      <input type="date" name="deadline" required />

      <label>Job Description</label>
      <textarea name="description" rows="4" required></textarea>

      <button class="btn btn-primary" type="submit">Submit Job Posting</button>
    </form>
  </div>
  <script src="assets/js/app.js"></script>
</body>
</html>
