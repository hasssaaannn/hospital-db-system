
CREATE TABLE DOCTOR_EXPERIENCE (
    experience_id   INT           IDENTITY(1,1) PRIMARY KEY,
    staff_no        INT           NOT NULL,
    from_date       DATE          NOT NULL,
    to_date         DATE          NULL,          
    position        VARCHAR(50)   NOT NULL,
    establishment   VARCHAR(100)  NOT NULL,
    CONSTRAINT FK_DOCEXP_STAFF FOREIGN KEY (staff_no)
        REFERENCES STAFF(staff_no)
);

INSERT INTO DOCTOR_EXPERIENCE (staff_no, from_date, to_date, position, establishment) VALUES
(201, '2018-01-15', '2020-06-30', 'student',            'Aga Khan University Hospital'),
(201, '2020-07-01', '2022-12-31', 'junior_houseman',    'Pakistan Institute of Medical Sciences'),
(201, '2023-01-01', NULL,         'senior_houseman',     'IVOR Paine Memorial Hospital'),
(202, '2019-03-01', '2021-08-31', 'student',            'Shaukat Khanum Memorial Hospital'),
(202, '2021-09-01', NULL,         'junior_houseman',    'IVOR Paine Memorial Hospital'),
(203, '2017-06-01', '2019-05-31', 'junior_houseman',    'Services Hospital Lahore'),
(203, '2019-06-01', '2021-11-30', 'senior_houseman',    'Jinnah Hospital Lahore'),
(203, '2022-01-01', NULL,         'assistant_registrar', 'IVOR Paine Memorial Hospital');



-- Q1: which doctors are in each consultant's team
SELECT
    s_con.name         AS consultant_name,
    sp.speciality_name AS speciality,
    s_doc.name         AS doctor_name,
    d.position,
    d.date_joined_team
FROM CONSULTANT c
JOIN STAFF s_con   ON c.staff_no       = s_con.staff_no
JOIN SPECIALITY sp ON c.speciality_id  = sp.speciality_id
JOIN DOCTOR d      ON d.consultant_no  = c.staff_no
JOIN STAFF s_doc   ON d.staff_no       = s_doc.staff_no
ORDER BY s_con.name, s_doc.name;


-- Q2: wards with their day/night sisters, care units, and nurse in charge of each unit
SELECT
    w.ward_name,
    sp.speciality_name,
    day_s.name    AS day_sister,
    night_s.name  AS night_sister,
    cu.unit_no    AS care_unit,
    charge.name   AS staff_nurse_in_charge
FROM WARD w
JOIN SPECIALITY sp   ON w.speciality_id   = sp.speciality_id
LEFT JOIN NURSE nd   ON nd.ward_name      = w.ward_name AND nd.role = 'day_sister'
LEFT JOIN STAFF day_s   ON day_s.staff_no = nd.staff_no
LEFT JOIN NURSE nn   ON nn.ward_name      = w.ward_name AND nn.role = 'night_sister'
LEFT JOIN STAFF night_s ON night_s.staff_no = nn.staff_no
LEFT JOIN CARE_UNIT cu  ON cu.ward_name   = w.ward_name
LEFT JOIN NURSE nc   ON nc.staff_no       = cu.charge_nurse_no
LEFT JOIN STAFF charge  ON charge.staff_no = nc.staff_no
ORDER BY w.ward_name, cu.unit_no;


-- Q3: every patient, what they came in for, what treatment they got and when
SELECT
    p.patient_no,
    p.patient_name,
    c.complaint_name,
    pc.onset_date,
    t.treatment_name,
    pt.treatment_date,
    pt.treatment_end_date,
    s.name AS treating_doctor
FROM PATIENT p
JOIN PATIENT_COMPLAINT pc ON pc.patient_no    = p.patient_no
JOIN COMPLAINT c          ON c.complaint_id   = pc.complaint_id
JOIN PATIENT_TREATMENT pt ON pt.patient_no    = pc.patient_no
                         AND pt.complaint_id   = pc.complaint_id
JOIN TREATMENT t          ON t.treatment_id   = pt.treatment_id
JOIN DOCTOR d             ON d.staff_no       = pt.doctor_no
JOIN STAFF s              ON s.staff_no       = d.staff_no
ORDER BY p.patient_name, c.complaint_name;


-- Q4: junior housemen and their patients, along with the staff nurse looking after that patient's unit
SELECT
    s_doc.name   AS junior_houseman,
    p.patient_name,
    p.patient_no,
    cu.unit_no   AS care_unit,
    s_nur.name   AS staff_nurse_in_charge
FROM DOCTOR d
JOIN STAFF s_doc   ON s_doc.staff_no   = d.staff_no
JOIN PATIENT p     ON p.doctor_staffno = d.staff_no
JOIN CARE_UNIT cu  ON cu.unit_no       = p.unit_no
JOIN NURSE n       ON n.staff_no       = cu.charge_nurse_no
JOIN STAFF s_nur   ON s_nur.staff_no   = n.staff_no
WHERE d.position = 'junior_houseman'
ORDER BY s_doc.name, p.patient_name;


-- Q5: consultants who are the only one with their speciality
SELECT
    s.name             AS consultant_name,
    sp.speciality_name
FROM CONSULTANT c
JOIN STAFF s       ON s.staff_no       = c.staff_no
JOIN SPECIALITY sp ON sp.speciality_id = c.speciality_id
WHERE c.speciality_id IN (
    SELECT speciality_id
    FROM CONSULTANT
    GROUP BY speciality_id
    HAVING COUNT(*) = 1
)
ORDER BY s.name;


-- Q6: for each complaint and treatment, show the doctor who gave it along with their performance history
SELECT
    c.complaint_name,
    t.treatment_name,
    s_doc.name   AS doctor_name,
    d.position,
    dp.review_date,
    dp.grade     AS performance_grade,
    s_con.name   AS reviewed_by
FROM PATIENT_TREATMENT pt
JOIN COMPLAINT c           ON c.complaint_id      = pt.complaint_id
JOIN TREATMENT t           ON t.treatment_id      = pt.treatment_id
JOIN DOCTOR d              ON d.staff_no          = pt.doctor_no
JOIN STAFF s_doc           ON s_doc.staff_no      = d.staff_no
JOIN DOCTOR_PERFORMANCE dp ON dp.doctor_staffno   = d.staff_no
JOIN CONSULTANT con        ON con.staff_no        = dp.consultant_staffno
JOIN STAFF s_con           ON s_con.staff_no      = con.staff_no
ORDER BY c.complaint_name, t.treatment_name, dp.review_date;


-- Q7: patients who have more than one complaint, and what treatments they received
SELECT
    p.patient_no,
    p.patient_name,
    c.complaint_name,
    t.treatment_name,
    pt.treatment_date,
    pt.treatment_end_date
FROM PATIENT p
JOIN PATIENT_COMPLAINT pc ON pc.patient_no    = p.patient_no
JOIN COMPLAINT c          ON c.complaint_id   = pc.complaint_id
JOIN PATIENT_TREATMENT pt ON pt.patient_no    = pc.patient_no
                         AND pt.complaint_id   = pc.complaint_id
JOIN TREATMENT t          ON t.treatment_id   = pt.treatment_id
WHERE p.patient_no IN (
    SELECT patient_no
    FROM PATIENT_COMPLAINT
    GROUP BY patient_no
    HAVING COUNT(*) > 1
)
ORDER BY p.patient_name, c.complaint_name;


-- Q8: all patients grouped by treatment within each complaint
SELECT
    c.complaint_name,
    t.treatment_name,
    p.patient_no,
    p.patient_name,
    pt.treatment_date,
    pt.treatment_end_date
FROM PATIENT_TREATMENT pt
JOIN COMPLAINT c ON c.complaint_id = pt.complaint_id
JOIN TREATMENT t ON t.treatment_id = pt.treatment_id
JOIN PATIENT p   ON p.patient_no   = pt.patient_no
ORDER BY c.complaint_name, t.treatment_name, p.patient_name;


-- Q9: performance review history for a specific doctor
-- change 201 to whichever doctor you want to look up
SELECT
    s_doc.name     AS doctor_name,
    d.position,
    s_con.name     AS consultant,
    dp.review_date,
    dp.grade
FROM DOCTOR_PERFORMANCE dp
JOIN DOCTOR d       ON d.staff_no        = dp.doctor_staffno
JOIN STAFF s_doc    ON s_doc.staff_no    = d.staff_no
JOIN CONSULTANT con ON con.staff_no      = dp.consultant_staffno
JOIN STAFF s_con    ON s_con.staff_no    = con.staff_no
WHERE dp.doctor_staffno = 201
ORDER BY dp.review_date;


-- Q10: full medical record for a specific patient
-- change 1001 to whichever patient you want to look up
SELECT
    p.patient_no,
    p.patient_name,
    p.dob,
    p.address,
    p.date_admitted,
    p.ward_name,
    p.bed_no,
    cu.unit_no        AS care_unit,
    s_doc.name        AS primary_doctor,
    d.position        AS doctor_position,
    s_con.name        AS consultant,
    sp.speciality_name,
    c.complaint_name,
    pc.onset_date,
    t.treatment_name,
    pt.treatment_date,
    pt.treatment_end_date
FROM PATIENT p
JOIN CARE_UNIT cu         ON cu.unit_no       = p.unit_no
JOIN DOCTOR d             ON d.staff_no       = p.doctor_staffno
JOIN STAFF s_doc          ON s_doc.staff_no   = d.staff_no
JOIN CONSULTANT con       ON con.staff_no     = d.consultant_no
JOIN STAFF s_con          ON s_con.staff_no   = con.staff_no
JOIN SPECIALITY sp        ON sp.speciality_id = con.speciality_id
LEFT JOIN PATIENT_COMPLAINT pc ON pc.patient_no  = p.patient_no
LEFT JOIN COMPLAINT c          ON c.complaint_id = pc.complaint_id
LEFT JOIN PATIENT_TREATMENT pt ON pt.patient_no  = pc.patient_no
                              AND pt.complaint_id = pc.complaint_id
LEFT JOIN TREATMENT t          ON t.treatment_id = pt.treatment_id
WHERE p.patient_no = 1001
ORDER BY pc.onset_date, pt.treatment_date;


-- Q11: treatments given for a specific complaint within a date range
-- change the complaint_id and dates as needed
SELECT
    c.complaint_name,
    t.treatment_name,
    p.patient_name,
    s.name          AS treating_doctor,
    pt.treatment_date,
    pt.treatment_end_date
FROM PATIENT_TREATMENT pt
JOIN COMPLAINT c ON c.complaint_id = pt.complaint_id
JOIN TREATMENT t ON t.treatment_id = pt.treatment_id
JOIN PATIENT p   ON p.patient_no   = pt.patient_no
JOIN DOCTOR d    ON d.staff_no     = pt.doctor_no
JOIN STAFF s     ON s.staff_no     = d.staff_no
WHERE pt.complaint_id  = 2
  AND pt.treatment_date BETWEEN '2024-01-01' AND '2024-12-31'
ORDER BY t.treatment_name, pt.treatment_date;


-- Q12: count of staff in each position across the whole hospital
SELECT
    position,
    COUNT(*) AS total_staff
FROM DOCTOR
GROUP BY position

UNION ALL

SELECT
    role       AS position,
    COUNT(*)   AS total_staff
FROM NURSE
GROUP BY role

UNION ALL

SELECT
    'consultant' AS position,
    COUNT(*)     AS total_staff
FROM CONSULTANT

ORDER BY total_staff DESC;
