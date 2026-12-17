-- Run scenarios 1-3 in one session after loading the project data and procedures.
CREATE TEMP TABLE transaction_demo_ids AS
SELECT
    (SELECT candidate_id FROM public.v_candidate_directory
     WHERE email = 'deniz.kaya@example.com') AS deniz_candidate,
    (SELECT posting_id FROM public.v_open_job_postings
     WHERE position_title = 'Production Supervisor') AS production_posting,
    (SELECT application_id FROM public.v_application_summary
     WHERE first_name = 'Ece' AND last_name = 'Demir'
       AND position_title = 'Logistics Coordinator') AS ece_application,
    (SELECT application_id FROM public.v_application_summary
     WHERE first_name = 'Deniz' AND last_name = 'Kaya'
       AND position_title = 'Software Developer') AS deniz_application,
    (SELECT employee_id FROM public.employees
     WHERE work_email = 'eren.yildiz@northbridge.example') AS interviewer,
    NULL::bigint AS demo_application_id;

-- 1. Submit an application and commit the transaction.
BEGIN;

DO $$
DECLARE
    ids record;
BEGIN
    SELECT * INTO STRICT ids FROM pg_temp.transaction_demo_ids;
    CALL public.submit_application(ids.deniz_candidate, ids.production_posting);

    UPDATE pg_temp.transaction_demo_ids
    SET demo_application_id = (
        SELECT application_id
        FROM public.applications
        WHERE candidate_id = ids.deniz_candidate
          AND posting_id = ids.production_posting
    );
END;
$$;

COMMIT;

SELECT a.candidate_id, a.posting_id, a.status
FROM public.applications AS a
JOIN pg_temp.transaction_demo_ids AS ids ON ids.demo_application_id = a.application_id;

-- Remove the application created by scenario 1.
DELETE FROM public.applications AS a
USING pg_temp.transaction_demo_ids AS ids
WHERE a.application_id = ids.demo_application_id;

-- 2. Roll back a new offer and its application status change.
BEGIN;

DO $$
DECLARE
    ids record;
BEGIN
    SELECT * INTO STRICT ids FROM pg_temp.transaction_demo_ids;
    CALL public.create_offer(ids.ece_application, 54000, 'TRY', CURRENT_DATE + 7);
END;
$$;

SELECT a.status AS application_status
FROM public.applications AS a
JOIN pg_temp.transaction_demo_ids AS ids ON ids.ece_application = a.application_id;

ROLLBACK;

SELECT a.status AS application_status, COUNT(o.offer_id) AS offer_count
FROM public.applications AS a
JOIN pg_temp.transaction_demo_ids AS ids ON ids.ece_application = a.application_id
LEFT JOIN public.offers AS o ON o.application_id = a.application_id
GROUP BY a.status;

-- 3. Roll back the offer while keeping the scheduled interview.
BEGIN;

DO $$
DECLARE
    ids record;
BEGIN
    SELECT * INTO STRICT ids FROM pg_temp.transaction_demo_ids;
    CALL public.schedule_interview(
        ids.deniz_application, ids.interviewer, CURRENT_TIMESTAMP + INTERVAL '3 days'
    );
END;
$$;

SAVEPOINT before_offer;

DO $$
DECLARE
    ids record;
BEGIN
    SELECT * INTO STRICT ids FROM pg_temp.transaction_demo_ids;
    CALL public.create_offer(ids.deniz_application, 55000, 'TRY', CURRENT_DATE + 7);
END;
$$;

ROLLBACK TO SAVEPOINT before_offer;

SELECT
    a.status AS application_status,
    (SELECT COUNT(*) FROM public.interviews AS i
     WHERE i.application_id = a.application_id AND i.status = 'scheduled') AS scheduled_interviews,
    (SELECT COUNT(*) FROM public.offers AS o
     WHERE o.application_id = a.application_id) AS offer_count
FROM public.applications AS a
JOIN pg_temp.transaction_demo_ids AS ids ON ids.deniz_application = a.application_id;

ROLLBACK;

DROP TABLE pg_temp.transaction_demo_ids;

/*
4. Test REPEATABLE READ using two psql sessions.

Resolve the following IDs in both sessions before starting any transaction:
SELECT application_id AS selin_app_id FROM public.v_application_summary
WHERE first_name = 'Selin' AND last_name = 'Aydin'
  AND position_title = 'Merchandise Planner'
\gset
SELECT application_id AS mert_app_id FROM public.v_application_summary
WHERE first_name = 'Mert' AND last_name = 'Celik'
  AND position_title = 'Risk Analyst'
\gset

Step 1 - Session A:
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT status FROM public.applications WHERE application_id = :selin_app_id;
-- Expected: submitted.

Step 2 - Session B:
BEGIN;
UPDATE public.applications SET status = 'under_review'
WHERE application_id = :selin_app_id AND status = 'submitted';
COMMIT;

Step 3 - Session A:
SELECT status FROM public.applications WHERE application_id = :selin_app_id;
-- Expected: submitted.
COMMIT;
SELECT status FROM public.applications WHERE application_id = :selin_app_id;
-- Expected: under_review.

Step 4 - Session A, restore the sample data:
UPDATE public.applications SET status = 'submitted'
WHERE application_id = :selin_app_id AND status = 'under_review';
*/

/*
5. Test row locking and deadlock detection in the same two psql sessions.
Resolve selin_app_id and mert_app_id again if using new sessions.

Step 1 - Session A:
BEGIN;
SELECT application_id FROM public.applications WHERE application_id = :selin_app_id FOR UPDATE;

Step 2 - Session B:
BEGIN;
SELECT application_id FROM public.applications WHERE application_id = :mert_app_id FOR UPDATE;

Step 3 - Session A:
SELECT application_id FROM public.applications WHERE application_id = :mert_app_id FOR UPDATE;
-- Session A waits for session B.

Step 4 - Session B, while A is waiting:
SELECT application_id FROM public.applications WHERE application_id = :selin_app_id FOR UPDATE;
-- Expected: PostgreSQL reports "deadlock detected" in one session.

Step 5 - Run separately in both sessions:
ROLLBACK;
-- Locking both rows in the same order prevents this deadlock.
*/
