package com.campusconnect.dao;

import com.campusconnect.model.Job;
import com.campusconnect.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class JobDAO {

    public List<Job> searchApprovedJobs(String keyword, String location, String skill, int limit, int offset) throws SQLException {
        StringBuilder sql = new StringBuilder(
            "SELECT j.*, c.company_name FROM jobs j " +
            "JOIN companies c ON j.company_id = c.company_id " +
            "WHERE j.approval_status = 'APPROVED' AND c.approval_status = 'APPROVED' "
        );
        List<Object> params = new ArrayList<>();

        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append("AND (j.title LIKE ? OR c.company_name LIKE ? OR j.description LIKE ?) ");
            String kw = "%" + keyword.trim() + "%";
            params.add(kw);
            params.add(kw);
            params.add(kw);
        }
        if (location != null && !location.trim().isEmpty() && !"ALL".equalsIgnoreCase(location.trim())) {
            sql.append("AND j.location LIKE ? ");
            params.add("%" + location.trim() + "%");
        }
        if (skill != null && !skill.trim().isEmpty()) {
            sql.append("AND j.required_skills LIKE ? ");
            params.add("%" + skill.trim() + "%");
        }

        sql.append("ORDER BY j.created_at DESC LIMIT ? OFFSET ?");
        params.add(limit);
        params.add(offset);

        List<Job> jobs = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    jobs.add(mapRow(rs));
                }
            }
        }
        return jobs;
    }

    public boolean createJob(Job job) throws SQLException {
        String sql = "INSERT INTO jobs (company_id, title, job_type, location, salary_lpa, required_skills, description, deadline, approval_status) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'PENDING')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, job.getCompanyId());
            ps.setString(2, job.getTitle());
            ps.setString(3, job.getJobType());
            ps.setString(4, job.getLocation());
            ps.setString(5, job.getSalaryLpa());
            ps.setString(6, job.getRequiredSkills());
            ps.setString(7, job.getDescription());
            ps.setDate(8, job.getDeadline());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean updateJobApproval(int jobId, String status) throws SQLException {
        String sql = "UPDATE jobs SET approval_status = ? WHERE job_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, jobId);
            return ps.executeUpdate() > 0;
        }
    }

    private Job mapRow(ResultSet rs) throws SQLException {
        Job job = new Job();
        job.setJobId(rs.getInt("job_id"));
        job.setCompanyId(rs.getInt("company_id"));
        job.setCompanyName(rs.getString("company_name"));
        job.setTitle(rs.getString("title"));
        job.setJobType(rs.getString("job_type"));
        job.setLocation(rs.getString("location"));
        job.setSalaryLpa(rs.getString("salary_lpa"));
        job.setRequiredSkills(rs.getString("required_skills"));
        job.setDescription(rs.getString("description"));
        job.setDeadline(rs.getDate("deadline"));
        job.setApprovalStatus(rs.getString("approval_status"));
        return job;
    }
}
