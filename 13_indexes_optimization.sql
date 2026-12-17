-- 1. Index application lookups by job posting.
-- Before creating the index.
EXPLAIN ANALYZE
SELECT application_id, candidate_id, status
FROM public.applications
WHERE posting_id = 1;

CREATE INDEX idx_applications_posting_id
ON public.applications (posting_id);

-- After creating the index.
EXPLAIN ANALYZE
SELECT application_id, candidate_id, status
FROM public.applications
WHERE posting_id = 1;

-- 2. Index upcoming interviews by interviewer and date.
-- Before creating the index.
EXPLAIN ANALYZE
SELECT interview_id, application_id, scheduled_at
FROM public.interviews
WHERE interviewer_id = 1
  AND status = 'scheduled'
  AND scheduled_at >= CURRENT_TIMESTAMP
ORDER BY scheduled_at;

CREATE INDEX idx_interviews_interviewer_scheduled_at
ON public.interviews (interviewer_id, scheduled_at);

-- After creating the index.
EXPLAIN ANALYZE
SELECT interview_id, application_id, scheduled_at
FROM public.interviews
WHERE interviewer_id = 1
  AND status = 'scheduled'
  AND scheduled_at >= CURRENT_TIMESTAMP
ORDER BY scheduled_at;

-- 3. Index offer history by application and offer date.
-- Before creating the index.
EXPLAIN ANALYZE
SELECT offer_id, offered_on, offered_salary, currency_code, status
FROM public.offers
WHERE application_id = 1
ORDER BY offered_on DESC;

CREATE INDEX idx_offers_application_offered_on
ON public.offers (application_id, offered_on DESC);

-- After creating the index.
EXPLAIN ANALYZE
SELECT offer_id, offered_on, offered_salary, currency_code, status
FROM public.offers
WHERE application_id = 1
ORDER BY offered_on DESC;

-- 4. Index open job postings by closing date.
-- Before creating the index.
EXPLAIN ANALYZE
SELECT posting_id, position_id, closes_on
FROM public.job_postings
WHERE status = 'open'
  AND closes_on >= CURRENT_DATE
ORDER BY closes_on;

CREATE INDEX idx_job_postings_status_closes_on
ON public.job_postings (status, closes_on);

-- After creating the index.
EXPLAIN ANALYZE
SELECT posting_id, position_id, closes_on
FROM public.job_postings
WHERE status = 'open'
  AND closes_on >= CURRENT_DATE
ORDER BY closes_on;

-- 5. Index direct reports by manager.
-- Before creating the index.
EXPLAIN ANALYZE
SELECT employee_id, position_id, work_email
FROM public.employees
WHERE manager_id = 1;

CREATE INDEX idx_employees_manager_id
ON public.employees (manager_id);

-- After creating the index.
EXPLAIN ANALYZE
SELECT employee_id, position_id, work_email
FROM public.employees
WHERE manager_id = 1;