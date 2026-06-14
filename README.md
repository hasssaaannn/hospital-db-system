# IVOR Paine Memorial Hospital — Database System

A relational database management system for **IVOR Paine Memorial Hospital**, developed as a Database Lab project for **CS204** at **FAST NUCES Islamabad**. The system models hospital operations—including wards, staff hierarchy, patient admissions, complaints, treatments, and doctor performance reviews—and exposes that data through a lightweight PHP web interface.

---

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Database Schema](#database-schema)
- [Prerequisites](#prerequisites)
- [Installation & Setup](#installation--setup)
- [Running the Web Application](#running-the-web-application)
- [Sample Data Reference](#sample-data-reference)
- [SQL Queries](#sql-queries)
- [Team](#team)

---

## Overview

This project implements a normalized relational database for a multi-speciality hospital. The schema captures the full clinical and administrative structure:

- **10 medical specialities**, each mapped to a dedicated ward
- **Staff hierarchy**: consultants supervise doctors; nurses are assigned to wards and care units
- **Patient lifecycle**: admission, bed assignment, complaints, and linked treatments
- **Performance tracking**: periodic consultant reviews of doctors on a letter-grade scale (A–F)

A PHP front-end connects to Microsoft SQL Server and provides three interactive forms for querying patient records, ward reports, and doctor performance history.

---

## Features

### Database Layer

| Capability | Description |
|---|---|
| Normalized schema | 15 core tables with foreign-key integrity and check constraints |
| Staff management | Unified `STAFF` table with role-specific extensions (consultant, doctor, nurse) |
| Ward operations | Beds, care units, and nursing roles (day sister, night sister, staff nurse) |
| Clinical records | Patient complaints linked to treatments via composite foreign keys |
| Performance reviews | Consultant-graded doctor evaluations with review dates |
| Doctor experience | Prior employment history tracked in `DOCTOR_EXPERIENCE` |
| Seed data | 30 patients, 10 doctors, 15 nurses, 5 consultants, and 40 beds pre-loaded |

### Web Interface

| Form | Page | Description |
|---|---|---|
| **Form 01 — Patient Record** | `patient_form.php` | Search by patient number to view demographics, ward/bed assignment, primary doctor, and full complaint & treatment history |
| **Form 02 — Ward Report** | `ward_report.php` | Select a ward to see bed occupancy, nursing staff, care units, and all admitted patients |
| **Form 03 — Consultant Team Record** | `doctor_performance.php` | Select a doctor to view performance reviews, prior experience, and current patient list |

---

## Tech Stack

| Component | Technology |
|---|---|
| Database | Microsoft SQL Server (Express or higher) |
| Query Language | T-SQL |
| Back-end | PHP 7.4+ with `sqlsrv` extension |
| Front-end | HTML, CSS (custom dark theme) |
| Server | Apache / IIS with PHP, or PHP built-in development server |

---

## Project Structure

```
hospital-db-system/
├── sql/
│   ├── schema.sql        # DDL — database and table creation
│   ├── seed_data.sql     # DML — initial sample data
│   └── queries.sql       # Analytical queries (Q1–Q12) + DOCTOR_EXPERIENCE table
├── web/
│   ├── db.php            # SQL Server connection configuration
│   ├── index.php         # Landing page / navigation hub
│   ├── patient_form.php  # Form 01 — Patient Record
│   ├── ward_report.php   # Form 02 — Ward Report
│   ├── doctor_performance.php  # Form 03 — Consultant Team Record
│   └── style.css         # Shared stylesheet
├── docs/
│   └── relational_schema.txt   # Entity-relationship reference
└── README.md
```

---

## Database Schema

The database consists of **15 core tables** organized around five domains:

---

### Core Tables

| Table | Primary Key | Purpose |
|---|---|---|
| `SPECIALITY` | `speciality_id` | Medical departments (Orthopedics, Cardiology, etc.) |
| `WARD` | `ward_name` | Hospital wards, each tied to one speciality |
| `STAFF` | `staff_no` | Base record for all hospital staff |
| `CONSULTANT` | `staff_no` | Senior doctors with a speciality |
| `DOCTOR` | `staff_no` | Junior-to-registrar doctors under a consultant |
| `NURSE` | `staff_no` | Ward nurses with role and care unit assignment |
| `CARE_UNIT` | `unit_no` | Sub-divisions within a ward, each with a charge nurse |
| `BED` | `bed_no` | Individual beds with occupancy status |
| `PATIENT` | `patient_no` | Admitted patients with ward, bed, unit, and doctor |
| `COMPLAINT` | `complaint_id` | Diagnosable conditions |
| `TREATMENT` | `treatment_id` | Available medical treatments |
| `PATIENT_COMPLAINT` | `(patient_no, complaint_id)` | Complaints recorded for a patient |
| `PATIENT_TREATMENT` | `pt_id` | Treatments administered for a specific complaint |
| `DOCTOR_PERFORMANCE` | `perf_id` | Consultant performance reviews of doctors |
| `ADMINISTERS` | `(staff_no, patient_no)` | Nurse-to-patient care assignments |
| `DOCTOR_EXPERIENCE` | `experience_id` | Prior employment history for doctors |

For a full attribute-level breakdown, see [`docs/relational_schema.txt`](docs/relational_schema.txt).

---

## Prerequisites

Before setting up the project, ensure the following are installed:

1. **Microsoft SQL Server** (Express edition is sufficient)
2. **SQL Server Management Studio (SSMS)** or Azure Data Studio
3. **PHP 7.4 or later** with the **Microsoft SQL Server Driver for PHP** (`sqlsrv` / `pdo_sqlsrv`)
4. A web server (Apache, IIS, or PHP's built-in server)

### Installing the PHP SQL Server Driver (Windows)

Download the appropriate driver from the [Microsoft Drivers for PHP for SQL Server](https://docs.microsoft.com/en-us/sql/connect/php/download-drivers-php-sql-server) page, then enable the extension in `php.ini`:

```ini
extension=sqlsrv
extension=pdo_sqlsrv
```

Verify installation:

```bash
php -m | findstr sqlsrv
```

---

## Installation & Setup

### Step 1 — Create the Database

Open SSMS (or Azure Data Studio) and execute the scripts **in order**:

```sql
-- 1. Create tables
-- Run: sql/schema.sql

-- 2. Load sample data
-- Run: sql/seed_data.sql

-- 3. Create DOCTOR_EXPERIENCE table and run analytical queries
-- Run: sql/queries.sql
```

> **Note:** `schema.sql` creates a database named `IvorHospitalDB`. If you prefer a different name, update both the `CREATE DATABASE` statement in `schema.sql` and the `$database` variable in `web/db.php` to match.

### Step 2 — Configure the Database Connection

Edit [`web/db.php`](web/db.php) with your SQL Server instance details:

```php
$server   = "YOUR_PC_NAME\\SQLEXPRESS";   // SQL Server instance
$database = "IvorHospitalDB";              // Must match the database name from schema.sql
$uid      = "";                            // SQL Server username (empty for Windows Auth)
$pwd      = "";                            // SQL Server password
```

| Setting | Description |
|---|---|
| `$server` | Your SQL Server instance name (e.g. `localhost\SQLEXPRESS`) |
| `$database` | Database name — must match what was created in `schema.sql` |
| `$uid` / `$pwd` | Leave empty to use Windows Authentication |

---

## Running the Web Application

Navigate to the `web/` directory and start the PHP development server:

```bash
cd web
php -S localhost:8000
```

Open your browser and go to:

```
http://localhost:8000
```

Alternatively, deploy the `web/` folder to Apache or IIS and access it through your configured virtual host.

---

## Sample Data Reference

The seed script populates the database with realistic test data:

| Entity | Count | ID Range |
|---|---|---|
| Specialities | 10 | 1 – 10 |
| Wards | 10 | — (named, e.g. `nightingale`, `cardio west`) |
| Consultants | 5 | Staff No. 101 – 105 |
| Doctors | 10 | Staff No. 201 – 210 |
| Nurses | 15 | Staff No. 301 – 315 |
| Beds | 40 | Bed No. 1 – 40 |
| Care Units | 10 | Unit No. 1 – 10 |
| Patients | 30 | Patient No. 1001 – 1030 |
| Complaints | 15 | Complaint ID 1 – 15 |
| Treatments | 15 | Treatment ID 1 – 15 |

### Quick Test Queries

Try these in the web interface after setup:

- **Patient Record:** enter patient number `1001` (Ali Hassan — Fracture + Arthritis in Nightingale ward)
- **Ward Report:** select `nightingale` (Orthopedics, 4 beds, 3 nurses)
- **Doctor Performance:** select `#201 — Zain Raza` (Junior Houseman, 3 performance reviews)

---

## SQL Queries

[`sql/queries.sql`](sql/queries.sql) contains **12 analytical queries** covering common hospital reporting needs:

| Query | Description |
|---|---|
| Q1 | Doctors in each consultant's team |
| Q2 | Wards with day/night sisters, care units, and charge nurses |
| Q3 | Every patient's complaints, treatments, and treating doctor |
| Q4 | Junior housemen, their patients, and assigned staff nurses |
| Q5 | Consultants who are the sole representative of their speciality |
| Q6 | Complaint/treatment pairs with doctor performance history |
| Q7 | Patients with multiple complaints and their treatments |
| Q8 | All patients grouped by treatment within each complaint |
| Q9 | Performance review history for a specific doctor |
| Q10 | Full medical record for a specific patient |
| Q11 | Treatments for a specific complaint within a date range |
| Q12 | Staff count by position across the hospital |

Queries Q9, Q10, and Q11 accept parameters — edit the hard-coded IDs and date ranges at the bottom of each query before running.

---
