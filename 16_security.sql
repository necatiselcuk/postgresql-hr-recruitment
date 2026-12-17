-- Create the roles used by the HR system.
CREATE ROLE group13_hr_admin NOLOGIN;
CREATE ROLE group13_recruiter NOLOGIN;
CREATE ROLE group13_report_reader NOLOGIN;

-- Create one demo user for each role.
CREATE USER group13_admin_user;
CREATE USER group13_recruiter_user;
CREATE USER group13_reader_user;

GRANT group13_hr_admin TO group13_admin_user;
GRANT group13_recruiter TO group13_recruiter_user;
GRANT group13_report_reader TO group13_reader_user;

-- Give the roles access to objects in the public schema.
GRANT USAGE ON SCHEMA public
TO group13_hr_admin, group13_recruiter, group13_report_reader;

-- HR admins can read and manage project records.
GRANT SELECT, INSERT, UPDATE, DELETE
ON ALL TABLES IN SCHEMA public TO group13_hr_admin;

-- Recruiters can read candidate and job information.
GRANT SELECT ON public.people, public.candidates,
    public.positions, public.job_postings
TO group13_recruiter;

-- Recruiters can manage applications and interviews.
GRANT SELECT, INSERT, UPDATE ON public.applications, public.interviews
TO group13_recruiter;

-- Report readers can list positions and job postings.
GRANT SELECT ON public.positions, public.job_postings
TO group13_report_reader;

-- Remove any public read access to salary and contract records.
REVOKE SELECT ON public.offers, public.contracts FROM PUBLIC;

-- Test allowed and denied access as the report reader.
BEGIN;
SET LOCAL ROLE group13_reader_user;

SELECT current_user AS tested_user, COUNT(*) AS posting_count
FROM public.job_postings;

DO $$
BEGIN
    PERFORM offered_salary FROM public.offers LIMIT 1;
    RAISE EXCEPTION 'Report reader should not be able to read offer salaries.';
EXCEPTION
    WHEN insufficient_privilege THEN
        RAISE NOTICE 'Access denied as expected.';
END;
$$;

ROLLBACK;