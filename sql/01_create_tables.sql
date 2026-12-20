CREATE SCHEMA IF NOT EXISTS job_match;
USE job_match;

-- Drop children first, parents last
DROP TABLE IF EXISTS applications;
DROP TABLE IF EXISTS demographics;
DROP TABLE IF EXISTS job_skills;
DROP TABLE IF EXISTS candidate_skills;
DROP TABLE IF EXISTS jobs;
DROP TABLE IF EXISTS skills;
DROP TABLE IF EXISTS employers;
DROP TABLE IF EXISTS candidates;

-- 1. candidates
CREATE TABLE candidates (
    candidate_id         INT AUTO_INCREMENT PRIMARY KEY,
    first_name           VARCHAR(100) NOT NULL,
    last_name            VARCHAR(100) NOT NULL,
    email                VARCHAR(100) NOT NULL UNIQUE,
    location             VARCHAR(255) NOT NULL,
    years_of_experience  INT CHECK (years_of_experience >= 0),
    consent_given        BOOLEAN NOT NULL DEFAULT FALSE,
    created_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 2. employers
CREATE TABLE employers (
    employer_id  INT AUTO_INCREMENT PRIMARY KEY,
    name         VARCHAR(255) NOT NULL,
    industry     VARCHAR(255) NOT NULL,
    location     VARCHAR(255) NOT NULL,
    hiring       BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

-- 3. skills
CREATE TABLE skills (
    skill_id    INT AUTO_INCREMENT PRIMARY KEY,
    skill_name  VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- 4. jobs
CREATE TABLE jobs (
    job_id             INT AUTO_INCREMENT PRIMARY KEY,
    employer_id        INT NOT NULL,
    job_title          VARCHAR(150) NOT NULL,
    location           VARCHAR(255) NOT NULL,
    work_mode          ENUM('Onsite', 'Hybrid', 'Remote') NOT NULL DEFAULT 'Onsite',
    min_req_years_exp  INT NOT NULL DEFAULT 0 CHECK (min_req_years_exp >= 0),
    salary             DECIMAL(12,2) NOT NULL CHECK (salary > 0),
    status             ENUM('Open', 'Closed', 'Filled') NOT NULL DEFAULT 'Open',
    posted_date        DATE NOT NULL DEFAULT (CURRENT_DATE),
    FOREIGN KEY (employer_id) REFERENCES employers(employer_id)
) ENGINE=InnoDB;

-- 5. candidate_skills
CREATE TABLE candidate_skills (
    candidate_id  INT NOT NULL,
    skill_id      INT NOT NULL,
    proficiency   TINYINT NOT NULL CHECK (proficiency BETWEEN 1 AND 5),
    PRIMARY KEY (candidate_id, skill_id),
    FOREIGN KEY (candidate_id) REFERENCES candidates(candidate_id),
    FOREIGN KEY (skill_id)     REFERENCES skills(skill_id)
) ENGINE=InnoDB;

-- 6. job_skills
CREATE TABLE job_skills (
    job_id           INT NOT NULL,
    skill_id         INT NOT NULL,
    is_required      BOOLEAN NOT NULL DEFAULT TRUE,
    min_proficiency  TINYINT NOT NULL DEFAULT 1 CHECK (min_proficiency BETWEEN 1 AND 5),
    PRIMARY KEY (job_id, skill_id),
    FOREIGN KEY (job_id)   REFERENCES jobs(job_id),
    FOREIGN KEY (skill_id) REFERENCES skills(skill_id)
) ENGINE=InnoDB;

-- 7. applications
CREATE TABLE applications (
    application_id  INT AUTO_INCREMENT PRIMARY KEY,
    candidate_id    INT NOT NULL,
    job_id          INT NOT NULL,
    status          ENUM('Applied', 'Shortlisted', 'Interviewed', 'Offered', 'Hired', 'Rejected')
                    NOT NULL DEFAULT 'Applied',
    applied_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (candidate_id, job_id),
    FOREIGN KEY (candidate_id) REFERENCES candidates(candidate_id),
    FOREIGN KEY (job_id)       REFERENCES jobs(job_id)
) ENGINE=InnoDB;

-- 8. demographics (sensitive, kept apart on purpose)
CREATE TABLE demographics (
    candidate_id  INT PRIMARY KEY,
    gender        ENUM('Male', 'Female', 'Other', 'Undisclosed') NOT NULL DEFAULT 'Undisclosed',
    age_band      ENUM('18-24', '25-34', '35-44', '45+') NOT NULL,
    FOREIGN KEY (candidate_id) REFERENCES candidates(candidate_id)
) ENGINE=InnoDB;

SHOW TABLE STATUS FROM job_match;