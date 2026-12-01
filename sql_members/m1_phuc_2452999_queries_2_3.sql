USE recruitment_db;
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_SearchJobPostings$$
CREATE PROCEDURE sp_SearchJobPostings(
    IN p_Keyword        VARCHAR(150),
    IN p_CategoryID     INT,
    IN p_Location       VARCHAR(150),
    IN p_JobLevel       VARCHAR(50),
    IN p_EmploymentType VARCHAR(50),
    IN p_MinSalary      DECIMAL(15, 2),
    IN p_Status         VARCHAR(20),
    IN p_SortBy         VARCHAR(30)
)
BEGIN
    SET p_Keyword        = IF(TRIM(COALESCE(p_Keyword, '')) = '', NULL, TRIM(p_Keyword));
    SET p_Location       = IF(TRIM(COALESCE(p_Location, '')) = '', NULL, TRIM(p_Location));
    SET p_JobLevel       = IF(TRIM(COALESCE(p_JobLevel, '')) = '', NULL, TRIM(p_JobLevel));
    SET p_EmploymentType = IF(TRIM(COALESCE(p_EmploymentType, '')) = '', NULL, TRIM(p_EmploymentType));
    SET p_Status         = IF(TRIM(COALESCE(p_Status, '')) = '' OR UPPER(TRIM(p_Status)) = 'ALL', NULL, TRIM(p_Status));
    SET p_SortBy         = IF(TRIM(COALESCE(p_SortBy, '')) = '', 'newest', TRIM(p_SortBy));

    SELECT
        jp.JobID, jp.Title, jp.JobLevel, jp.SalaryMin, jp.SalaryMax, jp.IsNegotiable,
        jp.EmploymentType, jp.WorkingHours, jp.Work_Address, jp.Posted_Date, jp.Status,
        jp.Applicant_Count, jp.CompanyID, jp.EmployerID, c.Company_Name, c.LogoURL,
        c.VerifiedStatus AS CompanyVerifiedStatus,
        (SELECT GROUP_CONCAT(DISTINCT cat_sub.CategoryName SEPARATOR ', ')
         FROM JOB_IN_CATEGORY jic_sub
         JOIN JOB_CATEGORY cat_sub ON jic_sub.CategoryID = cat_sub.CategoryID
         WHERE jic_sub.JobID = jp.JobID) AS Categories,
        (SELECT GROUP_CONCAT(DISTINCT s_sub.SkillName ORDER BY s_sub.SkillName SEPARATOR ', ')
         FROM JOB_SKILL js_sub
         JOIN SKILL s_sub ON js_sub.SkillID = s_sub.SkillID
         WHERE js_sub.JobID = jp.JobID) AS RequiredSkills
    FROM JOB_POSTING jp
    INNER JOIN COMPANY c ON jp.CompanyID = c.CompanyID
    WHERE 
        (p_Status IS NULL OR jp.Status = p_Status)
        AND (p_Keyword IS NULL OR jp.Title LIKE CONCAT('%', p_Keyword, '%') OR c.Company_Name LIKE CONCAT('%', p_Keyword, '%'))
        AND (p_CategoryID IS NULL OR EXISTS (SELECT 1 FROM JOB_IN_CATEGORY jic_c WHERE jic_c.JobID = jp.JobID AND jic_c.CategoryID = p_CategoryID))
        AND (p_Location IS NULL OR jp.Work_Address LIKE CONCAT('%', p_Location, '%') OR c.City LIKE CONCAT('%', p_Location, '%'))
        AND (p_JobLevel IS NULL OR jp.JobLevel = p_JobLevel)
        AND (p_EmploymentType IS NULL OR jp.EmploymentType = p_EmploymentType)
        AND (p_MinSalary IS NULL OR jp.IsNegotiable = 1 OR jp.SalaryMax >= p_MinSalary)
    ORDER BY
        CASE WHEN p_SortBy = 'salary_desc' THEN jp.SalaryMax END DESC,
        CASE WHEN p_SortBy = 'salary_asc'  THEN jp.SalaryMin END ASC,
        CASE WHEN p_SortBy = 'newest' OR p_SortBy IS NULL THEN jp.Posted_Date END DESC,
        jp.JobID DESC;
END$$

DROP PROCEDURE IF EXISTS sp_GetCompanyRecruitmentAnalytics$$
CREATE PROCEDURE sp_GetCompanyRecruitmentAnalytics(
    IN p_IndustryID      INT,
    IN p_PostedFrom      DATE,
    IN p_PostedTo        DATE,
    IN p_MinJobs         INT,
    IN p_MinApplications INT,
    IN p_SortBy          VARCHAR(30)
)
BEGIN
    SET p_MinJobs         = COALESCE(p_MinJobs, 0);
    SET p_MinApplications = COALESCE(p_MinApplications, 0);
    SET p_SortBy          = IF(TRIM(COALESCE(p_SortBy, '')) = '', 'total_jobs_desc', TRIM(p_SortBy));

    WITH job_app_stats AS (
        SELECT JobID, COUNT(*) AS ValidAppCount,
               SUM(CASE WHEN Status IN ('Offered', 'Accepted') THEN 1 ELSE 0 END) AS OfferedOrAcceptedCount
        FROM APPLICATION WHERE Status <> 'Withdrawn' GROUP BY JobID
    )
    SELECT
        c.CompanyID, c.Company_Name, c.City, ind.IndustryName AS MainIndustry, c.Open_Positions, c.Follower_Count,
        COUNT(jp.JobID) AS TotalJobsInPeriod,
        COALESCE(SUM(jas.ValidAppCount), 0) AS TotalApplications,
        COALESCE(SUM(jas.OfferedOrAcceptedCount), 0) AS OfferedOrAcceptedCount,
        ROUND(COALESCE(AVG(jp.SalaryMax), 0), 2) AS AvgMaxSalary,
        COALESCE(MAX(jp.SalaryMax), 0) AS HighestMaxSalary
    FROM COMPANY c
    INNER JOIN INDUSTRY ind ON c.MainIndustryID = ind.IndustryID
    INNER JOIN JOB_POSTING jp ON c.CompanyID = jp.CompanyID
    LEFT JOIN job_app_stats jas ON jp.JobID = jas.JobID
    WHERE (p_IndustryID IS NULL OR c.MainIndustryID = p_IndustryID)
      AND (p_PostedFrom IS NULL OR DATE(jp.Posted_Date) >= p_PostedFrom)
      AND (p_PostedTo IS NULL OR DATE(jp.Posted_Date) <= p_PostedTo)
    GROUP BY c.CompanyID, c.Company_Name, c.City, ind.IndustryName, c.Open_Positions, c.Follower_Count
    HAVING COUNT(jp.JobID) >= p_MinJobs AND COALESCE(SUM(jas.ValidAppCount), 0) >= p_MinApplications
    ORDER BY
        CASE WHEN p_SortBy = 'total_applications' THEN COALESCE(SUM(jas.ValidAppCount), 0) END DESC,
        CASE WHEN p_SortBy = 'total_jobs_desc' OR p_SortBy IS NULL THEN COUNT(jp.JobID) END DESC,
        c.CompanyID ASC;
END$$

DROP PROCEDURE IF EXISTS sp_Test_m1_phuc$$
CREATE PROCEDURE sp_Test_m1_phuc()
BEGIN
    DECLARE has_error INT DEFAULT 0;
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET has_error = 1;
    CALL sp_SearchJobPostings('Python', NULL, NULL, NULL, NULL, NULL, 'Active', 'newest');
    CALL sp_GetCompanyRecruitmentAnalytics(NULL, NULL, NULL, 1, 0, 'total_jobs_desc');
    IF has_error = 0 THEN
        SELECT '[OK] Completed target m1_phuc cleanly on recruitment_db.' AS Status;
    ELSE
        SELECT '[FAIL] Error occurred during m1_phuc test.' AS Status;
    END IF;
END$$
DELIMITER ;
CALL sp_Test_m1_phuc();