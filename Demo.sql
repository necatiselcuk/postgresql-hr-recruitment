-- 1. Show the open postings and select the demo candidate and interviewer.
SELECT posting_id, company_name, position_title, closes_on
FROM public.v_open_job_postings
ORDER BY closes_on, posting_id;

BEGIN;

CREATE TEMP TABLE hiring_demo ON COMMIT DROP AS
SELECT c.candidate_id, j.posting_id, e.employee_id AS interviewer_id,
    NULL::bigint AS application_id, NULL::bigint AS offer_id
FROM public.v_candidate_directory AS c
CROSS JOIN public.v_open_job_postings AS j
CROSS JOIN public.employees AS e
WHERE c.email = 'deniz.kaya@example.com'
  AND j.company_name = 'Meridian Manufacturing'
  AND j.position_title = 'Production Supervisor'
  AND e.work_email = 'ada.tas@meridian.example';

-- 2. Submit the application.
DO $$
DECLARE
    demo record;
BEGIN
    SELECT * INTO STRICT demo FROM pg_temp.hiring_demo;
    CALL public.submit_application(demo.candidate_id, demo.posting_id);

    UPDATE pg_temp.hiring_demo
    SET application_id = (
        SELECT a.application_id
        FROM public.applications AS a
        WHERE a.candidate_id = demo.candidate_id AND a.posting_id = demo.posting_id
    );
END;
$$;

SELECT a.first_name, a.last_name, a.position_title, a.application_status
FROM public.v_application_summary AS a
JOIN pg_temp.hiring_demo AS d ON d.application_id = a.application_id;

-- 3. Schedule an interview with Ada Tas.
DO $$
DECLARE
    demo record;
BEGIN
    SELECT * INTO STRICT demo FROM pg_temp.hiring_demo;
    CALL public.schedule_interview(
        demo.application_id, demo.interviewer_id, CURRENT_TIMESTAMP + INTERVAL '1 day'
    );
END;
$$;

SELECT i.candidate_name, i.interviewer_name, i.scheduled_at, i.interview_status
FROM public.v_interview_schedule AS i
JOIN pg_temp.hiring_demo AS d ON d.application_id = i.application_id;

-- 4. Create and accept a salary offer.
DO $$
DECLARE
    demo record;
    new_offer_id bigint;
BEGIN
    SELECT * INTO STRICT demo FROM pg_temp.hiring_demo;
    CALL public.create_offer(demo.application_id, 54000, 'TRY', CURRENT_DATE + 7);

    SELECT o.offer_id INTO STRICT new_offer_id
    FROM public.offers AS o
    WHERE o.application_id = demo.application_id AND o.status = 'pending';

    CALL public.accept_offer(new_offer_id);
    UPDATE pg_temp.hiring_demo SET offer_id = new_offer_id;
END;
$$;

SELECT o.candidate_name, o.offered_salary, o.currency_code, o.offer_status
FROM public.v_offer_summary AS o
JOIN pg_temp.hiring_demo AS d ON d.offer_id = o.offer_id;

-- 5. Hire the candidate and show the new contract.
DO $$
DECLARE
    demo record;
BEGIN
    SELECT * INTO STRICT demo FROM pg_temp.hiring_demo;
    CALL public.hire_candidate(demo.offer_id, 'deniz.demo@meridian.example');
END;
$$;

SELECT a.first_name, a.last_name, a.application_status, e.work_email, c.contract_type
FROM pg_temp.hiring_demo AS d
JOIN public.v_application_summary AS a ON a.application_id = d.application_id
JOIN public.employees AS e ON e.offer_id = d.offer_id
JOIN public.contracts AS c ON c.employee_id = e.employee_id;

-- 6. Undo the demo changes so the same scenario can be run again.
ROLLBACK;

SELECT COUNT(*) AS remaining_demo_employees
FROM public.employees
WHERE work_email = 'deniz.demo@meridian.example';
