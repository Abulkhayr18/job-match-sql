-- =====================================================================
-- JOB MATCH DATABASE: SAMPLE DATA LOADER (MySQL 8.0+)
-- Run AFTER the CREATE TABLE script. Safe to re-run: it wipes and reloads.
-- In Workbench: open this file, then click the lightning bolt with
-- NOTHING selected, so the whole script runs.
-- All data is synthetic. Names, companies and emails are invented.
-- =====================================================================

USE job_match;
SET SQL_SAFE_UPDATES = 0;
SET SESSION cte_max_recursion_depth = 10000;

-- ---------------------------------------------------------------------
-- PART 0: RESET (children first is not needed because checks are off)
-- ---------------------------------------------------------------------
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE applications;
TRUNCATE TABLE demographics;
TRUNCATE TABLE job_skills;
TRUNCATE TABLE candidate_skills;
TRUNCATE TABLE jobs;
TRUNCATE TABLE skills;
TRUNCATE TABLE employers;
TRUNCATE TABLE candidates;
SET FOREIGN_KEY_CHECKS = 1;

DROP TABLE IF EXISTS helper_nums;
DROP TABLE IF EXISTS helper_titles;
DROP TABLE IF EXISTS helper_title_skills;
DROP TABLE IF EXISTS helper_pairs;
DROP TABLE IF EXISTS helper_extra;
DROP TABLE IF EXISTS helper_app_pairs;
DROP TABLE IF EXISTS helper_scores;

-- ---------------------------------------------------------------------
-- PART 1: HELPER TABLES (deleted again at the end)
-- ---------------------------------------------------------------------

-- A counting table: 1, 2, 3 ... 10000
CREATE TABLE helper_nums AS
WITH RECURSIVE seq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 10000
)
SELECT n FROM seq;
ALTER TABLE helper_nums ADD PRIMARY KEY (n);

-- The 16 job titles
CREATE TABLE helper_titles (
    title_no  INT PRIMARY KEY,
    job_title VARCHAR(150) NOT NULL
);
INSERT INTO helper_titles (title_no, job_title) VALUES
(1,'Data Analyst'), (2,'Data Engineer'), (3,'BI Developer'), (4,'Data Scientist'),
(5,'Accountant'), (6,'Financial Analyst'), (7,'Sales Executive'), (8,'Digital Marketing Specialist'),
(9,'Customer Service Officer'), (10,'Logistics Coordinator'), (11,'Procurement Officer'), (12,'Supply Chain Analyst'),
(13,'HR Officer'), (14,'Recruiter'), (15,'Research Officer'), (16,'Project Manager');

-- Which skills each title needs: 3 required (1) and 2 optional (0)
CREATE TABLE helper_title_skills (
    job_title   VARCHAR(150) NOT NULL,
    skill_name  VARCHAR(100) NOT NULL,
    is_required BOOLEAN NOT NULL,
    PRIMARY KEY (job_title, skill_name)
);
INSERT INTO helper_title_skills (job_title, skill_name, is_required) VALUES
('Data Analyst','SQL',1), ('Data Analyst','Excel',1), ('Data Analyst','Data Visualisation',1), ('Data Analyst','Power BI',0), ('Data Analyst','Statistics',0),
('Data Engineer','SQL',1), ('Data Engineer','Data Modelling',1), ('Data Engineer','ETL',1), ('Data Engineer','Python',0), ('Data Engineer','dbt',0),
('BI Developer','Power BI',1), ('BI Developer','SQL',1), ('BI Developer','Data Modelling',1), ('BI Developer','Tableau',0), ('BI Developer','Excel',0),
('Data Scientist','Python',1), ('Data Scientist','Statistics',1), ('Data Scientist','SQL',1), ('Data Scientist','Databricks',0), ('Data Scientist','Problem Solving',0),
('Accountant','Accounting',1), ('Accountant','Excel',1), ('Accountant','Financial Reporting',1), ('Accountant','Payroll',0), ('Accountant','Report Writing',0),
('Financial Analyst','Financial Reporting',1), ('Financial Analyst','Excel',1), ('Financial Analyst','Statistics',1), ('Financial Analyst','SQL',0), ('Financial Analyst','Power BI',0),
('Sales Executive','Sales',1), ('Sales Executive','Negotiation',1), ('Sales Executive','Communication',1), ('Sales Executive','Customer Service',0), ('Sales Executive','Marketing',0),
('Digital Marketing Specialist','Digital Marketing',1), ('Digital Marketing Specialist','SEO',1), ('Digital Marketing Specialist','Social Media',1), ('Digital Marketing Specialist','Copywriting',0), ('Digital Marketing Specialist','Graphic Design',0),
('Customer Service Officer','Customer Service',1), ('Customer Service Officer','Communication',1), ('Customer Service Officer','Problem Solving',1), ('Customer Service Officer','Excel',0), ('Customer Service Officer','Sales',0),
('Logistics Coordinator','Logistics Planning',1), ('Logistics Coordinator','Inventory Management',1), ('Logistics Coordinator','Communication',1), ('Logistics Coordinator','Excel',0), ('Logistics Coordinator','Supply Chain',0),
('Procurement Officer','Procurement',1), ('Procurement Officer','Negotiation',1), ('Procurement Officer','Inventory Management',1), ('Procurement Officer','Excel',0), ('Procurement Officer','Supply Chain',0),
('Supply Chain Analyst','Supply Chain',1), ('Supply Chain Analyst','Excel',1), ('Supply Chain Analyst','SQL',1), ('Supply Chain Analyst','Power BI',0), ('Supply Chain Analyst','Logistics Planning',0),
('HR Officer','HR Management',1), ('HR Officer','Payroll',1), ('HR Officer','Communication',1), ('HR Officer','Recruitment',0), ('HR Officer','Excel',0),
('Recruiter','Recruitment',1), ('Recruiter','Communication',1), ('Recruiter','HR Management',1), ('Recruiter','Social Media',0), ('Recruiter','Negotiation',0),
('Research Officer','Research',1), ('Research Officer','Report Writing',1), ('Research Officer','Statistics',1), ('Research Officer','Excel',0), ('Research Officer','Data Visualisation',0),
('Project Manager','Project Management',1), ('Project Manager','Leadership',1), ('Project Manager','Communication',1), ('Project Manager','Problem Solving',0), ('Project Manager','Excel',0);

-- ---------------------------------------------------------------------
-- PART 2: SKILLS (40)
-- ---------------------------------------------------------------------
INSERT INTO skills (skill_name) VALUES
('SQL'), ('Excel'), ('Power BI'), ('Python'), ('Tableau'), ('dbt'), ('Google Sheets'), ('Data Modelling'),
('ETL'), ('Azure'), ('Snowflake'), ('Databricks'), ('Statistics'), ('Data Visualisation'), ('Accounting'),
('Financial Reporting'), ('Sales'), ('Negotiation'), ('Customer Service'), ('Communication'),
('Project Management'), ('Marketing'), ('Digital Marketing'), ('SEO'), ('Social Media'), ('Copywriting'),
('Graphic Design'), ('Supply Chain'), ('Logistics Planning'), ('Procurement'), ('Inventory Management'),
('HR Management'), ('Recruitment'), ('Payroll'), ('Teaching'), ('Curriculum Design'), ('Research'),
('Report Writing'), ('Leadership'), ('Problem Solving');

-- ---------------------------------------------------------------------
-- PART 3: EMPLOYERS (60)
-- ---------------------------------------------------------------------
INSERT INTO employers (name, industry, location, hiring)
SELECT
    CONCAT(ELT(1 + MOD(n, 10), 'Arewa','Naija','Eko','Sahel','Delta','Bright','Prime','Unity','Crest','Horizon'),
           ' ',
           ELT(1 + MOD(n, 7), 'Holdings','Solutions','Group','Systems','Partners','Ventures','Industries'),
           ' Ltd'),
    ELT(1 + MOD(n, 8), 'Fintech','Banking','Telecoms','Logistics','FMCG','Education','Healthcare','Technology'),
    ELT(1 + FLOOR(RAND() * 14), 'Lagos','Lagos','Lagos','Lagos','Abuja','Abuja','Abuja','Kano','Kano','Rivers','Oyo','Kaduna','Ogun','Enugu'),
    RAND() < 0.85
FROM helper_nums
WHERE n <= 60;

-- ---------------------------------------------------------------------
-- PART 4: CANDIDATES (3,000)
-- ---------------------------------------------------------------------
INSERT INTO candidates (first_name, last_name, email, location, years_of_experience, consent_given, created_at)
SELECT
    ELT(1 + FLOOR(RAND() * 20), 'Aisha','Chinedu','Funmi','Ibrahim','Ngozi','Musa','Blessing','Emeka','Hauwa','Tunde',
                                'Zainab','Oluwaseun','Abdullahi','Chioma','Yusuf','Folake','Sani','Amaka','Bashir','Temitope'),
    ELT(1 + FLOOR(RAND() * 20), 'Bello','Okafor','Adeyemi','Abubakar','Eze','Lawal','Balogun','Ibrahim','Nwosu','Suleiman',
                                'Olawale','Danjuma','Okeke','Garba','Adebayo','Umar','Chukwu','Yakubu','Ogunleye','Mohammed'),
    CONCAT('temp', n, '@example.com'),
    ELT(1 + FLOOR(RAND() * 14), 'Lagos','Lagos','Lagos','Lagos','Abuja','Abuja','Abuja','Kano','Kano','Kano','Rivers','Oyo','Kaduna','Ogun'),
    FLOOR(POW(RAND(), 1.4) * 12),
    RAND() < 0.9,
    DATE_SUB(NOW(), INTERVAL FLOOR(RAND() * 365) DAY)
FROM helper_nums
WHERE n <= 3000;

-- Real-looking, unique emails built from the name plus the ID
UPDATE candidates
SET email = CONCAT(LOWER(first_name), '.', LOWER(last_name), candidate_id, '@example.com')
WHERE candidate_id > 0;

-- DIRTY DATA ON PURPOSE: messy location spellings for you to clean later
UPDATE candidates SET location = LOWER(location)
WHERE MOD(candidate_id, 15) = 0;

UPDATE candidates SET location = UPPER(location)
WHERE MOD(candidate_id, 23) = 0 AND MOD(candidate_id, 15) <> 0;

UPDATE candidates SET location = CONCAT(location, ' State')
WHERE MOD(candidate_id, 17) = 0 AND MOD(candidate_id, 15) <> 0 AND MOD(candidate_id, 23) <> 0;

-- ---------------------------------------------------------------------
-- PART 5: JOBS (600)
-- ---------------------------------------------------------------------
INSERT INTO jobs (employer_id, job_title, location, work_mode, min_req_years_exp, salary, status, posted_date)
SELECT
    1 + FLOOR(RAND() * 60),
    ELT(1 + FLOOR(RAND() * 16), 'Data Analyst','Data Engineer','BI Developer','Data Scientist','Accountant','Financial Analyst',
                                'Sales Executive','Digital Marketing Specialist','Customer Service Officer','Logistics Coordinator',
                                'Procurement Officer','Supply Chain Analyst','HR Officer','Recruiter','Research Officer','Project Manager'),
    ELT(1 + FLOOR(RAND() * 14), 'Lagos','Lagos','Lagos','Lagos','Abuja','Abuja','Abuja','Kano','Kano','Rivers','Oyo','Kaduna','Ogun','Enugu'),
    ELT(1 + FLOOR(RAND() * 5), 'Onsite','Onsite','Hybrid','Hybrid','Remote'),
    FLOOR(RAND() * 7),
    1,  -- placeholder salary, replaced below
    ELT(1 + FLOOR(RAND() * 8), 'Open','Open','Open','Open','Open','Open','Filled','Closed'),
    DATE_SUB(CURDATE(), INTERVAL FLOOR(RAND() * 180) DAY)
FROM helper_nums
WHERE n <= 600;

-- Monthly salary in naira: rises with required experience, rounded to the nearest 5,000
UPDATE jobs
SET salary = ROUND((120000 + min_req_years_exp * 55000 + RAND() * 150000) / 5000) * 5000
WHERE job_id > 0;

-- About 70% of jobs sit in the employer's own state
UPDATE jobs j
JOIN employers e ON e.employer_id = j.employer_id
SET j.location = IF(RAND() < 0.7, e.location, j.location);

-- ---------------------------------------------------------------------
-- PART 6: DEMOGRAPHICS (one row per candidate)
-- ---------------------------------------------------------------------
INSERT INTO demographics (candidate_id, gender, age_band)
SELECT
    candidate_id,
    ELT(1 + FLOOR(RAND() * 20), 'Male','Male','Male','Male','Male','Male','Male','Male','Male',
                                'Female','Female','Female','Female','Female','Female','Female','Female','Female',
                                'Other','Undisclosed'),
    ELT(1 + FLOOR(RAND() * 10), '18-24','18-24','25-34','25-34','25-34','25-34','35-44','35-44','35-44','45+')
FROM candidates;

-- ---------------------------------------------------------------------
-- PART 7: JOB_SKILLS (what each job demands)
-- Required skills need level 2 to 4. Optional skills need level 1 to 2.
-- ---------------------------------------------------------------------
INSERT INTO job_skills (job_id, skill_id, is_required, min_proficiency)
SELECT
    j.job_id,
    s.skill_id,
    h.is_required,
    IF(h.is_required, 2 + FLOOR(RAND() * 3), 1 + FLOOR(RAND() * 2))
FROM jobs j
JOIN helper_title_skills h ON h.job_title = j.job_title
JOIN skills s ON s.skill_name = h.skill_name;

-- ---------------------------------------------------------------------
-- PART 8: CANDIDATE_SKILLS
-- Each candidate leans toward one career (by ID), holds about 80% of that
-- career's skills, and more experience means a higher level.
-- Then a few random extra skills are added.
-- ---------------------------------------------------------------------
CREATE TABLE helper_pairs AS
SELECT c.candidate_id, c.years_of_experience, h.skill_name, RAND() AS r
FROM candidates c
JOIN helper_titles t ON t.title_no = 1 + MOD(c.candidate_id, 16)
JOIN helper_title_skills h ON h.job_title = t.job_title;

INSERT INTO candidate_skills (candidate_id, skill_id, proficiency)
SELECT
    p.candidate_id,
    s.skill_id,
    LEAST(5, 1 + FLOOR(RAND() * 3) + FLOOR(p.years_of_experience / 4))
FROM helper_pairs p
JOIN skills s ON s.skill_name = p.skill_name
WHERE p.r < 0.8;

CREATE TABLE helper_extra AS
SELECT c.candidate_id, s.skill_id, RAND() AS r
FROM candidates c
CROSS JOIN skills s;

INSERT IGNORE INTO candidate_skills (candidate_id, skill_id, proficiency)
SELECT candidate_id, skill_id, 1 + FLOOR(RAND() * 3)
FROM helper_extra
WHERE r < 0.05;

-- ---------------------------------------------------------------------
-- PART 9: APPLICATIONS (about 9,500)
-- Most candidates apply to jobs in their own field. Some apply at random.
-- (INSERT IGNORE quietly skips a repeat candidate/job pair.)
-- ---------------------------------------------------------------------
CREATE TABLE helper_app_pairs AS
SELECT c.candidate_id, j.job_id, RAND() AS r
FROM candidates c
JOIN helper_titles t ON t.title_no = 1 + MOD(c.candidate_id, 16)
JOIN jobs j ON j.job_title = t.job_title;

INSERT IGNORE INTO applications (candidate_id, job_id, applied_at)
SELECT candidate_id, job_id, DATE_SUB(NOW(), INTERVAL FLOOR(RAND() * 150) DAY)
FROM helper_app_pairs
WHERE r < 0.06;

INSERT IGNORE INTO applications (candidate_id, job_id, applied_at)
SELECT 1 + FLOOR(RAND() * 3000), 1 + FLOOR(RAND() * 600), DATE_SUB(NOW(), INTERVAL FLOOR(RAND() * 150) DAY)
FROM helper_nums
WHERE n <= 3500;

-- ---------------------------------------------------------------------
-- PART 10: APPLICATION OUTCOMES
-- Step 1: for each application, count the REQUIRED skills the candidate meets.
-- Step 2: better skill coverage means a better chance of moving forward.
-- Step 3: draw one random number per application and set the status.
-- ---------------------------------------------------------------------
CREATE TABLE helper_scores AS
SELECT
    a.application_id,
    SUM(CASE WHEN js.is_required = 1 THEN 1 ELSE 0 END) AS req_total,
    SUM(CASE WHEN js.is_required = 1 AND cs.proficiency >= js.min_proficiency THEN 1 ELSE 0 END) AS req_met
FROM applications a
JOIN job_skills js ON js.job_id = a.job_id
LEFT JOIN candidate_skills cs
       ON cs.candidate_id = a.candidate_id AND cs.skill_id = js.skill_id
GROUP BY a.application_id;

ALTER TABLE helper_scores
    ADD PRIMARY KEY (application_id),
    ADD COLUMN p DOUBLE,
    ADD COLUMN r DOUBLE;

UPDATE helper_scores SET r = RAND() WHERE application_id > 0;

UPDATE helper_scores s
JOIN applications a ON a.application_id = s.application_id
JOIN candidates c ON c.candidate_id = a.candidate_id
SET s.p = (0.10 + 0.70 * COALESCE(s.req_met / NULLIF(s.req_total, 0), 0))
          * IF(c.location LIKE 'kano%', 0.6, 1);

UPDATE applications a
JOIN helper_scores s ON s.application_id = a.application_id
SET a.status = CASE
    WHEN s.r >= 0.90        THEN 'Applied'
    WHEN s.r >= s.p         THEN 'Rejected'
    WHEN s.r >= s.p * 0.55  THEN 'Shortlisted'
    WHEN s.r >= s.p * 0.30  THEN 'Interviewed'
    WHEN s.r >= s.p * 0.12  THEN 'Offered'
    ELSE 'Hired'
END;

-- ---------------------------------------------------------------------
-- PART 11: CLEAN UP HELPERS
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS helper_nums;
DROP TABLE IF EXISTS helper_titles;
DROP TABLE IF EXISTS helper_title_skills;
DROP TABLE IF EXISTS helper_pairs;
DROP TABLE IF EXISTS helper_extra;
DROP TABLE IF EXISTS helper_app_pairs;
DROP TABLE IF EXISTS helper_scores;

-- ---------------------------------------------------------------------
-- PART 12: CHECK THE RESULT
-- ---------------------------------------------------------------------
SELECT 'candidates' AS table_name, COUNT(*) AS row_count FROM candidates
UNION ALL SELECT 'employers',        COUNT(*) FROM employers
UNION ALL SELECT 'skills',           COUNT(*) FROM skills
UNION ALL SELECT 'jobs',             COUNT(*) FROM jobs
UNION ALL SELECT 'candidate_skills', COUNT(*) FROM candidate_skills
UNION ALL SELECT 'job_skills',       COUNT(*) FROM job_skills
UNION ALL SELECT 'demographics',     COUNT(*) FROM demographics
UNION ALL SELECT 'applications',     COUNT(*) FROM applications;

SELECT status, COUNT(*) AS applications
FROM applications
GROUP BY status
ORDER BY applications DESC;