-- Add sample companies from different industries.
INSERT INTO public.companies (name, industry)
VALUES
    ('Northbridge Software', 'Technology'),
    ('Blue Harbor Logistics', 'Logistics'),
    ('Cedarline Health', 'Healthcare'),
    ('Atlas Retail', 'Retail'),
    ('Silver Oak Finance', 'Finance'),
    ('Brightway Energy', 'Energy'),
    ('Greenfield Foods', 'Food Production'),
    ('Meridian Manufacturing', 'Manufacturing'),
    ('Clearwater Media', 'Media'),
    ('Summit Learning', 'Education');

-- Add one department for each sample company.
INSERT INTO public.departments (company_id, name)
SELECT c.company_id, d.department_name
FROM (VALUES
    ('Northbridge Software', 'Engineering'),
    ('Blue Harbor Logistics', 'Operations'),
    ('Cedarline Health', 'Clinical Services'),
    ('Atlas Retail', 'Merchandising'),
    ('Silver Oak Finance', 'Risk Management'),
    ('Brightway Energy', 'Field Operations'),
    ('Greenfield Foods', 'Quality Assurance'),
    ('Meridian Manufacturing', 'Production'),
    ('Clearwater Media', 'Editorial'),
    ('Summit Learning', 'Curriculum')
) AS d(company_name, department_name)
INNER JOIN public.companies AS c
    ON c.name = d.company_name;

-- Add one position for each sample department.
INSERT INTO public.positions (department_id, title)
SELECT d.department_id, p.position_title
FROM (VALUES
    ('Engineering', 'Software Developer'),
    ('Operations', 'Logistics Coordinator'),
    ('Clinical Services', 'Clinical Coordinator'),
    ('Merchandising', 'Merchandise Planner'),
    ('Risk Management', 'Risk Analyst'),
    ('Field Operations', 'Field Technician'),
    ('Quality Assurance', 'Food Quality Specialist'),
    ('Production', 'Production Supervisor'),
    ('Editorial', 'Content Editor'),
    ('Curriculum', 'Curriculum Designer')
) AS p(department_name, position_title)
INNER JOIN public.departments AS d
    ON d.name = p.department_name;

-- Add job postings with different statuses and application periods.
INSERT INTO public.job_postings
    (position_id, description, opens_on, closes_on, status)
SELECT p.position_id, j.description,
    CURRENT_DATE + j.open_offset,
    CURRENT_DATE + j.close_offset,
    j.status
FROM (VALUES
    ('Software Developer', 'Develop internal software tools.', -7, 21, 'open'),
    ('Logistics Coordinator', 'Coordinate daily shipments.', -5, 14, 'open'),
    ('Clinical Coordinator', 'Organize clinic schedules.', -25, -2, 'closed'),
    ('Merchandise Planner', 'Plan seasonal product ranges.', -3, 18, 'open'),
    ('Risk Analyst', 'Review financial risks.', -30, -5, 'closed'),
    ('Field Technician', 'Maintain field equipment.', 5, 30, 'draft'),
    ('Food Quality Specialist', 'Review product quality checks.', -8, 20, 'open'),
    ('Production Supervisor', 'Oversee production shifts.', -6, 15, 'open'),
    ('Content Editor', 'Edit articles for publication.', -20, -1, 'closed'),
    ('Curriculum Designer', 'Develop training materials.', 3, 24, 'draft')
) AS j(position_title, description, open_offset, close_offset, status)
INNER JOIN public.positions AS p
    ON p.title = j.position_title;

-- Add sample people for candidate and employee records.
INSERT INTO public.people (first_name, last_name, email)
VALUES
    ('Deniz', 'Kaya', 'deniz.kaya@example.com'),
    ('Ece', 'Demir', 'ece.demir@example.com'),
    ('Arda', 'Yilmaz', 'arda.yilmaz@example.com'),
    ('Selin', 'Aydin', 'selin.aydin@example.com'),
    ('Mert', 'Celik', 'mert.celik@example.com'),
    ('Zeynep', 'Arslan', 'zeynep.arslan@example.com'),
    ('Kerem', 'Dogan', 'kerem.dogan@example.com'),
    ('Elif', 'Sahin', 'elif.sahin@example.com'),
    ('Can', 'Aksoy', 'can.aksoy@example.com'),
    ('Duru', 'Koc', 'duru.koc@example.com'),
    ('Eren', 'Yildiz', 'eren.yildiz@example.com'),
    ('Buse', 'Kurt', 'buse.kurt@example.com'),
    ('Emre', 'Ozkan', 'emre.ozkan@example.com'),
    ('Ada', 'Tas', 'ada.tas@example.com'),
    ('Bora', 'Acar', 'bora.acar@example.com');

-- Register ten sample people as candidates.
INSERT INTO public.candidates (person_id, registered_at)
SELECT person_id, CURRENT_TIMESTAMP - INTERVAL '40 days'
FROM public.people
WHERE email IN (
    'deniz.kaya@example.com',
    'ece.demir@example.com',
    'arda.yilmaz@example.com',
    'selin.aydin@example.com',
    'mert.celik@example.com',
    'zeynep.arslan@example.com',
    'kerem.dogan@example.com',
    'elif.sahin@example.com',
    'can.aksoy@example.com',
    'duru.koc@example.com'
);

-- Add skills relevant to the sample job postings.
INSERT INTO public.skills (name)
VALUES
    ('SQL'),
    ('Python'),
    ('Data Analysis'),
    ('Inventory Management'),
    ('Patient Scheduling'),
    ('Financial Analysis'),
    ('Equipment Maintenance'),
    ('Quality Control'),
    ('Copy Editing'),
    ('Instructional Design');

-- Assign skills and proficiency levels to sample candidates.
INSERT INTO public.candidate_skills (candidate_id, skill_id, proficiency_level)
SELECT c.candidate_id, s.skill_id, cs.proficiency_level
FROM (VALUES
    ('deniz.kaya@example.com', 'SQL', 5),
    ('deniz.kaya@example.com', 'Python', 4),
    ('deniz.kaya@example.com', 'Data Analysis', 4),
    ('ece.demir@example.com', 'Inventory Management', 5),
    ('ece.demir@example.com', 'Data Analysis', 3),
    ('arda.yilmaz@example.com', 'Patient Scheduling', 4),
    ('selin.aydin@example.com', 'Data Analysis', 4),
    ('mert.celik@example.com', 'Financial Analysis', 5),
    ('mert.celik@example.com', 'SQL', 3),
    ('zeynep.arslan@example.com', 'Python', 5),
    ('kerem.dogan@example.com', 'Inventory Management', 4),
    ('elif.sahin@example.com', 'Quality Control', 5)
) AS cs(email, skill_name, proficiency_level)
INNER JOIN public.people AS p
    ON p.email = cs.email
INNER JOIN public.candidates AS c
    ON c.person_id = p.person_id
INNER JOIN public.skills AS s
    ON s.name = cs.skill_name;

-- Add applications at different stages of the hiring process.
INSERT INTO public.applications (candidate_id, posting_id, applied_at, status)
SELECT c.candidate_id, jp.posting_id,
    CURRENT_TIMESTAMP + a.day_offset * INTERVAL '1 day',
    a.status
FROM (VALUES
    ('deniz.kaya@example.com', 'Software Developer', -4, 'under_review'),
    ('deniz.kaya@example.com', 'Logistics Coordinator', -2, 'submitted'),
    ('ece.demir@example.com', 'Logistics Coordinator', -4, 'interviewing'),
    ('ece.demir@example.com', 'Food Quality Specialist', -3, 'withdrawn'),
    ('arda.yilmaz@example.com', 'Clinical Coordinator', -18, 'rejected'),
    ('selin.aydin@example.com', 'Merchandise Planner', -2, 'submitted'),
    ('mert.celik@example.com', 'Risk Analyst', -20, 'rejected'),
    ('zeynep.arslan@example.com', 'Software Developer', -6, 'hired'),
    ('kerem.dogan@example.com', 'Logistics Coordinator', -5, 'hired'),
    ('elif.sahin@example.com', 'Food Quality Specialist', -7, 'hired'),
    ('can.aksoy@example.com', 'Production Supervisor', -5, 'hired'),
    ('duru.koc@example.com', 'Content Editor', -15, 'hired')
) AS a(email, position_title, day_offset, status)
INNER JOIN public.people AS p
    ON p.email = a.email
INNER JOIN public.candidates AS c
    ON c.person_id = p.person_id
INNER JOIN public.positions AS pos
    ON pos.title = a.position_title
INNER JOIN public.job_postings AS jp
    ON jp.position_id = pos.position_id;

-- Add accepted, rejected, and expired offers.
INSERT INTO public.offers
    (application_id, offered_salary, currency_code, offered_on, expires_on, status)
SELECT a.application_id, o.salary, o.currency_code,
    CURRENT_DATE + o.offered_offset,
    CURRENT_DATE + o.expires_offset,
    o.status
FROM (VALUES
    ('zeynep.arslan@example.com', 'Software Developer', 65000, 'TRY', -2, 5, 'accepted'),
    ('kerem.dogan@example.com', 'Logistics Coordinator', 47500, 'TRY', -2, 5, 'accepted'),
    ('elif.sahin@example.com', 'Food Quality Specialist', 51000, 'TRY', -3, 4, 'accepted'),
    ('can.aksoy@example.com', 'Production Supervisor', 58000, 'TRY', -2, 4, 'accepted'),
    ('duru.koc@example.com', 'Content Editor', 1650, 'EUR', -9, -2, 'accepted'),
    ('arda.yilmaz@example.com', 'Clinical Coordinator', 44000, 'TRY', -12, -6, 'rejected'),
    ('mert.celik@example.com', 'Risk Analyst', 55000, 'TRY', -14, -8, 'expired'),
    ('zeynep.arslan@example.com', 'Software Developer', 58000, 'TRY', -4, -3, 'rejected'),
    ('kerem.dogan@example.com', 'Logistics Coordinator', 42000, 'TRY', -4, -3, 'rejected'),
    ('duru.koc@example.com', 'Content Editor', 1450, 'EUR', -13, -11, 'expired')
) AS o(email, position_title, salary, currency_code, offered_offset, expires_offset, status)
INNER JOIN public.people AS p
    ON p.email = o.email
INNER JOIN public.candidates AS c
    ON c.person_id = p.person_id
INNER JOIN public.applications AS a
    ON a.candidate_id = c.candidate_id
INNER JOIN public.job_postings AS jp
    ON jp.posting_id = a.posting_id
INNER JOIN public.positions AS pos
    ON pos.position_id = jp.position_id
   AND pos.title = o.position_title;

-- Add existing employees who will manage the new hires.
INSERT INTO public.employees (person_id, position_id, hired_on, work_email)
SELECT p.person_id, pos.position_id, CURRENT_DATE - 120, e.work_email
FROM (VALUES
    ('eren.yildiz@example.com', 'Software Developer', 'eren.yildiz@northbridge.example'),
    ('buse.kurt@example.com', 'Logistics Coordinator', 'buse.kurt@blueharbor.example'),
    ('emre.ozkan@example.com', 'Food Quality Specialist', 'emre.ozkan@greenfield.example'),
    ('ada.tas@example.com', 'Production Supervisor', 'ada.tas@meridian.example'),
    ('bora.acar@example.com', 'Content Editor', 'bora.acar@clearwater.example')
) AS e(email, position_title, work_email)
INNER JOIN public.people AS p
    ON p.email = e.email
INNER JOIN public.positions AS pos
    ON pos.title = e.position_title;

-- Add new employees from accepted offers.
INSERT INTO public.employees
    (person_id, position_id, offer_id, manager_id, hired_on, work_email)
SELECT p.person_id, jp.position_id, o.offer_id, m.employee_id,
    o.offered_on + 1, h.work_email
FROM public.offers AS o
INNER JOIN public.applications AS a
    ON a.application_id = o.application_id
INNER JOIN public.candidates AS c
    ON c.candidate_id = a.candidate_id
INNER JOIN public.people AS p
    ON p.person_id = c.person_id
INNER JOIN public.job_postings AS jp
    ON jp.posting_id = a.posting_id
INNER JOIN public.employees AS m
    ON m.position_id = jp.position_id AND m.offer_id IS NULL
INNER JOIN (VALUES
    ('zeynep.arslan@example.com', 'zeynep.arslan@northbridge.example'),
    ('kerem.dogan@example.com', 'kerem.dogan@blueharbor.example'),
    ('elif.sahin@example.com', 'elif.sahin@greenfield.example'),
    ('can.aksoy@example.com', 'can.aksoy@meridian.example'),
    ('duru.koc@example.com', 'duru.koc@clearwater.example')
) AS h(email, work_email)
    ON h.email = p.email
WHERE o.status = 'accepted';

-- Add completed, scheduled, and cancelled interviews.
INSERT INTO public.interviews
    (application_id, interviewer_id, scheduled_at, status, feedback)
SELECT a.application_id, e.employee_id,
    CURRENT_DATE + i.day_offset + TIME '10:00',
    i.status, i.feedback
FROM (VALUES
    ('ece.demir@example.com', 'Logistics Coordinator', 'buse.kurt@blueharbor.example', 2, 'scheduled', NULL),
    ('ece.demir@example.com', 'Food Quality Specialist', 'emre.ozkan@greenfield.example', 3, 'cancelled', 'Candidate withdrew.'),
    ('arda.yilmaz@example.com', 'Clinical Coordinator', 'eren.yildiz@northbridge.example', -15, 'completed', 'Discussed scheduling experience.'),
    ('mert.celik@example.com', 'Risk Analyst', 'buse.kurt@blueharbor.example', -17, 'completed', 'Reviewed risk analysis experience.'),
    ('zeynep.arslan@example.com', 'Software Developer', 'eren.yildiz@northbridge.example', -5, 'completed', 'Passed the technical interview.'),
    ('zeynep.arslan@example.com', 'Software Developer', 'eren.yildiz@northbridge.example', -3, 'completed', 'Completed the follow-up interview.'),
    ('kerem.dogan@example.com', 'Logistics Coordinator', 'buse.kurt@blueharbor.example', -4, 'completed', 'Strong logistics experience.'),
    ('elif.sahin@example.com', 'Food Quality Specialist', 'emre.ozkan@greenfield.example', -5, 'completed', 'Strong quality control background.'),
    ('duru.koc@example.com', 'Content Editor', 'bora.acar@clearwater.example', -14, 'completed', 'Reviewed writing samples.'),
    ('deniz.kaya@example.com', 'Software Developer', 'eren.yildiz@northbridge.example', -1, 'cancelled', 'Interview needs rescheduling.')
) AS i(email, position_title, interviewer_email, day_offset, status, feedback)
INNER JOIN public.people AS p
    ON p.email = i.email
INNER JOIN public.candidates AS c
    ON c.person_id = p.person_id
INNER JOIN public.applications AS a
    ON a.candidate_id = c.candidate_id
INNER JOIN public.job_postings AS jp
    ON jp.posting_id = a.posting_id
INNER JOIN public.positions AS pos
    ON pos.position_id = jp.position_id AND pos.title = i.position_title
INNER JOIN public.employees AS e
    ON e.work_email = i.interviewer_email;

-- Add one contract for each sample employee.
INSERT INTO public.contracts (employee_id, starts_on, ends_on, contract_type)
SELECT
    employee_id,
    hired_on,
    CASE WHEN offer_id IS NOT NULL THEN hired_on + 365 END,
    CASE
        WHEN offer_id IS NULL THEN 'permanent'
        ELSE 'fixed_term'
    END
FROM public.employees;

