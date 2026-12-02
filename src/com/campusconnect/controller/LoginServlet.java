package com.campusconnect.controller;

import com.campusconnect.dao.UserDAO;
import com.campusconnect.model.User;
import com.campusconnect.util.PasswordUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String email = req.getParameter("email");
        String password = req.getParameter("password");

        if (email == null || password == null || email.isBlank() || password.isBlank()) {
            req.setAttribute("error", "Email aur password dono zaroori hain.");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
            return;
        }

        try {
            String hashed = PasswordUtil.hashPassword(password);
            User user = userDAO.authenticate(email, hashed);

            if (user == null) {
                req.setAttribute("error", "Invalid email ya password.");
                req.getRequestDispatcher("/login.jsp").forward(req, resp);
                return;
            }

            if ("RECRUITER".equals(user.getRole()) && !user.isApproved()) {
                req.setAttribute("error", "Aapka company account abhi Admin approval ka wait kar raha hai.");
                req.getRequestDispatcher("/login.jsp").forward(req, resp);
                return;
            }

            HttpSession oldSession = req.getSession(false);
            if (oldSession != null) {
                oldSession.invalidate();
            }
            HttpSession session = req.getSession(true);
            session.setMaxInactiveInterval(30 * 60);
            session.setAttribute("user", user);
            session.setAttribute("role", user.getRole());

            switch (user.getRole()) {
                case "ADMIN":
                    resp.sendRedirect(req.getContextPath() + "/admin-dashboard.jsp");
                    break;
                case "RECRUITER":
                    resp.sendRedirect(req.getContextPath() + "/recruiter-dashboard.jsp");
                    break;
                default:
                    resp.sendRedirect(req.getContextPath() + "/student-dashboard.jsp");
                    break;
            }
        } catch (Exception e) {
            throw new ServletException("Login failed due to system error", e);
        }
    }
}
