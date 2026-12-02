package com.campusconnect.controller;

import com.campusconnect.dao.UserDAO;
import com.campusconnect.model.User;
import com.campusconnect.util.PasswordUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String role = req.getParameter("role");
        String fullName = req.getParameter("fullName");
        String email = req.getParameter("email");
        String password = req.getParameter("password");

        if (fullName == null || email == null || password == null || password.length() < 6) {
            req.setAttribute("error", "Kripya sabhi required fields bharein (password kam se kam 6 characters ka ho).");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }

        try {
            if (userDAO.emailExists(email)) {
                req.setAttribute("error", "Yeh email pehle se registered hai.");
                req.getRequestDispatcher("/register.jsp").forward(req, resp);
                return;
            }

            User user = new User();
            user.setFullName(fullName.trim());
            user.setEmail(email.trim());
            user.setPasswordHash(PasswordUtil.hashPassword(password));

            if ("RECRUITER".equalsIgnoreCase(role)) {
                String companyName = req.getParameter("companyName");
                String industry = req.getParameter("industry");
                String website = req.getParameter("website");
                String hq = req.getParameter("headquarters");
                String description = req.getParameter("description");
                userDAO.registerRecruiter(user, companyName, industry, website, hq, description);
                req.setAttribute("message", "Company registration submitted! Admin approval ke baad login karein.");
            } else {
                String rollNumber = req.getParameter("rollNumber");
                String branch = req.getParameter("branch");
                int gradYear = Integer.parseInt(req.getParameter("graduationYear"));
                double cgpa = Double.parseDouble(req.getParameter("cgpa"));
                String phone = req.getParameter("phone");
                String skills = req.getParameter("skills");
                userDAO.registerStudent(user, rollNumber, branch, gradYear, cgpa, phone, skills);
                req.setAttribute("message", "Student account successfully ban gaya! Ab login karein.");
            }

            req.getRequestDispatcher("/login.jsp").forward(req, resp);
        } catch (Exception e) {
            req.setAttribute("error", "Registration error: " + e.getMessage());
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
        }
    }
}
