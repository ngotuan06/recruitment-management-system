-- ============================================================================
-- MODULE ĐỘC LẬP 2 — NGUYỄN HOÀI NAM (MSSV: 2452788)
-- MỤC 2.2.1: TRIGGER KIỂM TRA RÀNG BUỘC NGHIỆP VỤ LIÊN BẢNG TRÊN `APPLICATION`
-- Database: recruitment_db (20 bảng chuẩn theo Final.drawio — sql_base/01_schema_chot.sql)
-- ============================================================================

USE recruitment_db;

DELIMITER $$

-- Trigger 1: BEFORE INSERT ON APPLICATION
DROP TRIGGER IF EXISTS trg_2_2_1_application_before_insert$$
CREATE TRIGGER trg_2_2_1_application_before_insert
BEFORE INSERT ON APPLICATION
FOR EACH ROW
BEGIN
    DECLARE v_job_status VARCHAR(20);
    DECLARE v_applicant_cand_id INT;
    DECLARE v_active_app_count INT;

    -- 1. Kiểm tra tin tuyển dụng phải đang ở trạng thái 'Active'
    SELECT Status INTO v_job_status 
    FROM JOB_POSTING 
    WHERE JobID = NEW.JobID;
    
    IF v_job_status IS NULL OR v_job_status <> 'Active' THEN
        SIGNAL SQLSTATE '45000' 
            SET MESSAGE_TEXT = '[FORBIDDEN] Ung vien chi duoc nop don vao tin tuyen dung dang Active!';
    END IF;

    -- 2. Lấy CandidateID từ bảng RESUME dựa trên ResumeID nộp
    SELECT CandidateID INTO v_applicant_cand_id 
    FROM RESUME 
    WHERE ResumeID = NEW.ResumeID;
    
    IF v_applicant_cand_id IS NULL THEN
        SIGNAL SQLSTATE '45000' 
            SET MESSAGE_TEXT = '[NOT_FOUND] ResumeID khong ton tai trong he thong!';
    END IF;

    -- 3. Kiểm tra ứng viên (thông qua CandidateID vừa tìm) không được nộp 2 đơn Active vào cùng 1 JobID
    SELECT COUNT(*) INTO v_active_app_count 
    FROM APPLICATION a
    JOIN RESUME r ON a.ResumeID = r.ResumeID
    WHERE r.CandidateID = v_applicant_cand_id 
      AND a.JobID = NEW.JobID 
      AND a.Status <> 'Withdrawn';
    
    IF v_active_app_count > 0 THEN
        SIGNAL SQLSTATE '45000' 
            SET MESSAGE_TEXT = '[CONFLICT] Ung vien da co don ung tuyen dang hoat dong cho tin nay!';
    END IF;
END$$

-- Trigger 2: BEFORE UPDATE ON APPLICATION
DROP TRIGGER IF EXISTS trg_2_2_1_application_before_update$$
CREATE TRIGGER trg_2_2_1_application_before_update
BEFORE UPDATE ON APPLICATION
FOR EACH ROW
BEGIN
    DECLARE v_old_cand_id INT;
    DECLARE v_new_cand_id INT;
    DECLARE v_job_status VARCHAR(20);

    -- Nếu thay đổi ResumeID, kiểm tra không được chuyển sang CV của ứng viên khác
    IF NEW.ResumeID <> OLD.ResumeID THEN
        SELECT CandidateID INTO v_old_cand_id FROM RESUME WHERE ResumeID = OLD.ResumeID;
        SELECT CandidateID INTO v_new_cand_id FROM RESUME WHERE ResumeID = NEW.ResumeID;
        
        IF v_new_cand_id IS NULL OR v_old_cand_id <> v_new_cand_id THEN
            SIGNAL SQLSTATE '45000' 
                SET MESSAGE_TEXT = '[FORBIDDEN] Khong duoc doi ResumeID sang CV cua nguoi khac!';
        END IF;
    END IF;

    -- Nếu khôi phục từ 'Withdrawn' về trạng thái hoạt động thì tin phải Active
    IF OLD.Status = 'Withdrawn' AND NEW.Status <> 'Withdrawn' THEN
        SELECT Status INTO v_job_status 
        FROM JOB_POSTING 
        WHERE JobID = NEW.JobID;
        
        IF v_job_status IS NULL OR v_job_status <> 'Active' THEN
            SIGNAL SQLSTATE '45000' 
                SET MESSAGE_TEXT = '[FORBIDDEN] Khong the khoi phuc don khi tin tuyen dung khong Active!';
        END IF;
    END IF;
END$$

-- Kịch bản Test tự động an toàn
DROP PROCEDURE IF EXISTS sp_Test_m2_nam$$
CREATE PROCEDURE sp_Test_m2_nam()
BEGIN
    DECLARE v_caught  INT DEFAULT 0;
    DECLARE v_err_msg VARCHAR(255) DEFAULT NULL;

    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err_msg = MESSAGE_TEXT;
        SET v_caught = 1;
    END;

    -- Test ca nộp đơn vào tin Closed (JobID = 7) -> Phải bị Trigger chặn
    SET v_caught = 0; SET v_err_msg = NULL;
    INSERT INTO APPLICATION (JobID, ResumeID, Status) VALUES (7, 1, 'Submitted');
    
    IF v_caught = 1 THEN
        SELECT '[OK] Completed target m2_nam cleanly on recruitment_db.' AS Status;
    ELSE
        SELECT '[FAIL] Trigger 2.2.1 failed to block invalid application.' AS Status;
    END IF;
END$$

DELIMITER ;

CALL sp_Test_m2_nam();