<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Register – CampusConnect</title>
  <link rel="stylesheet" href="assets/css/style.css" />
</head>
<body>
  <nav class="navbar">
    <div class="container nav-inner">
      <a class="brand" href="index.html">CampusConnect</a>
      <a class="btn" href="login.jsp">Login</a>
    </div>
  </nav>

  <div class="container" style="max-width:580px; padding:48px 20px;">
    <div class="card">
      <h2 style="margin-bottom:14px;">Create Account</h2>

      <% if (request.getAttribute("error") != null) { %>
        <p style="color:#f87171; margin-bottom:12px;"><%= request.getAttribute("error") %></p>
      <% } %>

      <form id="regForm" action="<%= request.getContextPath() %>/register" method="post" onsubmit="return validateAuthForm('regForm')">
        <label>Account Role</label>
        <select id="roleSelect" name="role" onchange="switchRoleFields()">
          <option value="STUDENT">Student</option>
          <option value="RECRUITER">Recruiter / Company</option>
        </select>

        <label>Full Name</label>
        <input type="text" name="fullName" required />

        <label>Email</label>
        <input type="email" name="email" required />

        <label>Password (min 6 chars)</label>
        <input type="password" name="password" minlength="6" required />

        <div id="studentFields">
          <label>Roll Number</label>
          <input type="text" name="rollNumber" placeholder="BT22CS050" />
          <label>Branch</label>
          <input type="text" name="branch" placeholder="Computer Science & Engineering" />
          <label>Graduation Year</label>
          <input type="number" name="graduationYear" value="2026" />
          <label>CGPA</label>
          <input type="number" step="0.01" name="cgpa" value="8.0" />
          <label>Phone</label>
          <input type="text" name="phone" />
          <label>Skills</label>
          <input type="text" name="skills" placeholder="Java, SQL, HTML, CSS, JS" />
        </div>

        <div id="recruiterFields" style="display:none;">
          <label>Company Name</label>
          <input type="text" name="companyName" />
          <label>Industry</label>
          <input type="text" name="industry" />
          <label>Website</label>
          <input type="text" name="website" />
          <label>Headquarters</label>
          <input type="text" name="headquarters" />
          <label>Description</label>
          <textarea name="description" rows="3"></textarea>
        </div>

        <button class="btn btn-primary" style="width:100%;" type="submit">Register</button>
      </form>
    </div>
  </div>

  <script src="assets/js/app.js"></script>
  <script>
    function switchRoleFields() {
      const role = document.getElementById("roleSelect").value;
      document.getElementById("studentFields").style.display = role === "STUDENT" ? "block" : "none";
      document.getElementById("recruiterFields").style.display = role === "RECRUITER" ? "block" : "none";
    }
  </script>
</body>
</html>
