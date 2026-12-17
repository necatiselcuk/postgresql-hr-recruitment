-- Unnormalized example: one field contains multiple applications.
SELECT *
FROM (VALUES
    (1, 'deniz@example.com', '101: submitted; 102: under_review'),
    (2, 'ece@example.com', '101: rejected')
) AS applicant_export(candidate_id, candidate_email, application_details);

-- 1NF: Store each application in a separate row.
SELECT candidate_id, candidate_email, posting_id, application_status
FROM (VALUES
    (1, 'deniz@example.com', 101, 'submitted'),
    (1, 'deniz@example.com', 102, 'under_review'),
    (2, 'ece@example.com', 101, 'rejected')
) AS applications_1nf(candidate_id, candidate_email, posting_id, application_status)
ORDER BY candidate_id, posting_id;

-- 2NF: Store candidate emails separately from applications.
SELECT candidate_id, candidate_email
FROM (VALUES
    (1, 'deniz@example.com'),
    (2, 'ece@example.com')
) AS candidates_2nf(candidate_id, candidate_email)
ORDER BY candidate_id;

SELECT candidate_id, posting_id, application_status
FROM (VALUES
    (1, 101, 'submitted'),
    (1, 102, 'under_review'),
    (2, 101, 'rejected')
) AS applications_2nf(candidate_id, posting_id, application_status)
ORDER BY candidate_id, posting_id;

-- Final schema: Store email once in people and link candidates by person_id.
-- The applications relation from the 2NF example also satisfies 3NF.
SELECT person_id, email
FROM (VALUES
    (501, 'deniz@example.com'),
    (502, 'ece@example.com')
) AS people_3nf(person_id, email)
ORDER BY person_id;

SELECT candidate_id, person_id
FROM (VALUES
    (1, 501),
    (2, 502)
) AS candidates_3nf(candidate_id, person_id)
ORDER BY candidate_id;