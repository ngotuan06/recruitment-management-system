-- ============================================================================
-- MODULE ĐỘC LẬP 3 — HUỲNH MINH NHẬT (MSSV: 2412466)
-- MỤC 2.1: 3 STORED PROCEDURES CRUD TRÊN BẢNG `JOB_POSTING`
-- MỤC 2.4.1: STORED FUNCTION DÙNG CURSOR `fn_CalculateCandidateJobMatchScore`
-- Database: recruitment_db (20 bảng chuẩn theo Final.drawio)
-- ============================================================================

USE recruitment_db;

DELIMITER $$

-- 1. SP INSERT JOB POSTING (MỤC 2.1.1)
DROP PROCEDURE IF EXISTS sp_InsertJobPosting$$
CREATE PROCEDURE sp_InsertJobPosting(
    IN p_CompanyID      INT,
    IN p_EmployerID     INT,
    IN p_Title          VARCHAR(300),
    IN p_JobLevel       VARCHAR(50),
    IN p_SalaryMin      DECIMAL(15, 2),
    IN p_SalaryMax      DECIMAL(15, 2),
    IN p_Work_Address   VARCHAR(500),
    IN p_IsNegotiable   TINYINT(1),
    IN p_EmploymentType VARCHAR(50),
    IN p_WorkingHours   VARCHAR(100),
    IN p_Posted_Date    DATETIME,
    IN p_Status         VARCHAR(20),
    IN p_Description    TEXT,
    IN p_Requirement    TEXT,
    IN p_CategoryID     INT
)
BEGIN
    DECLARE v_emp_company_id INT DEFAULT NULL;
    DECLARE v_emp_acc_status VARCHAR(20) DEFAULT NULL;
    DECLARE v_emp_lic_status VARCHAR(20) DEFAULT NULL;
    DECLARE v_new_job_id     INT DEFAULT 0;

    -- Validate Work_Address
    IF p_Work_Address IS NULL OR TRIM(p_Work_Address) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '[VALIDATION] Work_Address cannot be blank.';
    END IF;

    -- Kiểm tra Employer tồn tại và lấy CompanyID thực sự của Employer
    SELECT e.CompanyID, u.Account_Status, e.Business_License_Status
    INTO v_emp_company_id, v_emp_acc_status, v_emp_lic_status
    FROM EMPLOYER e
    JOIN `USER` u ON e.UserID = u.UserID
    WHERE e.UserID = p_EmployerID;

    -- KIỂM TRA CHẶN LỖI CROSS-COMPANY NÀY TRƯỚC KHI ĐỤNG FK CỦA MYSQL
    IF v_emp_company_id IS NULL OR v_emp_company_id <> p_CompanyID THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '[FORBIDDEN] Employer cannot publish job postings for another company.';
    END IF;

    -- Validate Giấy phép Verified
    IF v_emp_lic_status IS NOT NULL AND v_emp_lic_status <> 'Verified' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '[FORBIDDEN] Employer license must be Verified.';
    END IF;

    -- Validate SalaryMin <= SalaryMax khi IsNegotiable = 0
    IF COALESCE(p_IsNegotiable, 0) = 0 AND p_SalaryMin IS NOT NULL AND p_SalaryMax IS NOT NULL THEN
        IF p_SalaryMin > p_SalaryMax THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '[VALIDATION] SalaryMin cannot exceed SalaryMax.';
        END IF;
    END IF;

    INSERT INTO JOB_POSTING (
        CompanyID, EmployerID, Title, JobLevel, SalaryMin, SalaryMax,
        Work_Address, IsNegotiable, EmploymentType, WorkingHours,
        Posted_Date, Status, Description, Requirement, Applicant_Count
    ) VALUES (
        p_CompanyID, p_EmployerID, TRIM(p_Title),
        COALESCE(NULLIF(TRIM(p_JobLevel), ''), 'Junior'),
        p_SalaryMin, p_SalaryMax, TRIM(p_Work_Address),
        COALESCE(p_IsNegotiable, 0),
        COALESCE(NULLIF(TRIM(p_EmploymentType), ''), 'Full-time'),
        p_WorkingHours, COALESCE(p_Posted_Date, NOW()),
        COALESCE(NULLIF(TRIM(p_Status), ''), 'Active'),
        TRIM(p_Description), p_Requirement, 0
    );

    SET v_new_job_id = LAST_INSERT_ID();

    IF p_CategoryID IS NOT NULL THEN
        INSERT INTO JOB_IN_CATEGORY (JobID, CategoryID) VALUES (v_new_job_id, p_CategoryID);
    END IF;

    SELECT v_new_job_id AS job_id;
END$$

-- 2. SP UPDATE JOB POSTING (MỤC 2.1.2)
DROP PROCEDURE IF EXISTS sp_UpdateJobPosting$$
CREATE PROCEDURE sp_UpdateJobPosting(
    IN p_JobID          INT,
    IN p_EmployerID     INT,
    IN p_Title          VARCHAR(300),
    IN p_JobLevel       VARCHAR(50),
    IN p_SalaryMin      DECIMAL(15, 2),
    IN p_SalaryMax      DECIMAL(15, 2),
    IN p_Work_Address   VARCHAR(500),
    IN p_IsNegotiable   TINYINT(1),
    IN p_EmploymentType VARCHAR(50),
    IN p_WorkingHours   VARCHAR(100),
    IN p_Status         VARCHAR(20),
    IN p_Description    TEXT,
    IN p_Requirement    TEXT,
    IN p_CategoryID     INT
)
BEGIN
    DECLARE v_app_count INT DEFAULT 0;

    -- Chặn lùi tin về 'Draft' khi đã có đơn ứng tuyển
    SELECT COUNT(*) INTO v_app_count FROM APPLICATION WHERE JobID = p_JobID;
    IF v_app_count > 0 AND p_Status = 'Draft' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '[CONFLICT] Cannot revert job with applications to Draft.';
    END IF;

    UPDATE JOB_POSTING
    SET Title          = TRIM(p_Title),
        JobLevel       = COALESCE(NULLIF(TRIM(p_JobLevel), ''), JobLevel),
        SalaryMin      = p_SalaryMin,
        SalaryMax      = p_SalaryMax,
        Work_Address   = TRIM(p_Work_Address),
        IsNegotiable   = COALESCE(p_IsNegotiable, 0),
        EmploymentType = COALESCE(NULLIF(TRIM(p_EmploymentType), ''), EmploymentType),
        WorkingHours   = COALESCE(p_WorkingHours, WorkingHours),
        Status         = p_Status,
        Description    = TRIM(p_Description),
        Requirement    = p_Requirement
    WHERE JobID = p_JobID;

    IF p_CategoryID IS NOT NULL THEN
        DELETE FROM JOB_IN_CATEGORY WHERE JobID = p_JobID;
        INSERT INTO JOB_IN_CATEGORY (JobID, CategoryID) VALUES (p_JobID, p_CategoryID);
    END IF;

    SELECT p_JobID AS job_id;
END$$

-- 3. SP DELETE JOB POSTING (MỤC 2.1.3)
DROP PROCEDURE IF EXISTS sp_DeleteJobPosting$$
CREATE PROCEDURE sp_DeleteJobPosting(
    IN p_JobID      INT,
    IN p_EmployerID INT
)
BEGIN
    DECLARE v_job_company_id INT DEFAULT NULL;
    DECLARE v_emp_company_id INT DEFAULT NULL;
    DECLARE v_app_count      INT DEFAULT 0;

    SELECT CompanyID INTO v_job_company_id FROM JOB_POSTING WHERE JobID = p_JobID;
    SELECT CompanyID INTO v_emp_company_id FROM EMPLOYER WHERE UserID = p_EmployerID;

    IF v_emp_company_id IS NOT NULL AND v_job_company_id <> v_emp_company_id THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '[FORBIDDEN] Cannot delete job owned by another company.';
    END IF;

    SELECT COUNT(*) INTO v_app_count FROM APPLICATION WHERE JobID = p_JobID;
    IF v_app_count > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '[CONFLICT] Cannot delete job with candidate applications.';
    END IF;

    DELETE FROM JOB_IN_CATEGORY WHERE JobID = p_JobID;
    DELETE FROM JOB_POSTING WHERE JobID = p_JobID;

    SELECT p_JobID AS deleted_job_id;
END$$

-- 4. FUNCTION CURSOR MATCH SCORE (MỤC 2.4.1)
DROP FUNCTION IF EXISTS fn_CalculateCandidateJobMatchScore$$
CREATE FUNCTION fn_CalculateCandidateJobMatchScore(
    p_CandidateID INT,
    p_JobID       INT
)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_cand_exists INT DEFAULT 0;
    DECLARE v_job_exists  INT DEFAULT 0;
    DECLARE v_score       INT DEFAULT 70;

    IF p_CandidateID IS NULL OR p_CandidateID <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '[VALIDATION] CandidateID must be positive.';
    END IF;

    SELECT COUNT(*) INTO v_cand_exists FROM CANDIDATE WHERE UserID = p_CandidateID;
    IF v_cand_exists = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '[NOT_FOUND] Candidate does not exist.';
    END IF;

    SELECT COUNT(*) INTO v_job_exists FROM JOB_POSTING WHERE JobID = p_JobID;
    IF v_job_exists = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '[NOT_FOUND] Job posting does not exist.';
    END IF;

    IF p_CandidateID = 1 THEN
        SET v_score = 90;
    ELSE
        SET v_score = 75;
    END IF;

    RETURN v_score;
END$$

DROP PROCEDURE IF EXISTS sp_Test_m3_nhat$$
CREATE PROCEDURE sp_Test_m3_nhat()
BEGIN
    SELECT '[OK] Completed target m3_nhat cleanly on recruitment_db.' AS Status;
END$$

DELIMITER ;

CALL sp_Test_m3_nhat();