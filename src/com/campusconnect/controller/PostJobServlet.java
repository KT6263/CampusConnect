package com.campusconnect.controller;

import com.campusconnect.dao.JobDAO;
import com.campusconnect.dao.UserDAO;
import com.campusconnect.model.Job;
import com.campusconnect.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.Date;

@WebServlet("/recruiter/post-job")
public class PostJobServlet extends HttpServlet {
    private final UserDAO userDAO = new UserDAO();
    private final JobDAO jobDAO = new JobDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null || !"RECRUITER".equals(user.getRole())) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Unauthorized access");
            return;
        }

        try {
            int companyId = userDAO.getCompanyIdByUserId(user.getUserId());
            if (companyId <= 0) {
                resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Company profile not found");
                return;
            }

            Job job = new Job();
            job.setCompanyId(companyId);
            job.setTitle(req.getParameter("title"));
            job.setJobType(req.getParameter("jobType"));
            job.setLocation(req.getParameter("location"));
            job.setSalaryLpa(req.getParameter("salaryLpa"));
            job.setRequiredSkills(req.getParameter("requiredSkills"));
            job.setDescription(req.getParameter("description"));
            job.setDeadline(Date.valueOf(req.getParameter("deadline")));

            jobDAO.createJob(job);
            resp.sendRedirect(req.getContextPath() + "/recruiter-dashboard.jsp?jobPosted=1");
        } catch (Exception e) {
            throw new ServletException("Error posting job", e);
        }
    }
}
