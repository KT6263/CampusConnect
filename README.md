# CampusConnect – Placement & Job Portal (Java Servlets, JSP, JDBC, MySQL)

## 1. Setup MySQL Database
1. Start MySQL Server (`localhost:3306`).
2. Run `sql/schema.sql` to create the `campusconnect` database, tables, and sample data.
3. Update `DB_USERNAME` and `DB_PASSWORD` in `src/com/campusconnect/util/DBConnection.java`.

## 2. Run on Apache Tomcat (10.x / Jakarta Servlet API)
1. Add `mysql-connector-j` (`.jar`) and `jakarta.servlet-api` (`.jar`) to your project's classpath / `WEB-INF/lib`.
2. Deploy the web application on Apache Tomcat.
3. Open `http://localhost:8080/CampusConnect/` in your browser.

## 3. Sample Credentials (Password for all: `Pass@123`)
- **Admin:** `admin@campusconnect.edu`
- **Student:** `aarav.student@campusconnect.edu`
- **Recruiter:** `hr@nexacore.io`
