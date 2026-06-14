-- DDL Script - Table Creation

CREATE DATABASE IvorHospitalDB;
USE IvorHospitalDB;

-- drop tables (reverse order to handle foreign keys)
IF OBJECT_ID('PATIENT_TREATMENT', 'U') IS NOT NULL DROP TABLE PATIENT_TREATMENT;
IF OBJECT_ID('PATIENT_COMPLAINT', 'U') IS NOT NULL DROP TABLE PATIENT_COMPLAINT;
IF OBJECT_ID('ADMINISTERS', 'U') IS NOT NULL DROP TABLE ADMINISTERS;
IF OBJECT_ID('PATIENT', 'U') IS NOT NULL DROP TABLE PATIENT;
IF OBJECT_ID('DOCTOR_PERFORMANCE', 'U') IS NOT NULL DROP TABLE DOCTOR_PERFORMANCE;
IF OBJECT_ID('DOCTOR', 'U') IS NOT NULL DROP TABLE DOCTOR;
IF OBJECT_ID('CARE_UNIT', 'U') IS NOT NULL DROP TABLE CARE_UNIT;
IF OBJECT_ID('NURSE', 'U') IS NOT NULL DROP TABLE NURSE;
IF OBJECT_ID('CONSULTANT', 'U') IS NOT NULL DROP TABLE CONSULTANT;
IF OBJECT_ID('BED', 'U') IS NOT NULL DROP TABLE BED;
IF OBJECT_ID('STAFF', 'U') IS NOT NULL DROP TABLE STAFF;
IF OBJECT_ID('WARD', 'U') IS NOT NULL DROP TABLE WARD;
IF OBJECT_ID('TREATMENT', 'U') IS NOT NULL DROP TABLE TREATMENT;
IF OBJECT_ID('COMPLAINT', 'U') IS NOT NULL DROP TABLE COMPLAINT;
IF OBJECT_ID('SPECIALITY', 'U') IS NOT NULL DROP TABLE SPECIALITY;


CREATE TABLE SPECIALITY (
    speciality_id   INT          PRIMARY KEY,
    speciality_name VARCHAR(100) NOT NULL UNIQUE
);


CREATE TABLE WARD (
    ward_name     VARCHAR(50) PRIMARY KEY,
    speciality_id INT         NOT NULL,
    FOREIGN KEY (speciality_id) REFERENCES SPECIALITY(speciality_id)
);


CREATE TABLE STAFF (
    staff_no   INT          PRIMARY KEY,
    name       VARCHAR(100) NOT NULL,
    staff_type VARCHAR(20)  NOT NULL CHECK (staff_type IN ('nurse', 'doctor', 'consultant'))
);


CREATE TABLE BED (
    bed_no      INT         PRIMARY KEY,
    ward_name   VARCHAR(50) NOT NULL,
    is_occupied BIT         NOT NULL DEFAULT 0,
    FOREIGN KEY (ward_name) REFERENCES WARD(ward_name)
);


CREATE TABLE CONSULTANT (
    staff_no      INT NOT NULL PRIMARY KEY,
    speciality_id INT NOT NULL,
    FOREIGN KEY (staff_no)      REFERENCES STAFF(staff_no),
    FOREIGN KEY (speciality_id) REFERENCES SPECIALITY(speciality_id)
);


-- nurse unit_no fk added after care_unit is created
CREATE TABLE NURSE (
    staff_no  INT         PRIMARY KEY,
    ward_name VARCHAR(50) NOT NULL,
    role      VARCHAR(25) NOT NULL CHECK (role IN (
                  'day_sister', 'night_sister', 'staff_nurse', 'non_registered_nurse')),
    unit_no   INT         NULL,
    FOREIGN KEY (staff_no)  REFERENCES STAFF(staff_no),
    FOREIGN KEY (ward_name) REFERENCES WARD(ward_name)
);


CREATE TABLE CARE_UNIT (
    unit_no         INT         PRIMARY KEY,
    ward_name       VARCHAR(50) NOT NULL,
    charge_nurse_no INT         NOT NULL,
    FOREIGN KEY (ward_name)       REFERENCES WARD(ward_name),
    FOREIGN KEY (charge_nurse_no) REFERENCES NURSE(staff_no)
);

ALTER TABLE NURSE
    ADD CONSTRAINT fk_nurse_unit FOREIGN KEY (unit_no) REFERENCES CARE_UNIT(unit_no);


CREATE TABLE DOCTOR (
    staff_no         INT         PRIMARY KEY,
    position         VARCHAR(25) NOT NULL CHECK (position IN (
                         'student', 'junior_houseman', 'senior_houseman',
                         'assistant_registrar', 'registrar')),
    consultant_no    INT         NOT NULL,
    date_joined_team DATE        NOT NULL,
    FOREIGN KEY (staff_no)      REFERENCES STAFF(staff_no),
    FOREIGN KEY (consultant_no) REFERENCES CONSULTANT(staff_no)
);


CREATE TABLE DOCTOR_PERFORMANCE (
    perf_id            INT        PRIMARY KEY,
    doctor_staffno     INT        NOT NULL,
    grade              VARCHAR(5) NOT NULL CHECK (grade IN ('A', 'B', 'C', 'D', 'F')),
    review_date        DATE       NOT NULL,
    consultant_staffno INT        NOT NULL,
    FOREIGN KEY (doctor_staffno)     REFERENCES DOCTOR(staff_no),
    FOREIGN KEY (consultant_staffno) REFERENCES CONSULTANT(staff_no)
);


CREATE TABLE COMPLAINT (
    complaint_id   INT          PRIMARY KEY,
    complaint_name VARCHAR(100) NOT NULL UNIQUE
);


CREATE TABLE TREATMENT (
    treatment_id   INT          PRIMARY KEY,
    treatment_name VARCHAR(100) NOT NULL UNIQUE
);


CREATE TABLE PATIENT (
    patient_no     INT          PRIMARY KEY,
    patient_name   VARCHAR(100) NOT NULL,
    dob            DATE         NOT NULL,
    address        VARCHAR(200) NOT NULL,
    date_admitted  DATE         NOT NULL,
    ward_name      VARCHAR(50)  NOT NULL,
    bed_no         INT          NOT NULL,
    unit_no        INT          NOT NULL,
    doctor_staffno INT          NOT NULL,
    FOREIGN KEY (ward_name)      REFERENCES WARD(ward_name),
    FOREIGN KEY (bed_no)         REFERENCES BED(bed_no),
    FOREIGN KEY (unit_no)        REFERENCES CARE_UNIT(unit_no),
    FOREIGN KEY (doctor_staffno) REFERENCES DOCTOR(staff_no)
);


CREATE TABLE ADMINISTERS (
    staff_no   INT NOT NULL,
    patient_no INT NOT NULL,
    PRIMARY KEY (staff_no, patient_no),
    FOREIGN KEY (staff_no)   REFERENCES STAFF(staff_no),
    FOREIGN KEY (patient_no) REFERENCES PATIENT(patient_no)
);


CREATE TABLE PATIENT_COMPLAINT (
    patient_no   INT  NOT NULL,
    complaint_id INT  NOT NULL,
    onset_date   DATE NOT NULL,
    PRIMARY KEY (patient_no, complaint_id),
    FOREIGN KEY (patient_no)   REFERENCES PATIENT(patient_no),
    FOREIGN KEY (complaint_id) REFERENCES COMPLAINT(complaint_id)
);


CREATE TABLE PATIENT_TREATMENT (
    pt_id              INT  PRIMARY KEY,
    patient_no         INT  NOT NULL,
    complaint_id       INT  NOT NULL,
    treatment_id       INT  NOT NULL,
    doctor_no          INT  NOT NULL,
    treatment_date     DATE NOT NULL,
    treatment_end_date DATE NULL,
    FOREIGN KEY (patient_no, complaint_id) REFERENCES PATIENT_COMPLAINT(patient_no, complaint_id),
    FOREIGN KEY (treatment_id)             REFERENCES TREATMENT(treatment_id),
    FOREIGN KEY (doctor_no)                REFERENCES DOCTOR(staff_no),
    CONSTRAINT chk_treatment_dates CHECK (treatment_end_date IS NULL OR treatment_end_date >= treatment_date)
);
