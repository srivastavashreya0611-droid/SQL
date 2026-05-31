SELECT
    job_schedule_type,
    AVG(salary_year_avg) AS year_average,
    AVG(salary_hour_avg) AS hour_average
FROM job_postings_fact
WHERE 
    job_posted_date > '2023-06-01'
GROUP BY
    job_schedule_type;
--
SELECT
    EXTRACT(MONTH FROM job_posted_date AT TIME ZONE 'America/New_York') AS posted_month,
    COUNT(job_id) AS job_count
FROM job_postings_fact
WHERE
    EXTRACT(YEAR FROM job_posted_date) = 2023
GROUP BY
    EXTRACT(MONTH FROM job_posted_date AT TIME ZONE 'America/New_York')
ORDER BY
    posted_month;
--
SELECT
    c.name AS company_name
FROM job_postings_fact AS j
INNER JOIN company_dim AS c 
    ON j.company_id = c.company_id
WHERE
    j.job_health_insurance=TRUE AND
    EXTRACT(YEAR FROM j.job_posted_date) = 2023 AND
    EXTRACT(QUARTER FROM j.job_posted_date) = 2;
--
CREATE TABLE january_jobs AS
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date)=1;

CREATE TABLE february_jobs AS
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 2;

CREATE TABLE march_jobs AS
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 3;

CREATE TABLE april_jobs AS
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 4;

CREATE TABLE may_jobs AS
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 5;

CREATE TABLE june_jobs AS
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 6;

CREATE TABLE july_jobs AS
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 7;

CREATE TABLE august_jobs AS
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 8;

CREATE TABLE september_jobs AS
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 9;

CREATE TABLE october_jobs AS
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 10;

CREATE TABLE november_jobs AS
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 11;

CREATE TABLE december_jobs AS
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 12;
--
SELECT
    job_id,
    job_title,
    salary_year_avg,
    CASE
        WHEN salary_year_avg >= 100000 THEN 'High Salary'
        WHEN salary_year_avg BETWEEN 50000 AND 99999 THEN 'Medium Salary'
        ELSE 'Low Salary'
    END AS salary_category
FROM job_postings_fact
WHERE
    job_title LIKE '%Data Analyst%' AND
    salary_year_avg IS NOT NULL
ORDER BY
    salary_year_avg DESC;

--
WITH remote_jobs AS(
    SELECT
        skill_id,
        count(*) AS skill_count
    FROM skills_job_dim AS s
    INNER JOIN job_postings_fact as j
        ON s.job_id=j.job_id
    WHERE
        j.job_work_from_home= True
    GROUP BY
        skill_id
)

SELECT 
    s.skill_id,
    s.skills,
    skill_count
FROM remote_jobs AS r
INNER JOIN skills_dim AS s
    ON r.skill_id = s.skill_id
ORDER BY
    skill_count DESC
LIMIT 5;


--

SELECT
    s.skills,
    top_skills.skill_count
FROM (
    SELECT
        skill_id,
        COUNT(*) AS skill_count
    FROM  skills_job_dim 
    GROUP BY
        skill_id
    ORDER BY
        skill_count DESC
    LIMIT 5
) AS top_skills 
INNER JOIN skills_dim AS s
    ON top_skills.skill_id = s.skill_id
;

--
SELECT
    company_name,
    CASE
        WHEN job_count >50 THEN 'Large'
        WHEN job_count BETWEEN 10 AND 50 THEN 'Medium'
        ELSE 'Small'
    END AS job_count_category
FROM (
    SELECT 
        COUNT(*) AS job_count,
        c.name AS company_name
    FROM job_postings_fact AS j
    INNER JOIN company_dim AS c
        ON j.company_id = c.company_id
    GROUP BY 
        c.company_id
) AS company_job_counts;
--
SELECT
    j.job_id,
    s.skills,
    s.type
FROM january_jobs AS j
LEFT JOIN skills_job_dim AS sj
    ON j.job_id = sj.job_id
LEFT JOIN skills_dim AS s
    ON sj.skill_id = s.skill_id
WHERE
    j.salary_year_avg > 70000

UNION ALL

SELECT
    f.job_id,
    s.skills,
    s.type
FROM february_jobs AS f
LEFT JOIN skills_job_dim AS sj
    ON f.job_id = sj.job_id
LEFT JOIN skills_dim AS s
    ON sj.skill_id = s.skill_id
WHERE
    f.salary_year_avg > 70000

UNION ALL

SELECT
    m.job_id,
    s.skills,
    s.type
FROM march_jobs AS m
LEFT JOIN skills_job_dim AS sj
    ON m.job_id = sj.job_id
LEFT JOIN skills_dim AS s
    ON sj.skill_id = s.skill_id
WHERE
    m.salary_year_avg > 70000
;

--