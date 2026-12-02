package com.campusconnect.dao;

import com.campusconnect.model.User;
import com.campusconnect.util.DBConnection;

import java.sql.*;

public class UserDAO {

    public User authenticate(String email, String passwordHash) throws SQLException {
        String sql = "SELECT user_id, full_name, email, password_hash, role, is_approved, created_at " +
                     "FROM users WHERE email = ? AND password_hash = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email.trim().toLowerCase());
            ps.setString(2, passwordHash);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    User u = new User();
                    u.setUserId(rs.getInt("user_id"));
                    u.setFullName(rs.getString("full_name"));
                    u.setEmail(rs.getString("email"));
                    u.setPasswordHash(rs.getString("password_hash"));
                    u.setRole(rs.getString("role"));
                    u.setApproved(rs.getInt("is_approved") == 1);
                    u.setCreatedAt(rs.getTimestamp("created_at"));
                    return u;
                }
            }
        }
        return null;
    }

    public boolean emailExists(String email) throws SQLException {
        String sql = "SELECT 1 FROM users WHERE email = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email.trim().toLowerCase());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public int registerStudent(User user, String rollNumber, String branch, int gradYear, double cgpa, String phone, String skills) throws SQLException {
        String insertUser = "INSERT INTO users (full_name, email, password_hash, role, is_approved) VALUES (?, ?, ?, 'STUDENT', 1)";
        String insertStudent = "INSERT INTO students (user_id, roll_number, branch, graduation_year, cgpa, phone, skills) VALUES (?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                int userId;
                try (PreparedStatement psUser = conn.prepareStatement(insertUser, Statement.RETURN_GENERATED_KEYS)) {
                    psUser.setString(1, user.getFullName());
                    psUser.setString(2, user.getEmail().toLowerCase());
                    psUser.setString(3, user.getPasswordHash());
                    psUser.executeUpdate();
                    try (ResultSet keys = psUser.getGeneratedKeys()) {
                        if (!keys.next()) throw new SQLException("Failed to create user ID");
                        userId = keys.getInt(1);
                    }
                }

                try (PreparedStatement psStu = conn.prepareStatement(insertStudent)) {
                    psStu.setInt(1, userId);
                    psStu.setString(2, rollNumber);
                    psStu.setString(3, branch);
                    psStu.setInt(4, gradYear);
                    psStu.setDouble(5, cgpa);
                    psStu.setString(6, phone);
                    psStu.setString(7, skills);
                    psStu.executeUpdate();
                }

                conn.commit();
                return userId;
            } catch (SQLException ex) {
                conn.rollback();
                throw ex;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    public int registerRecruiter(User user, String companyName, String industry, String website, String hq, String description) throws SQLException {
        String insertUser = "INSERT INTO users (full_name, email, password_hash, role, is_approved) VALUES (?, ?, ?, 'RECRUITER', 0)";
        String insertCompany = "INSERT INTO companies (user_id, company_name, industry, website, headquarters, description, approval_status) VALUES (?, ?, ?, ?, ?, ?, 'PENDING')";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                int userId;
                try (PreparedStatement psUser = conn.prepareStatement(insertUser, Statement.RETURN_GENERATED_KEYS)) {
                    psUser.setString(1, user.getFullName());
                    psUser.setString(2, user.getEmail().toLowerCase());
                    psUser.setString(3, user.getPasswordHash());
                    psUser.executeUpdate();
                    try (ResultSet keys = psUser.getGeneratedKeys()) {
                        if (!keys.next()) throw new SQLException("Failed to create recruiter user ID");
                        userId = keys.getInt(1);
                    }
                }

                try (PreparedStatement psComp = conn.prepareStatement(insertCompany)) {
                    psComp.setInt(1, userId);
                    psComp.setString(2, companyName);
                    psComp.setString(3, industry);
                    psComp.setString(4, website);
                    psComp.setString(5, hq);
                    psComp.setString(6, description);
                    psComp.executeUpdate();
                }

                conn.commit();
                return userId;
            } catch (SQLException ex) {
                conn.rollback();
                throw ex;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    public int getStudentIdByUserId(int userId) throws SQLException {
        String sql = "SELECT student_id FROM students WHERE user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt("student_id") : -1;
            }
        }
    }

    public int getCompanyIdByUserId(int userId) throws SQLException {
        String sql = "SELECT company_id FROM companies WHERE user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt("company_id") : -1;
            }
        }
    }
}
