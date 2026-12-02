<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*, com.campusconnect.model.*, com.campusconnect.dao.*" %>
<%
  User currentUser = (User) session.getAttribute("user");
  if (currentUser == null || !"STUDENT".equals(currentUser.getRole())) {
      response.sendRedirect(request.getContextPath() + "/login.jsp");
      return;
  }
  JobDAO jobDAO = new JobDAO();
  UserDAO userDAO = new UserDAO();
  ApplicationDAO appDAO = new ApplicationDAO();

  String q = request.getParameter("q");
  String loc = request.getParameter("loc");
  String skill = request.getParameter("skill");

  List<Job> jobs = jobDAO.searchApprovedJobs(q, loc, skill, 20, 0);
  int studentId = userDAO.getStudentIdByUserId(currentUser.getUserId());
  List<Application> myApps = appDAO.getApplicationsByStudent(studentId);
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <title>Student Dashboard – CampusConnect</title>
  <link rel="stylesheet" href="assets/css/style.css" />
</head>
<body>
  <nav class="navbar">
    <div class="container nav-inner">
      <a class="brand" href="index.html">CampusConnect</a>
      <div style="display:flex; gap:10px; align-items:center;">
        <span>Hi, <strong><%= currentUser.getFullName() %></strong></span>
        <button class="btn" type="button" onclick="toggleTheme()">Theme</button>
        <a class="btn" href="<%= request.getContextPath() %>/logout">Logout</a>
      </div>
    </div>
  </nav>

  <div class="container" style="padding:32px 20px;">
    <h2>Available Jobs & Internships</h2>
    <form class="card" method="get" style="margin:16px 0 28px; display:grid; grid-template-columns:repeat(auto-fit,minmax(180px,1fr)); gap:12px;">
      <input type="text" name="q" value="<%= q != null ? q : "" %>" placeholder="Role or company..." style="margin:0;" />
      <input type="text" name="loc" value="<%= loc != null ? loc : "" %>" placeholder="Location..." style="margin:0;" />
      <input type="text" name="skill" value="<%= skill != null ? skill : "" %>" placeholder="Skill (e.g. Java)..." style="margin:0;" />
      <button class="btn btn-primary" type="submit">Filter Jobs</button>
    </form>

    <div class="grid grid-3" style="margin-bottom:36px;">
      <% for (Job j : jobs) { %>
        <div class="card">
          <span class="badge"><%= j.getJobType() %></span>
          <h3 style="margin:10px 0 4px;"><%= j.getTitle() %></h3>
          <p style="color:var(--muted);"><%= j.getCompanyName() %> • <%= j.getLocation() %></p>
          <p style="margin:8px 0;"><strong>CTC / Stipend:</strong> <%= j.getSalaryLpa() %></p>
          <p style="font-size:0.9rem; color:var(--muted); margin-bottom:14px;"><strong>Skills:</strong> <%= j.getRequiredSkills() %></p>
          <form action="<%= request.getContextPath() %>/student/apply" method="post">
            <input type="hidden" name="jobId" value="<%= j.getJobId() %>" />
            <button class="btn btn-primary" type="submit">Apply Now</button>
          </form>
        </div>
      <% } %>
    </div>

    <h3>My Applications (<%= myApps.size() %>)</h3>
    <div class="card" style="margin-top:12px; overflow-x:auto;">
      <table>
        <thead>
          <tr>
            <th>Role</th>
            <th>Company</th>
            <th>Status</th>
            <th>Applied Date</th>
          </tr>
        </thead>
        <tbody>
          <% for (Application a : myApps) { %>
            <tr>
              <td><%= a.getJobTitle() %></td>
              <td><%= a.getCompanyName() %></td>
              <td><span class="badge"><%= a.getStatus() %></span></td>
              <td><%= a.getAppliedAt() %></td>
            </tr>
          <% } %>
        </tbody>
      </table>
    </div>
  </div>
  <script src="assets/js/app.js"></script>
</body>
</html>
