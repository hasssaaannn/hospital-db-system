-- Initial Data Insertion Script

-- specialities
INSERT INTO SPECIALITY VALUES
(1, 'Orthopedics'),
(2, 'Geriatrics'),
(3, 'Cardiology'),
(4, 'Neurology'),
(5, 'Pediatrics'),
(6, 'Oncology'),
(7, 'Dermatology'),
(8, 'Psychiatry'),
(9, 'General Surgery'),
(10, 'Ophthalmology');


-- wards (one per speciality)
INSERT INTO WARD VALUES
('nightingale',  1),
('henderson',    2),
('cardio west',  3),
('neuro east',   4),
('sunshine',     5),
('oncology a',   6),
('skin care',    7),
('mind heal',    8),
('surgical b',   9),
('eye care',    10);


-- staff  (101-105 consultants | 201-210 doctors | 301-315 nurses)
INSERT INTO STAFF VALUES
(101, 'aisha malik',    'consultant'),
(102, 'bilal chaudhry', 'consultant'),
(103, 'sana qureshi',   'consultant'),
(104, 'imran farooq',   'consultant'),
(105, 'nadia hussain',  'consultant'),
(201, 'zain raza',      'doctor'),
(202, 'hina baig',      'doctor'),
(203, 'omar sheikh',    'doctor'),
(204, 'fatima aziz',    'doctor'),
(205, 'usman tariq',    'doctor'),
(206, 'ayesha nadeem',  'doctor'),
(207, 'kamran iqbal',   'doctor'),
(208, 'rabia saleem',   'doctor'),
(209, 'faisal mahmood', 'doctor'),
(210, 'sadia perveen',  'doctor'),
(301, 'amna riaz',      'nurse'),
(302, 'zara akhtar',    'nurse'),
(303, 'sobia kiran',    'nurse'),
(304, 'huma nawaz',     'nurse'),
(305, 'saima javed',    'nurse'),
(306, 'noor fatima',    'nurse'),
(307, 'uzma shahid',    'nurse'),
(308, 'bushra anwar',   'nurse'),
(309, 'madiha yousaf',  'nurse'),
(310, 'asma rafique',   'nurse'),
(311, 'raheela bibi',   'nurse'),
(312, 'tahira parveen', 'nurse'),
(313, 'shazia begum',   'nurse'),
(314, 'lubna waheed',   'nurse'),
(315, 'farah naz',      'nurse');


-- beds (ward_name, is_occupied)
INSERT INTO BED VALUES
(1,  'nightingale', 1), (2,  'nightingale', 1), (3,  'nightingale', 1), (4,  'nightingale', 0),
(5,  'henderson',   1), (6,  'henderson',   1), (7,  'henderson',   0), (8,  'henderson',   1),
(9,  'cardio west', 1), (10, 'cardio west', 1), (11, 'cardio west', 0), (12, 'cardio west', 1),
(13, 'neuro east',  1), (14, 'neuro east',  1), (15, 'neuro east',  0), (16, 'neuro east',  1),
(17, 'sunshine',    1), (18, 'sunshine',    1), (19, 'sunshine',    0), (20, 'sunshine',    1),
(21, 'oncology a',  1), (22, 'oncology a',  1), (23, 'oncology a',  0), (24, 'oncology a',  1),
(25, 'skin care',   1), (26, 'skin care',   0),
(27, 'mind heal',   1), (28, 'mind heal',   1),
(29, 'surgical b',  1), (30, 'surgical b',  1), (31, 'surgical b',  0), (32, 'surgical b',  1),
(33, 'eye care',    1), (34, 'eye care',    0),
(35, 'nightingale', 1), (36, 'henderson',   1), (37, 'cardio west', 0),
(38, 'neuro east',  1), (39, 'sunshine',    0), (40, 'oncology a',  1);


-- consultants (staff_no, speciality_id)
INSERT INTO CONSULTANT VALUES
(101, 1),
(102, 2),
(103, 3),
(104, 4),
(105, 5);


-- nurses inserted with unit_no null first, updated after care_unit is ready
INSERT INTO NURSE VALUES
(301, 'nightingale', 'day_sister',           NULL),
(302, 'nightingale', 'night_sister',          NULL),
(303, 'nightingale', 'staff_nurse',           NULL),
(304, 'henderson',   'day_sister',            NULL),
(305, 'henderson',   'night_sister',          NULL),
(306, 'henderson',   'staff_nurse',           NULL),
(307, 'cardio west', 'day_sister',            NULL),
(308, 'cardio west', 'staff_nurse',           NULL),
(309, 'neuro east',  'day_sister',            NULL),
(310, 'neuro east',  'staff_nurse',           NULL),
(311, 'sunshine',    'day_sister',            NULL),
(312, 'sunshine',    'non_registered_nurse',  NULL),
(313, 'oncology a',  'day_sister',            NULL),
(314, 'surgical b',  'staff_nurse',           NULL),
(315, 'eye care',    'non_registered_nurse',  NULL);


-- care units (unit_no, ward_name, charge_nurse_no)
INSERT INTO CARE_UNIT VALUES
(1,  'nightingale', 303),
(2,  'nightingale', 303),
(3,  'henderson',   306),
(4,  'henderson',   306),
(5,  'cardio west', 308),
(6,  'neuro east',  310),
(7,  'sunshine',    311),
(8,  'oncology a',  313),
(9,  'surgical b',  314),
(10, 'eye care',    315);


-- update nurse unit assignments now that care_unit exists
UPDATE NURSE SET unit_no = 1  WHERE staff_no = 301;
UPDATE NURSE SET unit_no = 2  WHERE staff_no = 302;
UPDATE NURSE SET unit_no = 2  WHERE staff_no = 303;
UPDATE NURSE SET unit_no = 3  WHERE staff_no = 304;
UPDATE NURSE SET unit_no = 4  WHERE staff_no = 305;
UPDATE NURSE SET unit_no = 4  WHERE staff_no = 306;
UPDATE NURSE SET unit_no = 5  WHERE staff_no = 307;
UPDATE NURSE SET unit_no = 5  WHERE staff_no = 308;
UPDATE NURSE SET unit_no = 6  WHERE staff_no = 309;
UPDATE NURSE SET unit_no = 6  WHERE staff_no = 310;
UPDATE NURSE SET unit_no = 7  WHERE staff_no = 311;
UPDATE NURSE SET unit_no = 7  WHERE staff_no = 312;
UPDATE NURSE SET unit_no = 8  WHERE staff_no = 313;
UPDATE NURSE SET unit_no = 9  WHERE staff_no = 314;
UPDATE NURSE SET unit_no = 10 WHERE staff_no = 315;


-- doctors (staff_no, position, consultant_no, date_joined_team)
INSERT INTO DOCTOR VALUES
(201, 'junior_houseman',     101, '2023-01-15'),
(202, 'senior_houseman',     101, '2022-06-10'),
(203, 'registrar',           102, '2021-03-20'),
(204, 'assistant_registrar', 102, '2022-09-01'),
(205, 'junior_houseman',     103, '2023-07-05'),
(206, 'senior_houseman',     103, '2022-11-18'),
(207, 'registrar',           104, '2020-05-12'),
(208, 'student',             104, '2024-01-08'),
(209, 'assistant_registrar', 105, '2021-08-30'),
(210, 'junior_houseman',     105, '2023-03-22');


-- doctor performance reviews (every 6 months per doctor)
INSERT INTO DOCTOR_PERFORMANCE VALUES
(1,  201, 'B', '2023-06-30', 101),
(2,  201, 'A', '2023-12-31', 101),
(3,  201, 'A', '2024-06-30', 101),
(4,  202, 'A', '2023-06-30', 101),
(5,  202, 'A', '2023-12-31', 101),
(6,  203, 'B', '2023-06-30', 102),
(7,  203, 'C', '2023-12-31', 102),
(8,  204, 'B', '2023-06-30', 102),
(9,  204, 'B', '2023-12-31', 102),
(10, 205, 'C', '2023-06-30', 103),
(11, 205, 'B', '2023-12-31', 103),
(12, 206, 'A', '2023-06-30', 103),
(13, 206, 'A', '2023-12-31', 103),
(14, 207, 'A', '2023-06-30', 104),
(15, 207, 'A', '2023-12-31', 104),
(16, 208, 'C', '2024-06-30', 104),
(17, 209, 'B', '2023-06-30', 105),
(18, 209, 'A', '2023-12-31', 105),
(19, 210, 'C', '2023-06-30', 105),
(20, 210, 'B', '2023-12-31', 105);


-- complaints
INSERT INTO COMPLAINT VALUES
(1,  'Fracture'),
(2,  'Hypertension'),
(3,  'Diabetes'),
(4,  'Asthma'),
(5,  'Pneumonia'),
(6,  'Arthritis'),
(7,  'Chest Pain'),
(8,  'Migraine'),
(9,  'Appendicitis'),
(10, 'Cataract'),
(11, 'Eczema'),
(12, 'Depression'),
(13, 'Stroke'),
(14, 'Lung Cancer'),
(15, 'Knee Injury');


-- treatments
INSERT INTO TREATMENT VALUES
(1,  'Plaster Cast'),
(2,  'Blood Pressure Medication'),
(3,  'Insulin Therapy'),
(4,  'Nebulisation'),
(5,  'Antibiotics'),
(6,  'Physiotherapy'),
(7,  'ECG Monitoring'),
(8,  'Pain Management'),
(9,  'Appendectomy'),
(10, 'Cataract Surgery'),
(11, 'Topical Steroids'),
(12, 'Cognitive Behavioural Therapy'),
(13, 'Thrombolysis'),
(14, 'Chemotherapy'),
(15, 'Knee Replacement');


-- patients (30 records, diverse ages and cities)
INSERT INTO PATIENT VALUES
(1001, 'ali hassan',      '1985-03-12', '12 garden road, islamabad',          '2024-01-05', 'nightingale', 1,  1,  201),
(1002, 'sara ahmed',      '1992-07-24', '45 f-7, islamabad',                  '2024-01-08', 'nightingale', 2,  1,  201),
(1003, 'khalid mehmood',  '1970-11-30', '78 gulberg, lahore',                 '2024-01-10', 'nightingale', 3,  2,  202),
(1004, 'fatima noor',     '2001-05-18', '33 dha, karachi',                    '2024-01-12', 'nightingale', 35, 2,  202),
(1005, 'usman ali',       '1955-09-02', '90 saddar, rawalpindi',              '2024-01-15', 'henderson',   5,  3,  203),
(1006, 'maryam iqbal',    '1988-12-14', '22 johar town, lahore',              '2024-01-18', 'henderson',   6,  3,  203),
(1007, 'tariq bashir',    '1945-04-05', '67 model town, lahore',              '2024-01-20', 'henderson',   8,  4,  204),
(1008, 'hina shah',       '1998-08-22', '15 bahria town, rawalpindi',         '2024-01-22', 'henderson',   36, 4,  204),
(1009, 'asif raza',       '1975-02-17', '55 clifton, karachi',                '2024-02-01', 'cardio west', 9,  5,  205),
(1010, 'zainab qureshi',  '1963-06-29', '88 gulshan, karachi',                '2024-02-03', 'cardio west', 10, 5,  205),
(1011, 'bilal nawaz',     '1980-10-11', '44 hayatabad, peshawar',             '2024-02-05', 'cardio west', 12, 5,  206),
(1012, 'nadia yasmin',    '1990-01-08', '19 university road, peshawar',       '2024-02-08', 'cardio west', 37, 5,  206),
(1013, 'irfan butt',      '1967-07-15', '71 g-10, islamabad',                 '2024-02-10', 'neuro east',  13, 6,  207),
(1014, 'saba mirza',      '2005-03-28', '26 f-11, islamabad',                 '2024-02-12', 'neuro east',  14, 6,  207),
(1015, 'naeem shahzad',   '1952-11-20', '53 cantt, lahore',                   '2024-02-15', 'neuro east',  16, 6,  208),
(1016, 'rabia zafar',     '1995-04-03', '38 township, lahore',                '2024-02-18', 'neuro east',  38, 6,  208),
(1017, 'danish kamran',   '2010-09-09', '62 askari, rawalpindi',              '2024-02-20', 'sunshine',    17, 7,  209),
(1018, 'ayesha saeed',    '2008-12-01', '11 satellite town, rawalpindi',      '2024-02-22', 'sunshine',    18, 7,  209),
(1019, 'imtiaz hussain',  '2012-06-14', '84 gulberg, lahore',                 '2024-02-25', 'sunshine',    20, 7,  210),
(1020, 'maira farhan',    '2015-02-27', '47 faisal town, lahore',             '2024-03-01', 'sunshine',    39, 7,  210),
(1021, 'zahid pervaiz',   '1958-08-08', '93 saddar, karachi',                 '2024-03-03', 'oncology a',  21, 8,  201),
(1022, 'lubna salim',     '1972-05-16', '28 pechs, karachi',                  '2024-03-05', 'oncology a',  22, 8,  202),
(1023, 'saad mehmood',    '1983-01-23', '76 i-8, islamabad',                  '2024-03-08', 'oncology a',  24, 8,  203),
(1024, 'fareeha malik',   '1977-10-30', '39 e-7, islamabad',                  '2024-03-10', 'oncology a',  40, 8,  204),
(1025, 'rizwan aslam',    '1960-03-05', '60 f-6, islamabad',                  '2024-03-12', 'skin care',   25, 8,  205),
(1026, 'nosheen anwar',   '1993-07-19', '17 g-9, islamabad',                  '2024-03-15', 'skin care',   26, 8,  206),
(1027, 'hamid ullah',     '1949-04-25', '82 abbottabad road, mansehra',       '2024-03-18', 'mind heal',   27, 8,  207),
(1028, 'samra bashir',    '1987-11-11', '34 blue area, islamabad',            '2024-03-20', 'mind heal',   28, 8,  208),
(1029, 'fawad cheema',    '1978-06-07', '55 shahdara, lahore',                '2024-03-22', 'surgical b',  29, 9,  209),
(1030, 'tahira malik',    '2003-09-15', '23 wapda town, lahore',              '2024-03-25', 'eye care',    33, 10, 210);


-- administers (staff_no, patient_no)
INSERT INTO ADMINISTERS VALUES
(301, 1001), (301, 1002),
(303, 1003), (303, 1004),
(304, 1005), (304, 1006),
(306, 1007), (306, 1008),
(307, 1009), (308, 1010),
(308, 1011), (308, 1012),
(309, 1013), (310, 1014),
(310, 1015), (311, 1016),
(311, 1017), (313, 1021),
(314, 1029), (315, 1030);


-- patient complaints (patient_no, complaint_id, onset_date)
-- several patients have more than one complaint
INSERT INTO PATIENT_COMPLAINT VALUES
(1001, 1,  '2024-01-05'), (1001, 6,  '2024-01-06'),
(1002, 2,  '2024-01-08'), (1002, 3,  '2024-01-09'),
(1003, 6,  '2024-01-10'), (1003, 15, '2024-01-11'),
(1004, 4,  '2024-01-12'),
(1005, 2,  '2024-01-15'), (1005, 7,  '2024-01-16'),
(1006, 3,  '2024-01-18'),
(1007, 2,  '2024-01-20'), (1007, 6,  '2024-01-21'),
(1008, 5,  '2024-01-22'),
(1009, 7,  '2024-02-01'), (1009, 2,  '2024-02-02'),
(1010, 7,  '2024-02-03'),
(1011, 7,  '2024-02-05'), (1011, 3,  '2024-02-06'),
(1012, 2,  '2024-02-08'),
(1013, 8,  '2024-02-10'), (1013, 13, '2024-02-11'),
(1014, 8,  '2024-02-12'),
(1015, 13, '2024-02-15'),
(1016, 4,  '2024-02-18'),
(1017, 4,  '2024-02-20'),
(1018, 5,  '2024-02-22'),
(1019, 4,  '2024-02-25'),
(1020, 5,  '2024-03-01'),
(1021, 14, '2024-03-03'),
(1022, 14, '2024-03-05'), (1022, 6,  '2024-03-06'),
(1023, 14, '2024-03-08'),
(1024, 14, '2024-03-10'),
(1025, 11, '2024-03-12'),
(1026, 11, '2024-03-15'),
(1027, 12, '2024-03-18'),
(1028, 12, '2024-03-20'), (1028, 2,  '2024-03-21'),
(1029, 9,  '2024-03-22'),
(1030, 10, '2024-03-25');


-- patient treatments (pt_id, patient_no, complaint_id, treatment_id, doctor_no, start_date, end_date)
-- null end date means treatment is still ongoing
INSERT INTO PATIENT_TREATMENT VALUES
(1,  1001, 1,  1,  201, '2024-01-06', '2024-02-06'),
(2,  1001, 6,  6,  201, '2024-01-07', NULL),
(3,  1002, 2,  2,  201, '2024-01-09', NULL),
(4,  1002, 3,  3,  201, '2024-01-10', '2024-02-10'),
(5,  1003, 6,  6,  202, '2024-01-11', NULL),
(6,  1003, 15, 15, 202, '2024-01-12', '2024-03-12'),
(7,  1004, 4,  4,  202, '2024-01-13', '2024-02-13'),
(8,  1005, 2,  2,  203, '2024-01-16', NULL),
(9,  1005, 7,  7,  203, '2024-01-17', '2024-02-17'),
(10, 1006, 3,  3,  203, '2024-01-19', NULL),
(11, 1007, 2,  2,  204, '2024-01-21', NULL),
(12, 1007, 6,  6,  204, '2024-01-22', '2024-03-22'),
(13, 1008, 5,  5,  204, '2024-01-23', '2024-02-23'),
(14, 1009, 7,  7,  205, '2024-02-02', NULL),
(15, 1009, 2,  2,  205, '2024-02-03', NULL),
(16, 1010, 7,  7,  205, '2024-02-04', '2024-03-04'),
(17, 1011, 7,  7,  206, '2024-02-06', NULL),
(18, 1011, 3,  3,  206, '2024-02-07', NULL),
(19, 1012, 2,  2,  206, '2024-02-09', NULL),
(20, 1013, 8,  8,  207, '2024-02-11', NULL),
(21, 1013, 13, 13, 207, '2024-02-12', NULL),
(22, 1014, 8,  8,  207, '2024-02-13', '2024-03-13'),
(23, 1015, 13, 13, 208, '2024-02-16', NULL),
(24, 1016, 4,  4,  208, '2024-02-19', '2024-03-19'),
(25, 1017, 4,  4,  209, '2024-02-21', '2024-03-21'),
(26, 1018, 5,  5,  209, '2024-02-23', '2024-03-23'),
(27, 1019, 4,  4,  210, '2024-02-26', '2024-03-26'),
(28, 1020, 5,  5,  210, '2024-03-02', NULL),
(29, 1021, 14, 14, 201, '2024-03-04', NULL),
(30, 1022, 14, 14, 202, '2024-03-06', NULL),
(31, 1022, 6,  6,  202, '2024-03-07', NULL),
(32, 1023, 14, 14, 203, '2024-03-09', NULL),
(33, 1024, 14, 14, 204, '2024-03-11', NULL),
(34, 1025, 11, 11, 205, '2024-03-13', '2024-04-13'),
(35, 1026, 11, 11, 206, '2024-03-16', NULL),
(36, 1027, 12, 12, 207, '2024-03-19', NULL),
(37, 1028, 12, 12, 208, '2024-03-21', NULL),
(38, 1028, 2,  2,  208, '2024-03-22', NULL),
(39, 1029, 9,  9,  209, '2024-03-23', '2024-03-30'),
(40, 1030, 10, 10, 210, '2024-03-26', '2024-04-02');
