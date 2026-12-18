USE CoalMineGovernance;

/* =========================================================
   1. MINE
   ========================================================= */

INSERT INTO Mine
(Mine_Name, Location, Operational_Status, Production_Capacity)
VALUES
('Shakti Coal Mine', 'Jharkhand', 'Operational', 450000.00),
('Green Valley Mine', 'Odisha', 'Operational', 380000.00),
('Eastern Coal Mine', 'Chhattisgarh', 'Temporarily Inactive', 250000.00);


/* =========================================================
   2. OFFICER
   ========================================================= */

INSERT INTO Officer
(Mine_ID, Designation, Department, Contact_Number, Joining_Date)
VALUES
(1, 'Mine Safety Officer', 'Safety', '9876543210', '2024-01-15'),
(1, 'Environmental Officer', 'Environment', '9876543211', '2024-03-10'),
(2, 'Compliance Officer', 'Compliance', '9876543212', '2023-08-20'),
(2, 'Mining Engineer', 'Operations', '9876543213', '2022-07-12'),
(3, 'Safety Inspector', 'Safety', '9876543214', '2025-01-05');


/* =========================================================
   3. REGULATORY AUTHORITY
   ========================================================= */

INSERT INTO RegulatoryAuthority
(Name, Type, Contact)
VALUES
('Ministry of Coal', 'Central Government', 'contact@coal.gov.in'),
('Coal Mines Safety Directorate', 'Regulatory Body', 'safety@cmsd.gov.in'),
('State Pollution Control Board', 'Environmental Authority', 'spcb@example.gov.in');


/* =========================================================
   4. COMPLIANCE REQUIREMENT
   ========================================================= */

INSERT INTO ComplianceRequirement
(Requirement_Name, Description, Category, Frequency, Due_Period, Status)
VALUES
('Mine Safety Inspection',
 'Periodic inspection of mine safety conditions.',
 'Safety', 'Monthly', '30 Days', 'Active'),

('Environmental Clearance Compliance',
 'Verification of compliance with environmental conditions.',
 'Environment', 'Quarterly', '90 Days', 'Active'),

('Worker Safety Training',
 'Mandatory safety training for mine workers.',
 'Labour Safety', 'Quarterly', '90 Days', 'Active'),

('Emergency Response Plan Review',
 'Review and update of emergency response procedures.',
 'Emergency', 'Annual', '365 Days', 'Active');


/* =========================================================
   5. COMPLIANCE RECORD
   ========================================================= */

INSERT INTO ComplianceRecord
(Mine_ID, Requirement_ID, Due_Date, Submission_Date,
 Status, Remarks, Review_Date)
VALUES
(1, 1, '2026-11-10', '2026-11-10',
 'Compliant', 'Monthly safety inspection completed.', '2026-11-11'),

(1, 2, '2026-12-15', '2026-12-15',
 'Under Review', 'Environmental documents submitted for review.', '2026-12-16'),

(2, 1, '2026-11-15', '2026-11-15',
 'Submitted', 'Safety inspection report submitted.', NULL),

(2, 3, '2026-12-20', NULL,
 'Pending', 'Training session scheduled.', NULL),

(3, 4, '2026-10-30', '2026-10-30',
 'Compliant', 'Emergency response plan reviewed.', '2026-11-01');


/* =========================================================
   6. INSPECTION
   ========================================================= */

INSERT INTO Inspection
(Mine_ID, Inspection_Date, Inspection_Type,
 Inspection_Status, Inspection_Summary, Completion_Date)
VALUES
(1, '2026-11-05', 'Safety Inspection',
 'Completed',
 'Routine safety inspection completed successfully.',
 '2026-11-06'),

(1, '2026-11-20', 'Environmental Inspection',
 'Scheduled',
 NULL,
 NULL),

(2, '2026-11-08', 'Regulatory Inspection',
 'Completed',
 'Regulatory compliance inspection completed.',
 '2026-11-09'),

(3, '2026-10-25', 'Emergency Preparedness Inspection',
 'Completed',
 'Emergency preparedness procedures reviewed.',
 '2026-10-26');


/* =========================================================
   7. INSPECTION OFFICER
   ========================================================= */

INSERT INTO InspectionOfficer
(Inspection_ID, Officer_ID, Officer_Role, Participation_Date)
VALUES
(1, 1, 'Lead Inspector', '2026-11-05'),
(1, 2, 'Environmental Observer', '2026-11-05'),
(2, 2, 'Environmental Inspector', '2026-11-20'),
(3, 3, 'Lead Inspector', '2026-11-08'),
(3, 4, 'Technical Inspector', '2026-11-08'),
(4, 5, 'Safety Inspector', '2026-10-25');


/* =========================================================
   8. OBSERVATION
   ========================================================= */

INSERT INTO Observation
(Inspection_ID, Description, Category, Severity,
 Observation_Date, Status, Remarks)
VALUES
(1,
 'Emergency exit signage was found damaged.',
 'Safety',
 'Medium',
 '2026-11-05',
 'Open',
 'Replacement required.'),

(1,
 'Fire extinguishers were properly maintained.',
 'Fire Safety',
 'Low',
 '2026-11-05',
 'Closed',
 'No corrective action required.'),

(3,
 'Safety documentation was incomplete.',
 'Compliance',
 'High',
 '2026-11-08',
 'Under Review',
 'Additional documentation requested.'),

(4,
 'Emergency response equipment was properly maintained.',
 'Emergency',
 'Low',
 '2026-10-25',
 'Resolved',
 'Equipment verified during inspection.');


/* =========================================================
   9. CONTRACTOR
   ========================================================= */

INSERT INTO Contractor
(Company_Name, Contract_Type, Registration_Number,
 Contact_Number, Contract_Start_Date, Contract_End_Date, Status)
VALUES
('SafeTech Solutions', 'Safety Equipment',
 'REG-ST-001', '9000000001',
 '2025-01-01', '2027-01-01', 'Active'),

('EcoMine Services', 'Environmental Services',
 'REG-EM-002', '9000000002',
 '2024-06-01', '2026-12-31', 'Active'),

('Mining Support Corp', 'Maintenance',
 'REG-MS-003', '9000000003',
 '2023-04-15', '2026-04-14', 'Expired');


/* =========================================================
   10. CORRECTIVE ACTION
   ========================================================= */

INSERT INTO CorrectiveAction
(Observation_ID, Contractor_ID, Action_Description,
 Assigned_Date, Due_Date, Completion_Date,
 Verified_Date, Priority, Status, Remarks)
VALUES
(1, 1,
 'Replace damaged emergency exit signage.',
 '2026-11-06',
 '2026-11-15',
 NULL,
 NULL,
 'High',
 'In Progress',
 'Replacement work initiated.'),

(3, NULL,
 'Submit missing safety documentation.',
 '2026-11-09',
 '2026-11-20',
 NULL,
 NULL,
 'High',
 'Assigned',
 'Awaiting documents from mine management.'),

(4, 1,
 'Verify emergency response equipment.',
 '2026-10-26',
 '2026-10-30',
 '2026-10-28',
 '2026-10-29',
 'Low',
 'Verified',
 'Equipment verified successfully.');


/* =========================================================
   11. INCIDENT
   ========================================================= */

INSERT INTO Incident
(Mine_ID, Incident_Date, Incident_Type,
 Description, Severity, Location, Status,
 Reported_Date, Resolution_Date)
VALUES
(1,
 '2026-11-04 10:30:00',
 'Equipment Failure',
 'Conveyor belt malfunction detected during operations.',
 'Medium',
 'Processing Unit A',
 'Resolved',
 '2026-11-04 11:00:00',
 '2026-11-05 15:00:00'),

(2,
 '2026-11-07 14:20:00',
 'Safety Violation',
 'Worker was found operating without required protective equipment.',
 'High',
 'Mining Zone B',
 'Under Investigation',
 '2026-11-07 14:40:00',
 NULL),

(3,
 '2026-10-20 09:15:00',
 'Minor Injury',
 'Worker suffered a minor injury during maintenance activity.',
 'Low',
 'Maintenance Area',
 'Closed',
 '2026-10-20 09:30:00',
 '2026-10-21 16:00:00');


/* =========================================================
   12. REPORT
   ========================================================= */

INSERT INTO Report
(Mine_ID, Authority_ID, Report_Type,
 Report_Date, Reporting_Period, Submission_Date,
 Status, Remarks)
VALUES
(1, 1,
 'Monthly Compliance Report',
 '2026-11-01',
 'October 2026',
 '2026-11-03',
 'Accepted',
 'Monthly compliance report accepted by authority.'),

(1, 2,
 'Safety Inspection Report',
 '2026-11-06',
 'November 2026',
 '2026-11-08',
 'Submitted',
 'Safety inspection report submitted.'),

(2, 3,
 'Environmental Report',
 '2026-10-01',
 'Q3 2026',
 '2026-10-05',
 'Under Review',
 'Environmental report is under review.'),

(3, NULL,
 'Emergency Preparedness Report',
 '2026-10-27',
 'October 2026',
 '2026-10-29',
 'Accepted',
 'Emergency preparedness report accepted.');


/* =========================================================
   13. ALERT
   ========================================================= */

INSERT INTO Alert
(Compliance_Record_ID, Observation_ID,
 Alert_Type, Alert_Date, Severity,
 Message, Status, Resolution_Date)
VALUES
(1, NULL,
 'Compliance Reminder',
 '2026-11-01 09:00:00',
 'Low',
 'Monthly safety compliance record has been reviewed.',
 'Acknowledged',
 NULL),

(NULL, 1,
 'Safety Observation',
 '2026-11-06 10:00:00',
 'High',
 'Damaged emergency exit signage requires corrective action.',
 'Active',
 NULL),

(NULL, 3,
 'Compliance Alert',
 '2026-11-09 12:00:00',
 'High',
 'Incomplete safety documentation detected.',
 'Active',
 NULL),

(5, NULL,
 'Compliance Confirmation',
 '2026-10-31 10:00:00',
 'Low',
 'Emergency response plan compliance confirmed.',
 'Resolved',
 '2026-11-01 14:00:00');
 
 select * from mine;
 
 select * from ComplianceRecord;
 
 select * from InspectionOfficer;
 
 select * from Alert;
 
 SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'CoalMineGovernance'
ORDER BY TABLE_NAME;

SELECT m.Mine_Name,
       o.Officer_ID,
       o.Designation,
       o.Department
FROM Mine m
JOIN Officer o ON m.Mine_ID=o.Mine_ID
ORDER BY m.Mine_ID, o.Officer_ID;

SELECT m.Mine_Name,
       cr.Compliance_Record_ID,
       r.Requirement_Name,
       cr.Due_Date,
       cr.Status
FROM Mine m
JOIN ComplianceRecord cr ON m.Mine_ID=cr.Mine_ID
JOIN ComplianceRequirement r ON cr.Requirement_ID=r.Requirement_ID
ORDER BY m.Mine_ID, cr.Compliance_Record_ID;

SELECT i.Inspection_ID,
       m.Mine_Name,
       o.Officer_ID,
       o.Designation,
       io.Officer_Role
FROM Inspection i
JOIN Mine m ON i.Mine_ID=m.Mine_ID
JOIN InspectionOfficer io ON i.Inspection_ID=io.Inspection_ID
JOIN Officer o ON io.Officer_ID=o.Officer_ID
ORDER BY i.Inspection_ID;

SELECT ca.Action_ID, ob.Observation_ID, c.Company_Name,
       ca.Status, ca.Priority
FROM CorrectiveAction ca
JOIN Observation ob ON ca.Observation_ID=ob.Observation_ID
LEFT JOIN Contractor c ON ca.Contractor_ID=c.Contractor_ID
ORDER BY ca.Action_ID;


SELECT a.Alert_ID, a.Alert_Type, a.Severity, a.Status,
       cr.Compliance_Record_ID, ob.Observation_ID
FROM Alert a
LEFT JOIN ComplianceRecord cr ON a.Compliance_Record_ID=cr.Compliance_Record_ID
LEFT JOIN Observation ob ON a.Observation_ID=ob.Observation_ID
ORDER BY a.Alert_ID;

-- Expected duplicate-registration failure:
INSERT INTO Contractor
(Company_Name, Contract_Type, Registration_Number, Contact_Number, Contract_Start_Date, Status)
VALUES ('Duplicate Contractor','Testing','REG-ST-001','9000000000','2026-11-01','Active');

-- Expected FK failure test:
INSERT INTO Officer (Mine_ID, Designation, Department, Contact_Number, Joining_Date)
VALUES (9999,'Test Officer','Test','0000000000','2026-01-01');
