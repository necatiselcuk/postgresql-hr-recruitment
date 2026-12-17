-- 1. List job postings with their company, department, and position.
SELECT
    jp.posting_id,
    c.name AS company_name,
    d.name AS department_name,
    p.title AS position_title,
    jp.status,
    jp.closes_on
FROM public.job_postings AS jp
INNER JOIN public.positions AS p
    ON p.position_id = jp.position_id
INNER JOIN public.departments AS d
    ON d.department_id = p.department_id
INNER JOIN public.companies AS c
    ON c.company_id = d.company_id
ORDER BY c.name, d.name, jp.posting_id;

-- 2. List all job postings and their applications, including postings with no applications.
SELECT
    jp.posting_id,
    p.title AS position_title,
    jp.status AS posting_status,
    a.application_id,
    a.status AS application_status
FROM public.job_postings AS jp
INNER JOIN public.positions AS p
    ON p.position_id = jp.position_id
LEFT JOIN public.applications AS a
    ON a.posting_id = jp.posting_id
ORDER BY jp.posting_id, a.application_id;

-- 3. List candidates and their skills, including candidates with no recorded skills.
SELECT
    c.candidate_id,
    p.first_name,
    p.last_name,
    s.name AS skill_name,
    cs.proficiency_level
FROM public.candidate_skills AS cs
RIGHT JOIN public.candidates AS c
    ON c.candidate_id = cs.candidate_id
INNER JOIN public.people AS p
    ON p.person_id = c.person_id
LEFT JOIN public.skills AS s
    ON s.skill_id = cs.skill_id
ORDER BY c.candidate_id, s.name;

-- 4. List people with a candidate record, an employee record, or both.
SELECT
    p.person_id,
    p.first_name,
    p.last_name,
    c.candidate_id,
    e.employee_id,
    CASE
        WHEN c.candidate_id IS NULL THEN 'Employee only'
        WHEN e.employee_id IS NULL THEN 'Candidate only'
        ELSE 'Candidate and employee'
    END AS record_type
FROM public.candidates AS c
FULL OUTER JOIN public.employees AS e
    ON e.person_id = c.person_id
INNER JOIN public.people AS p
    ON p.person_id = COALESCE(c.person_id, e.person_id)
ORDER BY p.person_id, e.employee_id;

-- 5. List employees and their managers.
SELECT
    e.employee_id,
    ep.first_name || ' ' || ep.last_name AS employee_name,
    m.employee_id AS manager_id,
    mp.first_name || ' ' || mp.last_name AS manager_name
FROM public.employees AS e
INNER JOIN public.people AS ep
    ON ep.person_id = e.person_id
LEFT JOIN public.employees AS m
    ON m.employee_id = e.manager_id
LEFT JOIN public.people AS mp
    ON mp.person_id = m.person_id
ORDER BY e.employee_id;

-- 6. Find candidates with a pending application and no interview for that application.
SELECT
    c.candidate_id,
    p.first_name,
    p.last_name
FROM public.candidates AS c
INNER JOIN public.people AS p
    ON p.person_id = c.person_id
WHERE EXISTS (
    SELECT 1
    FROM public.applications AS a
    WHERE a.candidate_id = c.candidate_id
      AND a.status IN ('submitted', 'under_review')
      AND NOT EXISTS (
          SELECT 1
          FROM public.interviews AS i
          WHERE i.application_id = a.application_id
      )
)
ORDER BY c.candidate_id;

-- 7. Compare applications with a completed interview or an accepted offer.
WITH completed_interviews AS (
    SELECT application_id
    FROM public.interviews
    WHERE status = 'completed'
),
accepted_offers AS (
    SELECT application_id
    FROM public.offers
    WHERE status = 'accepted'
),
both_records AS (
    SELECT application_id FROM completed_interviews
    INTERSECT
    SELECT application_id FROM accepted_offers
),
interview_only AS (
    SELECT application_id FROM completed_interviews
    EXCEPT
    SELECT application_id FROM accepted_offers
),
offer_only AS (
    SELECT application_id FROM accepted_offers
    EXCEPT
    SELECT application_id FROM completed_interviews
)
SELECT application_id, 'Interview and offer' AS hiring_group
FROM both_records
UNION
SELECT application_id, 'Interview only'
FROM interview_only
UNION
SELECT application_id, 'Offer only'
FROM offer_only
ORDER BY application_id;