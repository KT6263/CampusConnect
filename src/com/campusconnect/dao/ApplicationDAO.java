package com.campusconnect.dao;

import com.campusconnect.model.Application;
import com.campusconnect.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ApplicationDAO {

    public boolean hasAlreadyApplied(int jobId, int studentId) throws SQLException {
        String sql = "SELECT 1 FROM applications WHERE job_id = ? AND student_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, jobId);
            ps.setInt(2, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public boolean applyToJob(int jobId, int studentId) throws SQLException {
        if (hasAlreadyApplied(jobId, studentId)) {
            return false;
        }
        String sql = "INSERT INTO applications (job_id, student_id, status) VALUES (?, ?, 'APPLIED')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, jobId);
            ps.setInt(2, studentId);
            return ps.executeUpdate() > 0;
        }
    }

    public List<Application> getApplicationsByStudent(int studentId) throws SQLException {
        String sql = "SELECT a.*, j.title AS job_title, c.company_name " +
                     "FROM applications a " +
                     "JOIN jobs j ON a.job_id = j.job_id " +
                     "JOIN companies c ON j.company_id = c.company_id " +
                     "WHERE a.student_id = ? ORDER BY a.applied_at DESC";
        List<Application> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Application app = new Application();
                    app.setApplicationId(rs.getInt("application_id"));
                    app.setJobId(rs.getInt("job_id"));
                    app.setStudentId(rs.getInt("student_id"));
                    app.setJobTitle(rs.getString("job_title"));
                    app.setCompanyName(rs.getString("company_name"));
                    app.setStatus(rs.getString("status"));
                    app.setAppliedAt(rs.getTimestamp("applied_at"));
                    list.add(app);
                }
            }
        }
        return list;
    }

    public boolean updateStatus(int applicationId, String status) throws SQLException {
        String sql = "UPDATE applications SET status = ? WHERE application_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, applicationId);
            return ps.executeUpdate() > 0;
        }
    }
}
