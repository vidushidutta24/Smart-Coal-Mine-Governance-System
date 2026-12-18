CREATE DATABASE IF NOT EXISTS CoalMineGovernance;
USE CoalMineGovernance;

CREATE TABLE Mine (
    Mine_ID INT AUTO_INCREMENT PRIMARY KEY,
    Mine_Name VARCHAR(150) NOT NULL,
    Location VARCHAR(255) NOT NULL,
    Operational_Status ENUM('Operational','Temporarily Inactive','Closed') NOT NULL DEFAULT 'Operational',
    Production_Capacity DECIMAL(12,2) NULL,
    CONSTRAINT uq_mine_name_location UNIQUE (Mine_Name, Location),
    CONSTRAINT chk_mine_capacity CHECK (Production_Capacity IS NULL OR Production_Capacity >= 0)
);

describe Mine;


CREATE TABLE Officer (
    Officer_ID INT AUTO_INCREMENT PRIMARY KEY,
    Mine_ID INT NOT NULL,
    Designation VARCHAR(100) NOT NULL,
    Department VARCHAR(100) NOT NULL,
    Contact_Number VARCHAR(25) NOT NULL,
    Joining_Date DATE NOT NULL,
    CONSTRAINT fk_officer_mine FOREIGN KEY (Mine_ID) REFERENCES Mine(Mine_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

describe Officer;


CREATE TABLE RegulatoryAuthority (
    Authority_ID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(150) NOT NULL,
    Type VARCHAR(100) NOT NULL,
    Contact VARCHAR(255) NOT NULL
);

describe RegulatoryAuthority;

CREATE TABLE ComplianceRequirement (
    Requirement_ID INT AUTO_INCREMENT PRIMARY KEY,
    Requirement_Name VARCHAR(180) NOT NULL,
    Description TEXT NULL,
    Category VARCHAR(80) NOT NULL,
    Frequency VARCHAR(80) NOT NULL,
    Due_Period VARCHAR(100) NULL,
    Status ENUM('Active','Inactive') NOT NULL DEFAULT 'Active',
    CONSTRAINT uq_requirement_name_category UNIQUE (Requirement_Name, Category)
);

CREATE TABLE ComplianceRecord (
    Compliance_Record_ID INT AUTO_INCREMENT PRIMARY KEY,
    Mine_ID INT NOT NULL,
    Requirement_ID INT NOT NULL,
    Due_Date DATE NULL,
    Submission_Date DATE NULL,
    Status ENUM('Pending','Submitted','Under Review','Compliant','Overdue','Rejected') NOT NULL DEFAULT 'Pending',
    Remarks TEXT NULL,
    Review_Date DATE NULL,
    CONSTRAINT fk_compliance_record_mine FOREIGN KEY (Mine_ID) REFERENCES Mine(Mine_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_compliance_record_requirement FOREIGN KEY (Requirement_ID) REFERENCES ComplianceRequirement(Requirement_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT uq_mine_requirement_due UNIQUE (Mine_ID, Requirement_ID, Due_Date),
    CONSTRAINT chk_compliance_submission_due CHECK (Submission_Date IS NULL OR Due_Date IS NULL OR Submission_Date >= Due_Date),
    CONSTRAINT chk_compliance_review_date CHECK (Review_Date IS NULL OR Submission_Date IS NULL OR Review_Date >= Submission_Date)
);

describe ComplianceRecord;

CREATE TABLE Inspection (
    Inspection_ID INT AUTO_INCREMENT PRIMARY KEY,
    Mine_ID INT NOT NULL,
    Inspection_Date DATE NOT NULL,
    Inspection_Type VARCHAR(100) NOT NULL,
    Inspection_Status ENUM('Scheduled','In Progress','Completed','Cancelled') NOT NULL DEFAULT 'Scheduled',
    Inspection_Summary TEXT NULL,
    Completion_Date DATE NULL,
    CONSTRAINT fk_inspection_mine FOREIGN KEY (Mine_ID) REFERENCES Mine(Mine_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_inspection_completion_date CHECK (Completion_Date IS NULL OR Completion_Date >= Inspection_Date),
    CONSTRAINT chk_completed_inspection_summary CHECK (Inspection_Status <> 'Completed' OR Inspection_Summary IS NOT NULL)
);

describe Inspection;

CREATE TABLE InspectionOfficer (
    Inspection_ID INT NOT NULL,
    Officer_ID INT NOT NULL,
    Officer_Role VARCHAR(100) NOT NULL,
    Participation_Date DATE NOT NULL,
    PRIMARY KEY (Inspection_ID, Officer_ID),
    CONSTRAINT fk_inspection_officer_inspection FOREIGN KEY (Inspection_ID) REFERENCES Inspection(Inspection_ID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_inspection_officer_officer FOREIGN KEY (Officer_ID) REFERENCES Officer(Officer_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

describe InspectionOfficer;

CREATE TABLE Observation (
    Observation_ID INT AUTO_INCREMENT PRIMARY KEY,
    Inspection_ID INT NOT NULL,
    Description TEXT NOT NULL,
    Category VARCHAR(100) NOT NULL,
    Severity ENUM('Low','Medium','High','Critical') NOT NULL,
    Observation_Date DATE NOT NULL,
    Status ENUM('Open','Under Review','Resolved','Closed') NOT NULL DEFAULT 'Open',
    Remarks TEXT NULL,
    CONSTRAINT fk_observation_inspection FOREIGN KEY (Inspection_ID) REFERENCES Inspection(Inspection_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

describe Observation;

CREATE TABLE Contractor (
    Contractor_ID INT AUTO_INCREMENT PRIMARY KEY,
    Company_Name VARCHAR(180) NOT NULL,
    Contract_Type VARCHAR(100) NOT NULL,
    Registration_Number VARCHAR(100) NOT NULL UNIQUE,
    Contact_Number VARCHAR(25) NOT NULL,
    Contract_Start_Date DATE NOT NULL,
    Contract_End_Date DATE NULL,
    Status ENUM('Active','Expired','Suspended','Terminated') NOT NULL DEFAULT 'Active',
    CONSTRAINT chk_contractor_dates CHECK (Contract_End_Date IS NULL OR Contract_End_Date >= Contract_Start_Date)
);

describe Contractor;

CREATE TABLE CorrectiveAction (
    Action_ID INT AUTO_INCREMENT PRIMARY KEY,
    Observation_ID INT NOT NULL,
    Contractor_ID INT NULL,
    Action_Description TEXT NOT NULL,
    Assigned_Date DATE NOT NULL,
    Due_Date DATE NOT NULL,
    Completion_Date DATE NULL,
    Verified_Date DATE NULL,
    Priority ENUM('Low','Medium','High','Critical') NOT NULL DEFAULT 'Medium',
    Status ENUM('Assigned','In Progress','Completed','Overdue','Verified','Closed') NOT NULL DEFAULT 'Assigned',
    Remarks TEXT NULL,
    CONSTRAINT fk_action_observation FOREIGN KEY (Observation_ID) REFERENCES Observation(Observation_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_action_contractor FOREIGN KEY (Contractor_ID) REFERENCES Contractor(Contractor_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_action_due_date CHECK (Due_Date >= Assigned_Date),
    CONSTRAINT chk_action_completion_date CHECK (Completion_Date IS NULL OR Completion_Date >= Assigned_Date),
    CONSTRAINT chk_closed_action_verified CHECK (Status <> 'Closed' OR (Completion_Date IS NOT NULL AND Verified_Date IS NOT NULL)),
    CONSTRAINT chk_action_verified_date CHECK (Verified_Date IS NULL OR (Completion_Date IS NOT NULL AND Verified_Date >= Completion_Date))
);

describe CorrectiveAction;

CREATE TABLE Incident (
    Incident_ID INT AUTO_INCREMENT PRIMARY KEY,
    Mine_ID INT NOT NULL,
    Incident_Date DATETIME NOT NULL,
    Incident_Type VARCHAR(100) NOT NULL,
    Description TEXT NOT NULL,
    Severity ENUM('Low','Medium','High','Critical') NOT NULL,
    Location VARCHAR(255) NOT NULL,
    Status ENUM('Reported','Under Investigation','Resolved','Closed') NOT NULL DEFAULT 'Reported',
    Reported_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Resolution_Date DATETIME NULL,
    CONSTRAINT fk_incident_mine FOREIGN KEY (Mine_ID) REFERENCES Mine(Mine_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_incident_resolution_date CHECK (Resolution_Date IS NULL OR Resolution_Date >= Incident_Date)
);

describe Incident;

CREATE TABLE Report (
    Report_ID INT AUTO_INCREMENT PRIMARY KEY,
    Mine_ID INT NOT NULL,
    Authority_ID INT NULL,
    Report_Type VARCHAR(100) NOT NULL,
    Report_Date DATE NOT NULL,
    Reporting_Period VARCHAR(100) NULL,
    Submission_Date DATE NULL,
    Status ENUM('Draft','Submitted','Under Review','Accepted','Rejected') NOT NULL DEFAULT 'Draft',
    Remarks TEXT NULL,
    CONSTRAINT fk_report_mine FOREIGN KEY (Mine_ID) REFERENCES Mine(Mine_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_report_authority FOREIGN KEY (Authority_ID) REFERENCES RegulatoryAuthority(Authority_ID)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT chk_report_submission_date CHECK (Submission_Date IS NULL OR Submission_Date >= Report_Date)
);

describe Report;

CREATE TABLE Alert (
    Alert_ID INT AUTO_INCREMENT PRIMARY KEY,
    Compliance_Record_ID INT NULL,
    Observation_ID INT NULL,
    Alert_Type VARCHAR(100) NOT NULL,
    Alert_Date DATETIME NOT NULL,
    Severity ENUM('Low','Medium','High','Critical') NOT NULL,
    Message TEXT NOT NULL,
    Status ENUM('Active','Acknowledged','Escalated','Resolved','Closed') NOT NULL DEFAULT 'Active',
    Resolution_Date DATETIME NULL,
    CONSTRAINT fk_alert_compliance_record FOREIGN KEY (Compliance_Record_ID) REFERENCES ComplianceRecord(Compliance_Record_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_alert_observation FOREIGN KEY (Observation_ID) REFERENCES Observation(Observation_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_alert_resolution_date CHECK (
        (Status NOT IN ('Resolved','Closed') AND Resolution_Date IS NULL) OR
        (Status IN ('Resolved','Closed') AND Resolution_Date IS NOT NULL)
    )
);

describe Alert;