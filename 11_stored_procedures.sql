-- 1. Submit an application to an open job posting.
CREATE PROCEDURE public.submit_application(p_candidate_id bigint, p_posting_id bigint)
LANGUAGE plpgsql
AS $$
BEGIN
    IF NOT public.posting_accepts_applications(p_posting_id) THEN
        RAISE EXCEPTION 'Job posting % is not accepting applications.', p_posting_id;
    END IF;

    INSERT INTO public.applications (candidate_id, posting_id)
    VALUES (p_candidate_id, p_posting_id);
END;
$$;

-- 2. Schedule an interview for an active application.
CREATE PROCEDURE public.schedule_interview(
    p_application_id bigint,
    p_interviewer_id bigint,
    p_scheduled_at timestamptz
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_scheduled_at IS NULL OR p_scheduled_at <= CURRENT_TIMESTAMP THEN
        RAISE EXCEPTION 'The interview must be scheduled for a future date.';
    END IF;

    UPDATE public.applications
    SET status = 'interviewing'
    WHERE application_id = p_application_id
      AND status IN ('submitted', 'under_review', 'interviewing');

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Application % cannot be scheduled for an interview.', p_application_id;
    END IF;

    INSERT INTO public.interviews (application_id, interviewer_id, scheduled_at)
    VALUES (p_application_id, p_interviewer_id, p_scheduled_at);
END;
$$;

-- 3. Create a salary offer for an application.
CREATE PROCEDURE public.create_offer(
    p_application_id bigint,
    p_salary numeric,
    p_currency text,
    p_expires_on date
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_expires_on IS NULL OR p_expires_on <= CURRENT_DATE THEN
        RAISE EXCEPTION 'The offer expiration date must be in the future.';
    END IF;

    UPDATE public.applications
    SET status = 'offered'
    WHERE application_id = p_application_id
      AND status IN ('interviewing', 'offered');

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Application % cannot receive an offer.', p_application_id;
    END IF;

    INSERT INTO public.offers (application_id, offered_salary, currency_code, expires_on)
    VALUES (p_application_id, p_salary, p_currency, p_expires_on);
END;
$$;

-- 4. Accept a pending offer that is still valid.
CREATE PROCEDURE public.accept_offer(p_offer_id bigint)
LANGUAGE plpgsql
AS $$
BEGIN
    PERFORM 1
    FROM public.applications AS a
    INNER JOIN public.offers AS o
        ON o.application_id = a.application_id
    WHERE o.offer_id = p_offer_id
      AND a.status = 'offered'
    FOR UPDATE OF a;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Offer % does not belong to an application awaiting an offer decision.', p_offer_id;
    END IF;

    UPDATE public.offers AS o
    SET status = 'accepted'
    WHERE o.offer_id = p_offer_id
      AND o.status = 'pending'
      AND CURRENT_DATE BETWEEN o.offered_on AND o.expires_on
      AND NOT EXISTS (
          SELECT 1
          FROM public.offers AS accepted
          WHERE accepted.application_id = o.application_id
            AND accepted.status = 'accepted'
      );

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Offer % cannot be accepted.', p_offer_id;
    END IF;
END;
$$;

-- 5. Hire a candidate from an accepted offer and create a contract.
CREATE PROCEDURE public.hire_candidate(p_offer_id bigint, p_work_email text)
LANGUAGE plpgsql
AS $$
DECLARE
    v_employee_id bigint;
BEGIN
    UPDATE public.applications AS a
    SET status = 'hired'
    FROM public.offers AS o
    WHERE o.offer_id = p_offer_id
      AND o.application_id = a.application_id
      AND o.status = 'accepted'
      AND a.status = 'offered';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Offer % cannot be used to hire a candidate.', p_offer_id;
    END IF;

    INSERT INTO public.employees
        (person_id, position_id, offer_id, hired_on, work_email)
    SELECT c.person_id, jp.position_id, o.offer_id, CURRENT_DATE, p_work_email
    FROM public.offers AS o
    INNER JOIN public.applications AS a
        ON a.application_id = o.application_id
    INNER JOIN public.candidates AS c
        ON c.candidate_id = a.candidate_id
    INNER JOIN public.job_postings AS jp
        ON jp.posting_id = a.posting_id
    WHERE o.offer_id = p_offer_id
    RETURNING employee_id INTO v_employee_id;

    INSERT INTO public.contracts (employee_id, starts_on, contract_type)
    VALUES (v_employee_id, CURRENT_DATE, 'permanent');
END;
$$;

