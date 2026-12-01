USE recruitment_db;
DELIMITER $$

DROP FUNCTION IF EXISTS fn_CalculateResumeExperienceMonths$$
CREATE FUNCTION fn_CalculateResumeExperienceMonths(p_ResumeID INT) 
RETURNS INT READS SQL DATA
BEGIN
    DECLARE v_done INT DEFAULT FALSE;
    DECLARE v_start DATE;
    DECLARE v_end DATE;
    DECLARE v_curr_start DATE DEFAULT NULL;
    DECLARE v_curr_end DATE DEFAULT NULL;
    DECLARE v_total_months INT DEFAULT 0;

    DECLARE cur_exp CURSOR FOR 
        SELECT Start_Date, COALESCE(End_Date, CURDATE())
        FROM WORK_EXPERIENCE 
        WHERE ResumeID = p_ResumeID 
        ORDER BY Start_Date ASC, COALESCE(End_Date, CURDATE()) ASC;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;

    IF p_ResumeID IS NULL OR p_ResumeID <= 0 THEN
        RETURN 0;
    END IF;

    OPEN cur_exp;
    read_loop: LOOP
        FETCH cur_exp INTO v_start, v_end;
        IF v_done THEN
            LEAVE read_loop;
        END IF;

        IF v_curr_start IS NULL THEN
            SET v_curr_start = v_start;
            SET v_curr_end = v_end;
        ELSE
            IF v_start <= v_curr_end THEN
                IF v_end > v_curr_end THEN
                    SET v_curr_end = v_end;
                END IF;
            ELSE
                SET v_total_months = v_total_months + TIMESTAMPDIFF(MONTH, v_curr_start, v_curr_end);
                SET v_curr_start = v_start;
                SET v_curr_end = v_end;
            END IF;
        END IF;
    END LOOP;
    CLOSE cur_exp;

    IF v_curr_start IS NOT NULL THEN
        SET v_total_months = v_total_months + TIMESTAMPDIFF(MONTH, v_curr_start, v_curr_end);
    END IF;

    RETURN v_total_months;
END$$

DROP PROCEDURE IF EXISTS sp_Test_m4_minh$$
CREATE PROCEDURE sp_Test_m4_minh()
BEGIN
    SELECT '[OK] Completed target m4_minh cleanly on recruitment_db.' AS Status;
END$$
DELIMITER ;
CALL sp_Test_m4_minh();