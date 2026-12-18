CREATE DATABASE IF NOT EXISTS CoalMineGovernance;
USE CoalMineGovernance;

USE CoalMineGovernance;
SHOW TABLES;

DESCRIBE Mine;
DESCRIBE Officer;

DESCRIBE ComplianceRequirement;

DESCRIBE ComplianceRecord;

DESCRIBE Inspection;

DESCRIBE InspectionOfficer;

DESCRIBE Observation;

DESCRIBE Contractor;

DESCRIBE CorrectiveAction;

DESCRIBE Incident;

DESCRIBE Report;

DESCRIBE Alert;

SELECT m.Mine_Name,
       cr.Compliance_Record_ID,
       r.Requirement_Name,
       cr.Due_Date,
       cr.Status
FROM Mine m
JOIN ComplianceRecord cr
    ON m.Mine_ID = cr.Mine_ID
JOIN ComplianceRequirement r
    ON cr.Requirement_ID = r.Requirement_ID
ORDER BY m.Mine_ID, cr.Compliance_Record_ID;

INSERT INTO Officer
(Mine_ID, Designation, Department, Contact_Number, Joining_Date)
VALUES
(9999, 'Test Officer', 'Test', '0000000000', '2026-01-01');

INSERT INTO Contractor
(Company_Name, Contract_Type, Registration_Number,
 Contact_Number, Contract_Start_Date, Status)
VALUES
('Duplicate Contractor',
 'Testing',
 'REG-ST-001',
 '9000000000',
 '2026-11-01',
 'Active');