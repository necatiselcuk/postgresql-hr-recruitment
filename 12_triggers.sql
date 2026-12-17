-- 1. Check that the application date is within the posting period.
CREATE FUNCTION public.check_application_date()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM public.job_postings
        WHERE posting_id = NEW.posting_id
          AND NEW.applied_at::date BETWEEN opens_on AND closes_on
    ) THEN
        RAISE EXCEPTION 'Application date must be within the posting period.'
            USING ERRCODE = '23514';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_check_application_date
BEFORE INSERT OR UPDATE OF posting_id, applied_at ON public.applications
FOR EACH ROW
EXECUTE FUNCTION public.check_application_date();

-- 2. Prevent interviews from being scheduled before the application.
CREATE FUNCTION public.check_interview_date()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM public.applications
        WHERE application_id = NEW.application_id
          AND NEW.scheduled_at < applied_at
    ) THEN
        RAISE EXCEPTION 'The interview date cannot be before the application date.'
            USING ERRCODE = '23514';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_check_interview_date
BEFORE INSERT OR UPDATE OF application_id, scheduled_at ON public.interviews
FOR EACH ROW
EXECUTE FUNCTION public.check_interview_date();

-- 3. Prevent acceptance outside the offer's validity period.
CREATE FUNCTION public.check_offer_acceptance_date()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.status = 'accepted'
       AND CURRENT_DATE NOT BETWEEN NEW.offered_on AND NEW.expires_on THEN
        RAISE EXCEPTION 'The offer can only be accepted during its validity period.'
            USING ERRCODE = '23514';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_check_offer_acceptance_date
BEFORE INSERT OR UPDATE OF status ON public.offers
FOR EACH ROW
EXECUTE FUNCTION public.check_offer_acceptance_date();

-- 4. Check that an employee's offer was accepted by that person.
CREATE FUNCTION public.check_employee_offer()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.offer_id IS NOT NULL AND NOT EXISTS (
        SELECT 1
        FROM public.offers AS o
        INNER JOIN public.applications AS a
            ON a.application_id = o.application_id
        INNER JOIN public.candidates AS c
            ON c.candidate_id = a.candidate_id
        WHERE o.offer_id = NEW.offer_id
          AND o.status = 'accepted'
          AND c.person_id = NEW.person_id
    ) THEN
        RAISE EXCEPTION 'The employee must be linked to their own accepted offer.'
            USING ERRCODE = '23514';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_check_employee_offer
BEFORE INSERT OR UPDATE OF offer_id, person_id ON public.employees
FOR EACH ROW
EXECUTE FUNCTION public.check_employee_offer();

-- 5. Prevent contracts from starting before the employee's hire date.
CREATE FUNCTION public.check_contract_start_date()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM public.employees
        WHERE employee_id = NEW.employee_id
          AND NEW.starts_on < hired_on
    ) THEN
        RAISE EXCEPTION 'The contract cannot start before the employee was hired.'
            USING ERRCODE = '23514';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_check_contract_start_date
BEFORE INSERT OR UPDATE OF employee_id, starts_on ON public.contracts
FOR EACH ROW
EXECUTE FUNCTION public.check_contract_start_date();

