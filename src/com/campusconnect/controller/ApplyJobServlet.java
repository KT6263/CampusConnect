package com.campusconnect.controller;

import com.campusconnect.dao.ApplicationDAO;
import com.campusconnect.dao.UserDAO;
import com.campusconnect.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/student/apply")
public class ApplyJobServlet extends HttpServlet {
    private final UserDAO userDAO = new UserDAO();
    private final ApplicationDAO applicationDAO = new ApplicationDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null || !"STUDENT".equals(user.getRole())) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Only students can apply");
            return;
        }

        try {
            int studentId = userDAO.getStudentIdByUserId(user.getUserId());
            int jobId = Integer.parseInt(req.getParameter("jobId"));

            if (applicationDAO.hasAlreadyApplied(jobId, studentId)) {
                resp.sendRedirect(req.getContextPath() + "/student-dashboard.jsp?msg=duplicate");
                return;
            }

            boolean applied = applicationDAO.applyToJob(jobId, studentId);
            resp.sendRedirect(req.getContextPath() + "/student-dashboard.jsp?msg=" + (applied ? "applied" : "error"));
        } catch (Exception e) {
            throw new ServletException("Error applying to job", e);
        }
    }
}
