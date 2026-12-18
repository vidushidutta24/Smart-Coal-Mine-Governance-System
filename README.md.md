# Smart Coal Mine Governance and Compliance Monitoring System

A comprehensive **Database Management Systems (DBMS)** case study and MySQL 8.x implementation designed to streamline statutory compliance, safety inspections, incident tracking, corrective actions, and regulatory reporting for coal mines.

---

## Student & Project Information

| Detail | Value |
| :--- | :--- |
| **Student Name** | Vidushi |
| **Roll Number** | 2510993440 |
| **Course** | BE CSE (AI&ML) |
| **Group** | G-9 |
| **Faculty** | Mr. Harsh Bansal |
| **Institution** | Chitkara University, Rajpura, Punjab |
| **Domain** | Coal Mining Governance and Compliance Management |
| **DBMS** | MySQL 8.x (`CoalMineGovernance`) |

---

## Table of Contents

1. [System Overview](#system-overview)
2. [Scope](#scope)
3. [Real-World References](#real-world-references)
4. [Project Phases](#project-phases)
5. [Database Schema (13 Normalized Relations)](#database-schema-13-normalized-relations)
6. [Normalization Summary (1NF → BCNF)](#normalization-summary-1nf--bcnf)
7. [Phase 4: Applied MySQL Stored Programs](#phase-4-applied-mysql-stored-programs)
8. [Integrity Rules & Constraints](#integrity-rules--constraints)
9. [How to Run Locally](#how-to-run-locally)

---

## System Overview

The **Smart Coal Mine Governance and Compliance Monitoring System** centralizes operational governance, safety, and compliance activities across coal mines. It supports mine officers, compliance personnel, external contractors, and regulatory authorities by enabling:

* Centralized tracking of mines, assigned officers, contractors, and regulatory authorities.
* Statutory compliance requirement definitions and per-mine submission/review tracking.
* Mine inspection scheduling, multi-officer participation, and observation logging.
* Corrective action assignment (internal or to active external contractors) and verification.
* Safety, operational, and environmental incident recording.
* Regulatory report generation and submission.
* Automated alerts and escalations linked to overdue compliance records or critical observations.

---

## Scope

### Included

* Mine, officer, contractor, and regulatory authority management
* Compliance requirement and compliance record tracking
* Inspection management and observation tracking
* Corrective action monitoring and verification
* Incident recording and regulatory report management
* Alert and escalation tracking

### Excluded

* Worker attendance, payroll, and financial management
* Detailed production planning and scheduling
* GIS and spatial database implementation
* AI/ML prediction algorithms, OCR, and blockchain implementation
* Mobile application, UI, and dashboard design

---

## Real-World References

1. **Ministry of Coal — Single Window Clearance System (SWCS):** Referenced for understanding centralized tracking of statutory clearances, application status, observations, and time-bound compliance workflows.
2. **Directorate General of Mines Safety (DGMS):** Referenced for modeling mine inspections, safety observations, accidents/incidents, improvement notices, and regulatory monitoring.

*(Note: No database structures from either system were copied.)*

---

## Project Phases

* **Phase 1 — Requirements & Conceptual Design:** System overview, scope boundaries, real-world references, 12 core entities with attributes/constraints, 14 relationships, business rules, and core transaction flows.
* **Phase 2 — ER Modelling & Relational Schema:** Individual and integrated Chen-notation ER diagrams, associative entities (`ComplianceRecord`, `InspectionOfficer`), foreign key mappings, and initial MySQL `CREATE TABLE` DDL.
* **Phase 3 — Normalization & Verification:** Conceptual universal relation (`COALMINE_UNIVERSAL`), functional dependencies, attribute closures, candidate/alternate key analysis, decomposition through **1NF → 2NF → 3NF → BCNF**, sample `INSERT` data, `JOIN` queries, and negative integrity tests (FK error `1452`, UNIQUE error `1062`).
* **Phase 4 — Applied Stored Programs in MySQL:** Two cursors, two transactional stored procedures (`IN`/`OUT` parameters), two reusable functions, and two `BEFORE` triggers using `NOT FOUND` / `SQLEXCEPTION` handlers, `SIGNAL SQLSTATE '45000'`, and `RESIGNAL`.

---

## Database Schema (13 Normalized Relations)

| \# | Table Name | Primary Key | Foreign Keys | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `Mine` | `Mine_ID` | — | Stores coal mine details and operational status. |
| 2 | `Officer` | `Officer_ID` | `Mine_ID → Mine` | Stores officers assigned to mines for monitoring. |
| 3 | `RegulatoryAuthority` | `Authority_ID` | — | Stores government/regulatory bodies receiving reports. |
| 4 | `ComplianceRequirement` | `Requirement_ID` | — | Stores statutory safety, environmental, and labour requirements. |
| 5 | `ComplianceRecord` | `Compliance_Record_ID` | `Mine_ID → Mine`, `Requirement_ID → ComplianceRequirement` | Associative entity tracking each mine's compliance status and dates. |
| 6 | `Inspection` | `Inspection_ID` | `Mine_ID → Mine` | Stores scheduled and completed mine inspections. |
| 7 | `InspectionOfficer` | `(Inspection_ID, Officer_ID)` | `Inspection_ID → Inspection`, `Officer_ID → Officer` | Resolves the M:N relationship between officers and inspections. |
| 8 | `Observation` | `Observation_ID` | `Inspection_ID → Inspection` | Stores findings and issues logged during inspections. |
| 9 | `Contractor` | `Contractor_ID` | — (`Registration_Number` UNIQUE) | Stores external contractors executing corrective work. |
| 10 | `CorrectiveAction` | `Action_ID` | `Observation_ID → Observation`, `Contractor_ID → Contractor` (nullable) | Tracks remediation actions, priorities, and verification. |
| 11 | `Incident` | `Incident_ID` | `Mine_ID → Mine` | Records safety, operational, and environmental incidents. |
| 12 | `Report` | `Report_ID` | `Mine_ID → Mine`, `Authority_ID → RegulatoryAuthority` (nullable) | Tracks regulatory and internal compliance reports. |
| 13 | `Alert` | `Alert_ID` | `Compliance_Record_ID` (nullable), `Observation_ID` (nullable) | Tracks warnings from *either* a compliance record or an observation. |

---

## Normalization Summary (1NF → BCNF)

* **1NF:** All attributes are atomic, repeating groups are eliminated, and each table has a unique identifier.
* **2NF:** All tables except `InspectionOfficer` use single-attribute primary keys. In `InspectionOfficer`, both `Officer_Role` and `Participation_Date` depend on the full composite key `(Inspection_ID, Officer_ID)`.
* **3NF:** Transitive dependencies are removed by separating master entities (`Mine`, `ComplianceRequirement`, `RegulatoryAuthority`, `Contractor`) from transactional tables.
* **BCNF:** For every non-trivial functional dependency $X \rightarrow Y$, the determinant $X$ is a superkey (including alternate candidate key `Contractor.Registration_Number`). The decomposition is **lossless** and **dependency-preserving**.

---

## Phase 4: Applied MySQL Stored Programs

| Type | Name | Purpose |
| :--- | :--- | :--- |
| **Cursor 1** | `sp_cursor_overdue_compliance_review()` | Scans overdue `Pending` / `Submitted` / `Under Review` compliance records row by row into a temporary review table. |
| **Cursor 2** | `sp_cursor_critical_observation_review()` | Lists open `High` and `Critical` observations ordered by severity (`Critical` first) with their associated `Mine_ID`. |
| **Procedure 1** | `sp_assign_contractor_to_action(IN p_action_id, IN p_contractor_id, OUT p_result)` | Uses a transaction (`FOR UPDATE`) to validate action/contractor status and assign an `Active` contractor. |
| **Procedure 2** | `sp_mark_compliance_compliant(IN p_compliance_record_id, OUT p_result)` | Validates submission date and status (`Submitted` / `Under Review`) before marking a record `Compliant`. |
| **Function 1** | `fn_open_observation_count(p_mine_id)` | Returns the count of `Open` or `Under Review` observations for a given mine. |
| **Function 2** | `fn_mine_compliance_percentage(p_mine_id)` | Returns the percentage of `Compliant` records for a mine (`0.00` if no records exist). |
| **Trigger 1** | `trg_validate_compliance_record_bi` | `BEFORE INSERT` on `ComplianceRecord`: requires an `Active` requirement, valid date order, and both dates when status is `Compliant`. |
| **Trigger 2** | `trg_validate_corrective_action_bu` | `BEFORE UPDATE` on `CorrectiveAction`: validates date order, enforces `Active` contractor status, and blocks `Closed` status without `Completion_Date` and `Verified_Date`. |

---

## Integrity Rules & Constraints

* **Standardized Severities:** `Low`, `Medium`, `High`, `Critical`
* **Mutually Exclusive Alert Source:** Every `Alert` row must populate **exact one** of `Compliance_Record_ID` or `Observation_ID`.
* **Closure Verification:** A `CorrectiveAction` cannot be set to `Closed` without both `Completion_Date` and `Verified_Date`.
* **Temporal Validations:** Enforced via `CHECK` constraints and triggers (e.g., `Contract_End_Date >= Contract_Start_Date`, `Resolution_Date >= Incident_Date`, `Submission_Date >= Report_Date`).
* **Exception Handling:** Uses `CONTINUE HANDLER FOR NOT FOUND`, `EXIT HANDLER FOR SQLEXCEPTION` with `ROLLBACK`, `SIGNAL SQLSTATE '45000'`, and `RESIGNAL`.

---

## How to Run Locally

1. Open **MySQL Workbench** and connect to your **MySQL 8.x** server.
2. Execute the schema creation script to create the `CoalMineGovernance` database and all 13 tables in foreign-key dependency order.
3. Run the sample `INSERT` script to populate test mines, officers, requirements, inspections, observations, contractors, actions, incidents, reports, and alerts.
4. Execute the Phase 4 stored programs script to create the cursors, procedures, functions, and triggers.
5. Verify using:

   ```sql
   USE CoalMineGovernance;
   SHOW TABLES;
   CALL sp_cursor_overdue_compliance_review();
   CALL sp_cursor_critical_observation_review();
   SELECT Mine_ID, Mine_Name,
          fn_open_observation_count(Mine_ID) AS Open_Observations,
          fn_mine_compliance_percentage(Mine_ID) AS Compliance_Percentage
   FROM Mine;
   ```
6. *(Optional)* Run negative tests (such as inserting an invalid `Mine_ID` into `Officer` or a duplicate `Registration_Number` into `Contractor`) on a disposable test copy to confirm constraint enforcement.