-- 1. Show job postings that are currently open for applications.
CREATE VIEW public.v_open_job_postings AS
SELECT
    jp.posting_id,
    c.name AS company_name,
    p.title AS position_title,
    jp.closes_on
FROM public.job_postings AS jp
INNER JOIN public.positions AS p
    ON p.position_id = jp.position_id
INNER JOIN public.departments AS d
    ON d.department_id = p.department_id
INNER JOIN public.companies AS c
    ON c.company_id = d.company_id
WHERE jp.status = 'open'
  AND CURRENT_DATE BETWEEN jp.opens_on AND jp.closes_on;

SELECT *
FROM public.v_open_job_postings
ORDER BY closes_on, posting_id;

-- 2. Show candidate contact details and registration dates.
CREATE VIEW public.v_candidate_directory AS
SELECT
    c.candidate_id,
    p.first_name,
    p.last_name,
    p.email,
    c.registered_at
FROM public.candidates AS c
INNER JOIN public.people AS p
    ON p.person_id = c.person_id;

SELECT *
FROM public.v_candidate_directory
ORDER BY candidate_id;

-- 3. Show applications with candidate names and position titles.
CREATE VIEW public.v_application_summary AS
SELECT
    a.application_id,
    c.first_name,
    c.last_name,
    p.title AS position_title,
    a.applied_at,
    a.status AS application_status
FROM public.applications AS a
INNER JOIN public.v_candidate_directory AS c
    ON c.candidate_id = a.candidate_id
INNER JOIN public.job_postings AS jp
    ON jp.posting_id = a.posting_id
INNER JOIN public.positions AS p
    ON p.position_id = jp.position_id;

SELECT *
FROM public.v_application_summary
ORDER BY application_id;

-- 4. Show interview dates, candidates, and interviewers.
CREATE VIEW public.v_interview_schedule AS
SELECT
    i.interview_id,
    i.application_id,
    a.first_name || ' ' || a.last_name AS candidate_name,
    a.position_title,
    p.first_name || ' ' || p.last_name AS interviewer_name,
    i.scheduled_at,
    i.status AS interview_status
FROM public.interviews AS i
INNER JOIN public.v_application_summary AS a
    ON a.application_id = i.application_id
INNER JOIN public.employees AS e
    ON e.employee_id = i.interviewer_id
INNER JOIN public.people AS p
    ON p.person_id = e.person_id;

SELECT *
FROM public.v_interview_schedule
ORDER BY scheduled_at, interview_id;

-- 5. Show salary offers with candidate and position details.
CREATE VIEW public.v_offer_summary AS
SELECT
    o.offer_id,
    o.application_id,
    a.first_name || ' ' || a.last_name AS candidate_name,
    a.position_title,
    o.offered_salary,
    o.currency_code,
    o.offered_on,
    o.expires_on,
    o.status AS offer_status
FROM public.offers AS o
INNER JOIN public.v_application_summary AS a
    ON a.application_id = o.application_id;

SELECT *
FROM public.v_offer_summary
ORDER BY offer_id;