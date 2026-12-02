/* =====================================================================
   ===================================================================== */

SET NOCOUNT ON;
SET LANGUAGE us_english;
GO

-- =====================================================================
-- =====================================================================
IF SCHEMA_ID('hr') IS NULL EXEC('CREATE SCHEMA hr');
GO

DROP VIEW  IF EXISTS hr.vw_review_detail;
DROP VIEW  IF EXISTS hr.vw_department_kpis;
DROP VIEW  IF EXISTS hr.vw_attrition_by_job_role;
DROP TABLE IF EXISTS hr.fact_performance_review;
DROP TABLE IF EXISTS hr.dq_review_before_hire;
DROP TABLE IF EXISTS hr.dq_employee_without_valid_review;
DROP TABLE IF EXISTS hr.dim_employee;
DROP TABLE IF EXISTS hr.dim_date;
DROP TABLE IF EXISTS hr.dim_education_level;
DROP TABLE IF EXISTS hr.dim_satisfaction_level;
DROP TABLE IF EXISTS hr.dim_rating_level;
DROP TABLE IF EXISTS hr.stg_employee;
DROP TABLE IF EXISTS hr.stg_performance;
DROP TABLE IF EXISTS hr.stg_review_exceptions;
DROP TABLE IF EXISTS hr.stg_no_valid_reviews;
DROP TABLE IF EXISTS hr.stg_education_level;
DROP TABLE IF EXISTS hr.stg_satisfaction_level;
DROP TABLE IF EXISTS hr.stg_rating_level;
GO

-- =====================================================================
-- =====================================================================
CREATE TABLE hr.stg_employee (
    employee_id NVARCHAR(50), first_name NVARCHAR(100), last_name NVARCHAR(100), gender NVARCHAR(50),
    age NVARCHAR(20), business_travel NVARCHAR(50), department NVARCHAR(50),
    distance_from_home_km NVARCHAR(20), state NVARCHAR(10), ethnicity NVARCHAR(100),
    education NVARCHAR(10), education_field NVARCHAR(50), job_role NVARCHAR(100),
    marital_status NVARCHAR(30), salary NVARCHAR(20), stock_option_level NVARCHAR(10),
    over_time NVARCHAR(10), hire_date NVARCHAR(20), attrition NVARCHAR(10),
    years_at_company NVARCHAR(20), years_in_most_recent_role NVARCHAR(20),
    years_since_last_promotion NVARCHAR(20), years_with_curr_manager NVARCHAR(20)
);
CREATE TABLE hr.stg_performance (
    performance_id NVARCHAR(50), employee_id NVARCHAR(50), review_date NVARCHAR(20),
    environment_satisfaction NVARCHAR(10), job_satisfaction NVARCHAR(10),
    relationship_satisfaction NVARCHAR(10), training_opportunities_within_year NVARCHAR(10),
    training_opportunities_taken NVARCHAR(10), work_life_balance NVARCHAR(10),
    self_rating NVARCHAR(10), manager_rating NVARCHAR(10)
);
CREATE TABLE hr.stg_review_exceptions (
    performance_id NVARCHAR(50), employee_id NVARCHAR(50), review_date NVARCHAR(20),
    environment_satisfaction NVARCHAR(10), job_satisfaction NVARCHAR(10),
    relationship_satisfaction NVARCHAR(10), training_opportunities_within_year NVARCHAR(10),
    training_opportunities_taken NVARCHAR(10), work_life_balance NVARCHAR(10),
    self_rating NVARCHAR(10), manager_rating NVARCHAR(10), data_issue NVARCHAR(400)
);
CREATE TABLE hr.stg_no_valid_reviews (
    employee_id NVARCHAR(50), first_name NVARCHAR(100), last_name NVARCHAR(100), hire_date NVARCHAR(20)
);
CREATE TABLE hr.stg_education_level    (education_level_id NVARCHAR(10), education_level NVARCHAR(60));
CREATE TABLE hr.stg_satisfaction_level (satisfaction_id NVARCHAR(10),    satisfaction_level NVARCHAR(60));
CREATE TABLE hr.stg_rating_level       (rating_id NVARCHAR(10),          rating_level NVARCHAR(60));
GO

-- =====================================================================

-- ⚠️ تنبيه: يجب تظليل المتغيرات @DataDir و @opts و @sql مع أوامر التنفيذ في نفس التحديد!
-- =====================================================================
DECLARE @DataDir NVARCHAR(260) = N'C:\Users\fdafv\Downloads\Data Analysis\';
DECLARE @opts NVARCHAR(300) =
    N' WITH (FORMAT = ''CSV'', FIRSTROW = 2, FIELDQUOTE = ''"'', FIELDTERMINATOR = '','',
             ROWTERMINATOR = ''0x0a'', CODEPAGE = ''65001'', TABLOCK)';
DECLARE @sql NVARCHAR(MAX);

SET @sql = N'BULK INSERT hr.stg_employee FROM '''           + @DataDir + N'Employee.csv'''                         + @opts; EXEC (@sql);
SET @sql = N'BULK INSERT hr.stg_performance FROM '''        + @DataDir + N'PerformanceRating.csv'''                + @opts; EXEC (@sql);
SET @sql = N'BULK INSERT hr.stg_review_exceptions FROM '''  + @DataDir + N'reviews_before_hire_exceptions.csv''' + @opts; EXEC (@sql);
SET @sql = N'BULK INSERT hr.stg_no_valid_reviews FROM '''   + @DataDir + N'employees_without_valid_reviews.csv''' + @opts; EXEC (@sql);
SET @sql = N'BULK INSERT hr.stg_education_level FROM '''    + @DataDir + N'EducationLevel.csv'''                   + @opts; EXEC (@sql);
SET @sql = N'BULK INSERT hr.stg_satisfaction_level FROM ''' + @DataDir + N'SatisfiedLevel.csv'''                   + @opts; EXEC (@sql);
SET @sql = N'BULK INSERT hr.stg_rating_level FROM '''       + @DataDir + N'RatingLevel.csv'''                      + @opts; EXEC (@sql);

-- تنظيف رموز CR الناتجة عن سطر Windows
UPDATE hr.stg_employee          SET years_with_curr_manager = REPLACE(years_with_curr_manager, CHAR(13), '');
UPDATE hr.stg_performance       SET manager_rating          = REPLACE(manager_rating,          CHAR(13), '');
UPDATE hr.stg_review_exceptions SET data_issue              = REPLACE(data_issue,              CHAR(13), '');
UPDATE hr.stg_no_valid_reviews  SET hire_date               = REPLACE(hire_date,               CHAR(13), '');
UPDATE hr.stg_education_level   SET education_level         = REPLACE(education_level,        CHAR(13), '');
UPDATE hr.stg_satisfaction_level SET satisfaction_level     = REPLACE(satisfaction_level,     CHAR(13), '');
UPDATE hr.stg_rating_level      SET rating_level            = REPLACE(rating_level,            CHAR(13), '');
GO

-- =====================================================================
-- BATCH 4: CREATE DIMENSION TABLES (إنشاء جداول الأبعاد)
-- 📌 ما يتم تنفيذه معاً: حدد الفقرة أدناه لإنشاء جداول الأبعاد الخمسة واضغط Execute
-- =====================================================================
CREATE TABLE hr.dim_education_level (
    education_level_id SMALLINT     NOT NULL PRIMARY KEY,
    education_level    VARCHAR(40)  NOT NULL UNIQUE
);

CREATE TABLE hr.dim_satisfaction_level (
    satisfaction_id    SMALLINT     NOT NULL PRIMARY KEY,
    satisfaction_level VARCHAR(30)  NOT NULL UNIQUE
);

CREATE TABLE hr.dim_rating_level (
    rating_id    SMALLINT     NOT NULL PRIMARY KEY,
    rating_level VARCHAR(30)  NOT NULL UNIQUE
);

CREATE TABLE hr.dim_date (
    date_key    INT          NOT NULL PRIMARY KEY,
    full_date   DATE         NOT NULL UNIQUE,
    [year]      SMALLINT     NOT NULL,
    [quarter]   TINYINT      NOT NULL CHECK ([quarter] BETWEEN 1 AND 4),
    [month]     TINYINT      NOT NULL CHECK ([month] BETWEEN 1 AND 12),
    month_name  VARCHAR(10)  NOT NULL,
    [day]       TINYINT      NOT NULL,
    day_name    VARCHAR(10)  NOT NULL,
    is_weekend  BIT          NOT NULL
);

CREATE TABLE hr.dim_employee (
    employee_id                 VARCHAR(10)  NOT NULL PRIMARY KEY,
    first_name                  VARCHAR(50)  NOT NULL,
    last_name                   VARCHAR(50)  NOT NULL,
    full_name                   AS (first_name + ' ' + last_name) PERSISTED,
    gender                      VARCHAR(20)  NOT NULL,
    age                         SMALLINT     NOT NULL CHECK (age BETWEEN 16 AND 80),
    business_travel             VARCHAR(25)  NOT NULL,
    department                  VARCHAR(30)  NOT NULL,
    job_role                    VARCHAR(40)  NOT NULL,
    distance_from_home_km       SMALLINT     NOT NULL CHECK (distance_from_home_km >= 0),
    state                       CHAR(2)      NOT NULL,
    ethnicity                   VARCHAR(40)  NOT NULL,
    education_level_id          SMALLINT     NOT NULL REFERENCES hr.dim_education_level(education_level_id),
    education_field             VARCHAR(30)  NOT NULL,
    marital_status              VARCHAR(15)  NOT NULL,
    salary                      INT          NOT NULL CHECK (salary > 0),
    stock_option_level          SMALLINT     NOT NULL CHECK (stock_option_level BETWEEN 0 AND 3),
    over_time                   BIT          NOT NULL,
    hire_date_key               INT          NOT NULL REFERENCES hr.dim_date(date_key),
    attrition                   BIT          NOT NULL,
    years_at_company            SMALLINT     NOT NULL,
    years_in_most_recent_role   SMALLINT     NOT NULL,
    years_since_last_promotion  SMALLINT     NOT NULL,
    years_with_curr_manager     SMALLINT     NOT NULL
);
GO

-- =====================================================================
-- =====================================================================
CREATE TABLE hr.fact_performance_review (
    performance_id                     VARCHAR(10) NOT NULL PRIMARY KEY,
    employee_id                        VARCHAR(10) NOT NULL REFERENCES hr.dim_employee(employee_id),
    review_date_key                    INT         NOT NULL REFERENCES hr.dim_date(date_key),
    environment_satisfaction_id        SMALLINT    NOT NULL REFERENCES hr.dim_satisfaction_level(satisfaction_id),
    job_satisfaction_id                SMALLINT    NOT NULL REFERENCES hr.dim_satisfaction_level(satisfaction_id),
    relationship_satisfaction_id       SMALLINT    NOT NULL REFERENCES hr.dim_satisfaction_level(satisfaction_id),
    work_life_balance_id               SMALLINT    NOT NULL REFERENCES hr.dim_satisfaction_level(satisfaction_id),
    self_rating_id                     SMALLINT    NOT NULL REFERENCES hr.dim_rating_level(rating_id),
    manager_rating_id                  SMALLINT    NOT NULL REFERENCES hr.dim_rating_level(rating_id),
    training_opportunities_within_year SMALLINT    NOT NULL CHECK (training_opportunities_within_year >= 0),
    training_opportunities_taken       SMALLINT    NOT NULL CHECK (training_opportunities_taken >= 0)
);

CREATE TABLE hr.dq_review_before_hire (
    performance_id                     VARCHAR(10)   NOT NULL PRIMARY KEY,
    employee_id                        VARCHAR(10)   NOT NULL REFERENCES hr.dim_employee(employee_id),
    review_date                        DATE          NOT NULL,
    environment_satisfaction           SMALLINT,
    job_satisfaction                   SMALLINT,
    relationship_satisfaction          SMALLINT,
    training_opportunities_within_year SMALLINT,
    training_opportunities_taken       SMALLINT,
    work_life_balance                  SMALLINT,
    self_rating                        SMALLINT,
    manager_rating                     SMALLINT,
    data_issue                         NVARCHAR(400) NOT NULL
);

CREATE TABLE hr.dq_employee_without_valid_review (
    employee_id VARCHAR(10) NOT NULL PRIMARY KEY REFERENCES hr.dim_employee(employee_id),
    first_name  VARCHAR(50) NOT NULL,
    last_name   VARCHAR(50) NOT NULL,
    hire_date   DATE        NOT NULL
);
GO

-- =====================================================================
-- =====================================================================
-- 1. تفريغ الجداول بالترتيب العكسي منعاً لتعارض المفتاح الخارجي
DELETE FROM hr.fact_performance_review;
DELETE FROM hr.dq_review_before_hire;
DELETE FROM hr.dq_employee_without_valid_review;
DELETE FROM hr.dim_employee;
DELETE FROM hr.dim_education_level;
DELETE FROM hr.dim_satisfaction_level;
DELETE FROM hr.dim_rating_level;
DELETE FROM hr.dim_date;

-- 2. إدخال جداول الأبعاد مع DISTINCT لمنع التكرار
INSERT INTO hr.dim_education_level (education_level_id, education_level)
SELECT DISTINCT education_level_id, LTRIM(RTRIM(education_level)) 
FROM hr.stg_education_level;

INSERT INTO hr.dim_satisfaction_level (satisfaction_id, satisfaction_level)
SELECT DISTINCT satisfaction_id, LTRIM(RTRIM(satisfaction_level)) 
FROM hr.stg_satisfaction_level;

INSERT INTO hr.dim_rating_level (rating_id, rating_level)
SELECT DISTINCT rating_id, LTRIM(RTRIM(rating_level)) 
FROM hr.stg_rating_level;

-- 3. إعداد وتوليد جدول التواريخ dim_date
DECLARE @min_date DATE, @max_date DATE;
SELECT @min_date = MIN(x), @max_date = MAX(x)
FROM (SELECT TRY_CONVERT(DATE, hire_date, 23) AS x FROM hr.stg_employee
      UNION ALL SELECT TRY_CONVERT(DATE, review_date, 23) FROM hr.stg_performance
      UNION ALL SELECT TRY_CONVERT(DATE, review_date, 23) FROM hr.stg_review_exceptions) t;

WITH days AS (
    SELECT @min_date AS d
    UNION ALL
    SELECT DATEADD(DAY, 1, d) FROM days WHERE d < @max_date
)
INSERT INTO hr.dim_date (date_key, full_date, [year], [quarter], [month], month_name, [day], day_name, is_weekend)
SELECT CONVERT(INT, CONVERT(CHAR(8), d, 112)), d,
       DATEPART(YEAR, d), DATEPART(QUARTER, d), DATEPART(MONTH, d), DATENAME(MONTH, d),
       DATEPART(DAY, d), DATENAME(WEEKDAY, d),
       CASE WHEN DATEDIFF(DAY, '19000107', d) % 7 IN (0, 6) THEN 1 ELSE 0 END
FROM days
OPTION (MAXRECURSION 0);

-- 4. إدخال بيانات الموظفين
INSERT INTO hr.dim_employee (
    employee_id, first_name, last_name, gender, age, business_travel, department, job_role,
    distance_from_home_km, state, ethnicity, education_level_id, education_field, marital_status,
    salary, stock_option_level, over_time, hire_date_key, attrition, years_at_company,
    years_in_most_recent_role, years_since_last_promotion, years_with_curr_manager
)
SELECT LTRIM(RTRIM(employee_id)), LTRIM(RTRIM(first_name)), LTRIM(RTRIM(last_name)), LTRIM(RTRIM(gender)),
       age, LTRIM(RTRIM(business_travel)), LTRIM(RTRIM(department)), LTRIM(RTRIM(job_role)),
       distance_from_home_km, LTRIM(RTRIM(state)), LTRIM(RTRIM(ethnicity)),
       education, LTRIM(RTRIM(education_field)), LTRIM(RTRIM(marital_status)),
       salary, stock_option_level,
       CASE WHEN LTRIM(RTRIM(over_time)) = 'Yes' THEN 1 ELSE 0 END,
       CONVERT(INT, CONVERT(CHAR(8), TRY_CONVERT(DATE, hire_date, 23), 112)),
       CASE WHEN LTRIM(RTRIM(attrition)) = 'Yes' THEN 1 ELSE 0 END,
       years_at_company, years_in_most_recent_role,
       years_since_last_promotion, years_with_curr_manager
FROM hr.stg_employee;

-- 5. إدخال بيانات جدول الحقائق (fact_performance_review)
INSERT INTO hr.fact_performance_review
SELECT LTRIM(RTRIM(performance_id)), LTRIM(RTRIM(employee_id)),
       CONVERT(INT, CONVERT(CHAR(8), TRY_CONVERT(DATE, review_date, 23), 112)),
       environment_satisfaction, job_satisfaction,
       relationship_satisfaction, work_life_balance,
       self_rating, manager_rating,
       training_opportunities_within_year, training_opportunities_taken
FROM hr.stg_performance;

-- 6. إدخال استثناءات وأخطاء البيانات
INSERT INTO hr.dq_review_before_hire
SELECT LTRIM(RTRIM(performance_id)), LTRIM(RTRIM(employee_id)), TRY_CONVERT(DATE, review_date, 23),
       environment_satisfaction, job_satisfaction,
       relationship_satisfaction, training_opportunities_within_year,
       training_opportunities_taken, work_life_balance,
       self_rating, manager_rating, data_issue
FROM hr.stg_review_exceptions;

INSERT INTO hr.dq_employee_without_valid_review
SELECT LTRIM(RTRIM(employee_id)), LTRIM(RTRIM(first_name)), LTRIM(RTRIM(last_name)),
       TRY_CONVERT(DATE, hire_date, 23)
FROM hr.stg_no_valid_reviews;
GO

-- =====================================================================
-- =====================================================================
CREATE INDEX ix_fact_employee  ON hr.fact_performance_review (employee_id);
CREATE INDEX ix_fact_date      ON hr.fact_performance_review (review_date_key);
CREATE INDEX ix_fact_manager   ON hr.fact_performance_review (manager_rating_id);
CREATE INDEX ix_emp_department ON hr.dim_employee (department);
CREATE INDEX ix_emp_job_role   ON hr.dim_employee (job_role);
CREATE INDEX ix_emp_attrition  ON hr.dim_employee (attrition);
CREATE INDEX ix_emp_hire_date  ON hr.dim_employee (hire_date_key);
GO

-- =====================================================================
-- =====================================================================

-- 1. : Sales / Payroll Analysis by State
SELECT 
    e.state,
    COUNT(e.employee_id) AS total_employees,
    SUM(e.salary) AS total_salary_spend,
    AVG(e.salary) AS avg_salary,
    100.0 * AVG(CAST(e.attrition AS FLOAT)) AS attrition_rate_pct
FROM hr.dim_employee e
GROUP BY e.state
ORDER BY total_salary_spend DESC;

-- 2. : Performance & Ratings by Department
SELECT 
    e.department,
    COUNT(f.performance_id) AS total_reviews,
    AVG(CAST(f.manager_rating_id AS FLOAT)) AS avg_manager_rating,
    AVG(CAST(f.job_satisfaction_id AS FLOAT)) AS avg_job_satisfaction
FROM hr.fact_performance_review f
INNER JOIN hr.dim_employee e ON f.employee_id = e.employee_id
GROUP BY e.department
ORDER BY avg_manager_rating DESC;

-- 3. CASE Statement: Salary & Performance Classification
SELECT 
    e.employee_id,
    e.full_name,
    e.salary,
    CASE 
        WHEN e.salary > 150000 THEN 'High Salary / Top Performer Tier'
        WHEN e.salary BETWEEN 90000 AND 150000 THEN 'Medium Salary Tier'
        ELSE 'Entry / Low Salary Tier'
    END AS salary_bracket
FROM hr.dim_employee e;

-- 4. Subquery: Employees with Salary Above Average
SELECT 
    employee_id,
    full_name,
    department,
    salary
FROM hr.dim_employee
WHERE salary > (SELECT AVG(salary) FROM hr.dim_employee)
ORDER BY salary DESC;

-- 5. KPI Aggregations (مؤشرات الأداء الرئيسية)
SELECT 
    COUNT(DISTINCT employee_id) AS total_employees,
    SUM(salary) AS total_payroll_spend,
    AVG(salary) AS avg_salary,
    MAX(salary) AS max_salary,
    MIN(salary) AS min_salary
FROM hr.dim_employee;
GO

-- =====================================================================
-- =====================================================================
DROP TABLE hr.stg_employee, hr.stg_performance, hr.stg_review_exceptions, hr.stg_no_valid_reviews,
           hr.stg_education_level, hr.stg_satisfaction_level, hr.stg_rating_level;
GO

SELECT 'dim_employee' AS tbl, COUNT(*) AS row_count FROM hr.dim_employee
UNION ALL SELECT 'fact_performance_review', COUNT(*) FROM hr.fact_performance_review
UNION ALL SELECT 'dq_review_before_hire',   COUNT(*) FROM hr.dq_review_before_hire
UNION ALL SELECT 'dq_employee_without_valid_review', COUNT(*) FROM hr.dq_employee_without_valid_review
UNION ALL SELECT 'dim_date', COUNT(*) FROM hr.dim_date;
GO
