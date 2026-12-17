-- 1. Count the applications for a job posting.
CREATE FUNCTION public.posting_application_count(p_posting_id bigint)
RETURNS bigint
LANGUAGE sql
STABLE
AS $$
    SELECT COUNT(*)
    FROM public.applications
    WHERE posting_id = p_posting_id;
$$;

SELECT public.posting_application_count(1) AS application_count;

-- 2. Count the completed interviews for a candidate.
CREATE FUNCTION public.candidate_completed_interview_count(p_candidate_id bigint)
RETURNS bigint
LANGUAGE sql
STABLE
AS $$
    SELECT COUNT(*)
    FROM public.interviews AS i
    INNER JOIN public.applications AS a
        ON a.application_id = i.application_id
    WHERE a.candidate_id = p_candidate_id
      AND i.status = 'completed';
$$;

SELECT public.candidate_completed_interview_count(1) AS completed_interviews;

-- 3. Calculate the average offer salary for a posting in one currency.
CREATE FUNCTION public.posting_average_offer_salary(p_posting_id bigint, p_currency text)
RETURNS numeric
LANGUAGE sql
STABLE
AS $$
    SELECT AVG(o.offered_salary)
    FROM public.offers AS o
    INNER JOIN public.applications AS a
        ON a.application_id = o.application_id
    WHERE a.posting_id = p_posting_id
      AND o.currency_code::text = p_currency;
$$;

SELECT public.posting_average_offer_salary(1, 'TRY') AS average_offer_salary;

-- 4. Find the next scheduled interview for an application.
CREATE FUNCTION public.application_next_interview(p_application_id bigint)
RETURNS timestamptz
LANGUAGE sql
STABLE
AS $$
    SELECT MIN(scheduled_at)
    FROM public.interviews
    WHERE application_id = p_application_id
      AND status = 'scheduled'
      AND scheduled_at >= CURRENT_TIMESTAMP;
$$;

SELECT public.application_next_interview(1) AS next_interview;

-- 5. Check whether a job posting is accepting applications today.
CREATE FUNCTION public.posting_accepts_applications(p_posting_id bigint)
RETURNS boolean
LANGUAGE sql
STABLE
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.job_postings
        WHERE posting_id = p_posting_id
          AND status = 'open'
          AND CURRENT_DATE BETWEEN opens_on AND closes_on
    );
$$;

SELECT public.posting_accepts_applications(1) AS accepts_applications;