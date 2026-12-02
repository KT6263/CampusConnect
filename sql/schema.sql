CREATE DATABASE IF NOT EXISTS campusconnect CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE campusconnect;

CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(120) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('STUDENT', 'RECRUITER', 'ADMIN') NOT NULL,
    is_approved TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_users_email (email),
    INDEX idx_users_role (role)
);

CREATE TABLE students (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL UNIQUE,
    roll_number VARCHAR(50) NOT NULL UNIQUE,
    branch VARCHAR(100) NOT NULL,
    graduation_year INT NOT NULL,
    cgpa DECIMAL(4,2) DEFAULT 0.00,
    phone VARCHAR(20),
    skills TEXT,
    projects TEXT,
    certifications TEXT,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_student_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE companies (
    company_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL UNIQUE,
    company_name VARCHAR(150) NOT NULL,
    industry VARCHAR(100),
    website VARCHAR(200),
    headquarters VARCHAR(120),
    description TEXT,
    approval_status ENUM('PENDING', 'APPROVED', 'REJECTED') NOT NULL DEFAULT 'PENDING',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_company_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_company_status (approval_status)
);

CREATE TABLE jobs (
    job_id INT AUTO_INCREMENT PRIMARY KEY,
    company_id INT NOT NULL,
    title VARCHAR(150) NOT NULL,
    job_type ENUM('FULL_TIME', 'INTERNSHIP') NOT NULL DEFAULT 'FULL_TIME',
    location VARCHAR(120) NOT NULL,
    salary_lpa VARCHAR(60) NOT NULL,
    required_skills TEXT NOT NULL,
    description TEXT NOT NULL,
    deadline DATE NOT NULL,
    approval_status ENUM('PENDING', 'APPROVED', 'REJECTED') NOT NULL DEFAULT 'PENDING',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_job_company FOREIGN KEY (company_id) REFERENCES companies(company_id) ON DELETE CASCADE,
    INDEX idx_jobs_location (location),
    INDEX idx_jobs_approval (approval_status)
);

CREATE TABLE resumes (
    resume_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL UNIQUE,
    file_name VARCHAR(255) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    file_size_kb INT NOT NULL,
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_resume_student FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE
);

CREATE TABLE applications (
    application_id INT AUTO_INCREMENT PRIMARY KEY,
    job_id INT NOT NULL,
    student_id INT NOT NULL,
    status ENUM('APPLIED', 'SHORTLISTED', 'SELECTED', 'REJECTED') NOT NULL DEFAULT 'APPLIED',
    applied_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_app_job FOREIGN KEY (job_id) REFERENCES jobs(job_id) ON DELETE CASCADE,
    CONSTRAINT fk_app_student FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
    CONSTRAINT uq_job_student UNIQUE (job_id, student_id),
    INDEX idx_app_status (status)
);

CREATE TABLE interviews (
    interview_id INT AUTO_INCREMENT PRIMARY KEY,
    application_id INT NOT NULL,
    interview_date DATETIME NOT NULL,
    mode ENUM('ONLINE', 'ON_CAMPUS', 'TELEPHONIC') NOT NULL DEFAULT 'ONLINE',
    meeting_link_or_venue VARCHAR(255) NOT NULL,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_interview_app FOREIGN KEY (application_id) REFERENCES applications(application_id) ON DELETE CASCADE
);

CREATE TABLE placement_drives (
    drive_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(180) NOT NULL,
    drive_date DATE NOT NULL,
    venue VARCHAR(180) NOT NULL,
    eligible_branches VARCHAR(255),
    min_cgpa DECIMAL(4,2) DEFAULT 0.00,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE notifications (
    notification_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    message VARCHAR(500) NOT NULL,
    is_read TINYINT(1) NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_notif_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_notif_user_read (user_id, is_read)
);

-- Sample Data (Password for all: Pass@123)
-- SHA-256 of "Pass@123" = 94b6b512257c3a32455779748b4aa5bc2e19c418007655e76a61313c4f976542
INSERT INTO users (full_name, email, password_hash, role, is_approved) VALUES
('Dr. Rajesh Sharma', 'admin@campusconnect.edu', '94b6b512257c3a32455779748b4aa5bc2e19c418007655e76a61313c4f976542', 'ADMIN', 1),
('Aarav Mehta', 'aarav.student@campusconnect.edu', '94b6b512257c3a32455779748b4aa5bc2e19c418007655e76a61313c4f976542', 'STUDENT', 1),
('Priya Nair', 'priya.student@campusconnect.edu', '94b6b512257c3a32455779748b4aa5bc2e19c418007655e76a61313c4f976542', 'STUDENT', 1),
('Neha Kapoor', 'hr@nexacore.io', '94b6b512257c3a32455779748b4aa5bc2e19c418007655e76a61313c4f976542', 'RECRUITER', 1),
('Vikramaditya Rao', 'talent@cloudscale.in', '94b6b512257c3a32455779748b4aa5bc2e19c418007655e76a61313c4f976542', 'RECRUITER', 1);

INSERT INTO students (user_id, roll_number, branch, graduation_year, cgpa, phone, skills, projects, certifications) VALUES
(2, 'BT22CS014', 'Computer Science & Engineering', 2026, 8.75, '9876543210', 'Java, Servlets, JSP, MySQL, HTML5, CSS3, JavaScript, Git', 'CampusConnect Placement Portal; Distributed Task Queue in Java', 'Oracle Certified Associate, Java SE'),
(3, 'BT22IT029', 'Information Technology', 2026, 9.10, '9876543211', 'Java, SQL, Data Structures, REST APIs, Docker, Linux', 'Smart Traffic Analytics System; Cloud Expense Tracker', 'AWS Cloud Practitioner');

INSERT INTO companies (user_id, company_name, industry, website, headquarters, description, approval_status) VALUES
(4, 'NexaCore Technologies', 'Enterprise Software', 'https://nexacore.io', 'Bengaluru', 'Building high-throughput backend and cloud platforms.', 'APPROVED'),
(5, 'CloudScale Systems', 'Cloud & DevOps', 'https://cloudscale.in', 'Hyderabad', 'Scalable infrastructure and analytics solutions.', 'APPROVED');

INSERT INTO jobs (company_id, title, job_type, location, salary_lpa, required_skills, description, deadline, approval_status) VALUES
(1, 'Software Engineer (Java Backend)', 'FULL_TIME', 'Bengaluru', '9.5 LPA', 'Java, Servlets, JDBC, MySQL, SQL', 'Develop and maintain core enterprise web services and database modules.', '2026-12-31', 'APPROVED'),
(1, 'Full Stack Web Developer Intern', 'INTERNSHIP', 'Remote / Indore', '35,000 / mo', 'HTML5, CSS3, JavaScript, Java, MySQL', '6-month paid internship working on responsive portals and internal tools.', '2026-12-25', 'APPROVED'),
(2, 'Associate Platform Engineer', 'FULL_TIME', 'Hyderabad', '11.0 LPA', 'Java, Linux, SQL, Networking', 'Work on high-availability platform services and automated monitoring.', '2027-01-15', 'APPROVED');

INSERT INTO resumes (student_id, file_name, file_path, file_size_kb) VALUES
(1, 'Aarav_Mehta_Resume.pdf', '/uploads/resumes/aarav_mehta_resume.pdf', 245),
(2, 'Priya_Nair_Resume.pdf', '/uploads/resumes/priya_nair_resume.pdf', 310);

INSERT INTO applications (job_id, student_id, status) VALUES
(1, 1, 'SHORTLISTED'),
(2, 1, 'APPLIED'),
(3, 2, 'SELECTED');

INSERT INTO interviews (application_id, interview_date, mode, meeting_link_or_venue, notes) VALUES
(1, '2026-12-10 10:30:00', 'ONLINE', 'https://meet.google.com/nexa-java-round1', 'Technical round focusing on Core Java, JDBC, and SQL joins.');

INSERT INTO placement_drives (title, drive_date, venue, eligible_branches, min_cgpa, description) VALUES
('Annual B.Tech Campus Placement Drive 2026-27', '2026-12-18', 'Main Auditorium & Seminar Hall A', 'CSE, IT, ECE', 7.00, 'On-campus recruitment drive featuring top product and service companies.');

INSERT INTO notifications (user_id, message, is_read) VALUES
(2, 'You have been SHORTLISTED for Software Engineer (Java Backend) at NexaCore Technologies.', 0),
(2, 'Interview scheduled for NexaCore Technologies on 2026-12-10 10:30:00.', 0),
(3, 'Congratulations! Your status for Associate Platform Engineer is now SELECTED.', 0);
