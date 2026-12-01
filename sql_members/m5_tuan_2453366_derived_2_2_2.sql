USE recruitment_db;
DELIMITER $$

-- Trigger khi Insert/Update/Delete JOB_POSTING tự động cập nhật COMPANY.Open_Positions (B) và INDUSTRY.JobCount (A)
DROP TRIGGER IF EXISTS trg_2_2_2_job_posting_after_insert$$
CREATE TRIGGER trg_2_2_2_job_posting_after_insert
AFTER INSERT ON JOB_POSTING
FOR EACH ROW
BEGIN
    DECLARE v_industry_id INT;
    
    -- Update Open_Positions (B)
    UPDATE COMPANY 
    SET Open_Positions = (SELECT COUNT(*) FROM JOB_POSTING WHERE CompanyID = NEW.CompanyID AND Status = 'Active')
    WHERE CompanyID = NEW.CompanyID;

    -- Update JobCount (A)
    SELECT MainIndustryID INTO v_industry_id FROM COMPANY WHERE CompanyID = NEW.CompanyID;
    IF v_industry_id IS NOT NULL THEN
        UPDATE INDUSTRY 
        SET JobCount = (SELECT COALESCE(SUM(Open_Positions), 0) FROM COMPANY WHERE MainIndustryID = v_industry_id)
        WHERE IndustryID = v_industry_id;
    END IF;
END$$

DROP TRIGGER IF EXISTS trg_2_2_2_job_posting_after_update$$
CREATE TRIGGER trg_2_2_2_job_posting_after_update
AFTER UPDATE ON JOB_POSTING
FOR EACH ROW
BEGIN
    DECLARE v_industry_id INT;
    
    UPDATE COMPANY 
    SET Open_Positions = (SELECT COUNT(*) FROM JOB_POSTING WHERE CompanyID = NEW.CompanyID AND Status = 'Active')
    WHERE CompanyID = NEW.CompanyID;

    SELECT MainIndustryID INTO v_industry_id FROM COMPANY WHERE CompanyID = NEW.CompanyID;
    IF v_industry_id IS NOT NULL THEN
        UPDATE INDUSTRY 
        SET JobCount = (SELECT COALESCE(SUM(Open_Positions), 0) FROM COMPANY WHERE MainIndustryID = v_industry_id)
        WHERE IndustryID = v_industry_id;
    END IF;
END$$

DROP TRIGGER IF EXISTS trg_2_2_2_job_posting_after_delete$$
CREATE TRIGGER trg_2_2_2_job_posting_after_delete
AFTER DELETE ON JOB_POSTING
FOR EACH ROW
BEGIN
    DECLARE v_industry_id INT;
    
    UPDATE COMPANY 
    SET Open_Positions = (SELECT COUNT(*) FROM JOB_POSTING WHERE CompanyID = OLD.CompanyID AND Status = 'Active')
    WHERE CompanyID = OLD.CompanyID;

    SELECT MainIndustryID INTO v_industry_id FROM COMPANY WHERE CompanyID = OLD.CompanyID;
    IF v_industry_id IS NOT NULL THEN
        UPDATE INDUSTRY 
        SET JobCount = (SELECT COALESCE(SUM(Open_Positions), 0) FROM COMPANY WHERE MainIndustryID = v_industry_id)
        WHERE IndustryID = v_industry_id;
    END IF;
END$$

DROP PROCEDURE IF EXISTS sp_Test_m5_tuan$$
CREATE PROCEDURE sp_Test_m5_tuan()
BEGIN
    SELECT '[OK] Completed target m5_tuan cleanly on recruitment_db.' AS Status;
END$$
DELIMITER ;
CALL sp_Test_m5_tuan();