-- 1. Count applications for each job posting.
SELECT
    jp.posting_id,
    p.title AS position_title,
    COUNT(a.application_id) AS application_count
FROM public.job_postings AS jp
INNER JOIN public.positions AS p
    ON p.position_id = jp.position_id
LEFT JOIN public.applications AS a
    ON a.posting_id = jp.posting_id
GROUP BY jp.posting_id, p.title
ORDER BY application_count DESC, jp.posting_id;

-- 2. Show application statuses with at least two records.
SELECT status, COUNT(*) AS application_count
FROM public.applications
GROUP BY status
HAVING COUNT(*) >= 2
ORDER BY application_count DESC, status;

-- 3. Summarize offered salaries by currency.
SELECT
    currency_code,
    COUNT(*) AS offer_count,
    ROUND(AVG(offered_salary), 2) AS average_salary,
    MIN(offered_salary) AS lowest_salary,
    MAX(offered_salary) AS highest_salary
FROM public.offers
GROUP BY currency_code
ORDER BY currency_code;

-- 4. Calculate the total salary of accepted offers by currency.
SELECT
    currency_code,
    SUM(offered_salary) AS total_accepted_salary
FROM public.offers
WHERE status = 'accepted'
GROUP BY currency_code
ORDER BY currency_code;

-- 5. Count interview records for each employee.
SELECT
    e.employee_id,
    e.work_email,
    COUNT(i.interview_id) AS interview_count
FROM public.employees AS e
LEFT JOIN public.interviews AS i
    ON i.interviewer_id = e.employee_id
GROUP BY e.employee_id, e.work_email
ORDER BY interview_count DESC, e.employee_id;

-- 6. Find candidates who applied to more than one posting.
WITH candidate_totals AS (
    SELECT candidate_id, COUNT(*) AS application_count
    FROM public.applications
    GROUP BY candidate_id
)
SELECT
    p.first_name,
    p.last_name,
    ct.application_count
FROM candidate_totals AS ct
INNER JOIN public.candidates AS c
    ON c.candidate_id = ct.candidate_id
INNER JOIN public.people AS p
    ON p.person_id = c.person_id
WHERE ct.application_count > 1
ORDER BY p.first_name, p.last_name;

-- 7. Count hires for each posting that resulted in a hire.
WITH hires_by_posting AS (
    SELECT posting_id, COUNT(*) AS hire_count
    FROM public.applications
    WHERE status = 'hired'
    GROUP BY posting_id
)
SELECT
    jp.posting_id,
    p.title AS position_title,
    h.hire_count
FROM hires_by_posting AS h
INNER JOIN public.job_postings AS jp
    ON jp.posting_id = h.posting_id
INNER JOIN public.positions AS p
    ON p.position_id = jp.position_id
ORDER BY h.hire_count DESC, jp.posting_id;

-- 8. Find postings with more applications than the average.
WITH posting_totals AS (
    SELECT
        jp.posting_id,
        p.title AS position_title,
        COUNT(a.application_id) AS application_count
    FROM public.job_postings AS jp
    INNER JOIN public.positions AS p
        ON p.position_id = jp.position_id
    LEFT JOIN public.applications AS a
        ON a.posting_id = jp.posting_id
    GROUP BY jp.posting_id, p.title
)
SELECT posting_id, position_title, application_count
FROM posting_totals
WHERE application_count > (
    SELECT AVG(application_count)
    FROM posting_totals
)
ORDER BY application_count DESC, posting_id;