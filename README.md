# Job Match Database (MySQL)

A relational data model for matching candidates to jobs, built in MySQL 8.0 as a SQL portfolio project. It covers schema design, synthetic data generation, and (in progress) data cleaning and a fairness analysis of hiring outcomes.

> **Status: work in progress.** The schema and sample data are done. Analysis queries are being added.

## ER diagram

![ER diagram](docs/er_diagram.png)

## Tables

| Table | Purpose |
|---|---|
| `candidates` | People looking for work (location, years of experience, consent flag) |
| `employers` | Companies that post jobs |
| `jobs` | Job postings (title, location, work mode, salary, status) |
| `skills` | Master list of 40 skills |
| `candidate_skills` | Skills a candidate holds, with proficiency 1-5 |
| `job_skills` | Skills a job needs, flagged required/optional with a minimum proficiency |
| `applications` | A candidate applying to a job, with pipeline status |
| `demographics` | Gender and age band, **kept in a separate table on purpose** because it is sensitive |

## Sample data (all synthetic)

About 3,000 candidates, 60 employers, 600 jobs and roughly 9,500 applications. All names, companies and emails are invented. Locations are Nigerian states, and salaries are monthly figures in naira. Some candidate location spellings are deliberately messy (case and suffix differences) to practise data cleaning.

## How to run

1. Open **MySQL Workbench** and connect to a MySQL 8.0+ server.
2. Run `sql/01_create_tables.sql` (creates the `job_match` schema and tables).
3. Run `sql/02_load_sample_data.sql` (wipes and reloads the data; safe to re-run).
4. The last queries in the loader print row counts and the application status breakdown as a check.

In Workbench, click the lightning bolt with nothing selected so the whole script runs.

## Folder layout

```
sql/      create-table and data-loading scripts
model/    MySQL Workbench model (.mwb), editable
docs/     ER diagram image
```

## Roadmap

- [ ] Clean the messy location values
- [ ] Skill-match scoring query (candidate vs job)
- [ ] Fairness analysis of outcomes by location, gender and age band
- [ ] Written findings

## Author

Abdulsamad Lawal, Data Engineer
