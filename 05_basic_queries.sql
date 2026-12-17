-- List open job postings by closing date.
SELECT posting_id, description, opens_on, closes_on
FROM public.job_postings
WHERE status = 'open'
ORDER BY closes_on, posting_id;

-- Insert a demo skill.
INSERT INTO public.skills (name)
VALUES ('Demo Skill');

-- Rename the demo skill.
UPDATE public.skills
SET name = 'Updated Demo Skill'
WHERE name = 'Demo Skill';

-- Delete the demo skill.
DELETE FROM public.skills
WHERE name = 'Updated Demo Skill';
