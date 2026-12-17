BEGIN;

ALTER TABLE public.departments
    ADD CONSTRAINT departments_company_fk FOREIGN KEY (company_id)
        REFERENCES public.companies (company_id),
    ADD CONSTRAINT departments_company_name_uq UNIQUE (company_id, name);

ALTER TABLE public.positions
    ADD CONSTRAINT positions_department_fk FOREIGN KEY (department_id)
        REFERENCES public.departments (department_id);

ALTER TABLE public.job_postings
    ADD CONSTRAINT job_postings_position_fk FOREIGN KEY (position_id)
        REFERENCES public.positions (position_id),
    ADD CONSTRAINT job_postings_dates_check CHECK (closes_on >= opens_on),
    ADD CONSTRAINT job_postings_status_check CHECK (status IN ('draft', 'open', 'closed'));

ALTER TABLE public.people
    ADD CONSTRAINT people_email_uq UNIQUE (email);

ALTER TABLE public.candidates
    ADD CONSTRAINT candidates_person_fk FOREIGN KEY (person_id)
        REFERENCES public.people (person_id),
    ADD CONSTRAINT candidates_person_uq UNIQUE (person_id);

ALTER TABLE public.skills
    ADD CONSTRAINT skills_name_uq UNIQUE (name);

ALTER TABLE public.candidate_skills
    ADD CONSTRAINT candidate_skills_candidate_fk FOREIGN KEY (candidate_id)
        REFERENCES public.candidates (candidate_id),
    ADD CONSTRAINT candidate_skills_skill_fk FOREIGN KEY (skill_id)
        REFERENCES public.skills (skill_id),
    ADD CONSTRAINT candidate_skills_level_check CHECK (proficiency_level BETWEEN 1 AND 5);

ALTER TABLE public.applications
    ADD CONSTRAINT applications_candidate_fk FOREIGN KEY (candidate_id)
        REFERENCES public.candidates (candidate_id),
    ADD CONSTRAINT applications_posting_fk FOREIGN KEY (posting_id)
        REFERENCES public.job_postings (posting_id),
    ADD CONSTRAINT applications_candidate_posting_uq UNIQUE (candidate_id, posting_id),
    ADD CONSTRAINT applications_status_check
        CHECK (status IN ('submitted', 'under_review', 'interviewing', 'offered',
                          'hired', 'rejected', 'withdrawn'));

ALTER TABLE public.interviews
    ADD CONSTRAINT interviews_application_fk FOREIGN KEY (application_id)
        REFERENCES public.applications (application_id),
    ADD CONSTRAINT interviews_interviewer_fk FOREIGN KEY (interviewer_id)
        REFERENCES public.employees (employee_id),
    ADD CONSTRAINT interviews_status_check CHECK (status IN ('scheduled', 'completed', 'cancelled'));

ALTER TABLE public.offers
    ADD CONSTRAINT offers_application_fk FOREIGN KEY (application_id)
        REFERENCES public.applications (application_id),
    ADD CONSTRAINT offers_salary_check CHECK (offered_salary > 0 AND offered_salary < 'Infinity'::numeric),
    ADD CONSTRAINT offers_currency_check CHECK (currency_code ~ '^[A-Z]{3}$'),
    ADD CONSTRAINT offers_dates_check CHECK (expires_on >= offered_on),
    ADD CONSTRAINT offers_status_check CHECK (status IN ('pending', 'accepted', 'rejected', 'expired'));

ALTER TABLE public.employees
    ADD CONSTRAINT employees_person_fk FOREIGN KEY (person_id)
        REFERENCES public.people (person_id),
    ADD CONSTRAINT employees_position_fk FOREIGN KEY (position_id)
        REFERENCES public.positions (position_id),
    ADD CONSTRAINT employees_offer_fk FOREIGN KEY (offer_id)
        REFERENCES public.offers (offer_id),
    ADD CONSTRAINT employees_manager_fk FOREIGN KEY (manager_id)
        REFERENCES public.employees (employee_id),
    ADD CONSTRAINT employees_offer_uq UNIQUE (offer_id),
    ADD CONSTRAINT employees_work_email_uq UNIQUE (work_email),
    ADD CONSTRAINT employees_not_own_manager_check CHECK (manager_id <> employee_id);

ALTER TABLE public.contracts
    ADD CONSTRAINT contracts_employee_fk FOREIGN KEY (employee_id)
        REFERENCES public.employees (employee_id),
    ADD CONSTRAINT contracts_dates_check CHECK (ends_on >= starts_on);

COMMIT;
