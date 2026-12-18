USE CoalMineGovernance;
SELECT DATABASE();
SHOW TABLES;

DROP PROCEDURE IF EXISTS sp_cursor_overdue_compliance_review;

DELIMITER $$

CREATE PROCEDURE sp_cursor_overdue_compliance_review()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_record_id INT;
    DECLARE v_mine_id INT;
    DECLARE v_due_date DATE;
    DECLARE v_status VARCHAR(30);

    DECLARE cur_overdue CURSOR FOR
        SELECT Compliance_Record_ID, Mine_ID, Due_Date, Status
        FROM ComplianceRecord
        WHERE Due_Date IS NOT NULL
          AND Due_Date < CURRENT_DATE()
          AND Status IN ('Pending', 'Submitted', 'Under Review')
        ORDER BY Due_Date, Compliance_Record_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_overdue_compliance_review;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_overdue_compliance_review;

    CREATE TEMPORARY TABLE tmp_overdue_compliance_review (
        Compliance_Record_ID INT,
        Mine_ID INT,
        Due_Date DATE,
        Previous_Status VARCHAR(60),
        Review_Result VARCHAR(80)
    );

    OPEN cur_overdue;

    compliance_loop: LOOP

        FETCH cur_overdue
        INTO v_record_id, v_mine_id, v_due_date, v_status;

        IF v_done = 1 THEN
            LEAVE compliance_loop;
        END IF;

        INSERT INTO tmp_overdue_compliance_review
        VALUES (
            v_record_id,
            v_mine_id,
            v_due_date,
            v_status,
            'Requires compliance team attention'
        );

    END LOOP;

    CLOSE cur_overdue;

    SELECT *
    FROM tmp_overdue_compliance_review
    ORDER BY Due_Date, Compliance_Record_ID;

END$$

DELIMITER ;


SHOW PROCEDURE STATUS
WHERE Name = 'sp_cursor_overdue_compliance_review';

CALL sp_cursor_overdue_compliance_review();


DELIMITER $$

DROP PROCEDURE IF EXISTS sp_cursor_critical_observation_review$$

CREATE PROCEDURE sp_cursor_critical_observation_review()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_observation_id INT;
    DECLARE v_inspection_id INT;
    DECLARE v_mine_id INT;
    DECLARE v_category VARCHAR(100);
    DECLARE v_severity VARCHAR(20);
    DECLARE v_status VARCHAR(30);

    DECLARE cur_observations CURSOR FOR
        SELECT o.Observation_ID, o.Inspection_ID, i.Mine_ID,
               o.Category, o.Severity, o.Status
        FROM Observation AS o
        INNER JOIN Inspection AS i
            ON i.Inspection_ID = o.Inspection_ID
        WHERE o.Severity IN ('High', 'Critical')
          AND o.Status IN ('Open', 'Under Review')
        ORDER BY
            CASE o.Severity
                WHEN 'Critical' THEN 1
                ELSE 2
            END,
            o.Observation_Date,
            o.Observation_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_priority_observation_review;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_priority_observation_review;

    CREATE TEMPORARY TABLE tmp_priority_observation_review (
        Observation_ID INT,
        Inspection_ID INT,
        Mine_ID INT,
        Category VARCHAR(100),
        Severity VARCHAR(20),
        Current_Status VARCHAR(30),
        Review_Instruction VARCHAR(100)
    );

    OPEN cur_observations;

    observation_loop: LOOP

        FETCH cur_observations
        INTO v_observation_id, v_inspection_id, v_mine_id,
             v_category, v_severity, v_status;

        IF v_done = 1 THEN
            LEAVE observation_loop;
        END IF;

        INSERT INTO tmp_priority_observation_review
        VALUES (
            v_observation_id,
            v_inspection_id,
            v_mine_id,
            v_category,
            v_severity,
            v_status,
            'Prioritize corrective action'
        );

    END LOOP;

    CLOSE cur_observations;

    SELECT *
    FROM tmp_priority_observation_review
    ORDER BY Observation_ID;

END$$

DELIMITER ;

CALL sp_cursor_critical_observation_review();


DELIMITER $$

DROP PROCEDURE IF EXISTS sp_assign_contractor_to_action$$

CREATE PROCEDURE sp_assign_contractor_to_action(
    IN p_action_id INT,
    IN p_contractor_id INT,
    OUT p_result VARCHAR(200)
)
BEGIN
    DECLARE v_action_count INT DEFAULT 0;
    DECLARE v_contractor_status VARCHAR(20) DEFAULT NULL;
    DECLARE v_action_status VARCHAR(30);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_result = 'Assignment failed; transaction rolled back';
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COUNT(*)
    INTO v_action_count
    FROM CorrectiveAction
    WHERE Action_ID = p_action_id;

    IF v_action_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Corrective action does not exist';
    END IF;

    SELECT Status
    INTO v_action_status
    FROM CorrectiveAction
    WHERE Action_ID = p_action_id
    FOR UPDATE;

    IF v_action_status IN ('Closed', 'Verified') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Verified or closed action cannot be reassigned';
    END IF;

    BEGIN
        DECLARE CONTINUE HANDLER FOR NOT FOUND
            SET v_contractor_status = NULL;

        SELECT Status
        INTO v_contractor_status
        FROM Contractor
        WHERE Contractor_ID = p_contractor_id
        FOR UPDATE;
    END;

    IF v_contractor_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Contractor does not exist';
    END IF;

    IF v_contractor_status <> 'Active' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only Active contractors can receive new actions';
    END IF;

    UPDATE CorrectiveAction
    SET Contractor_ID = p_contractor_id,
        Remarks = CONCAT(
            COALESCE(Remarks, ''),
            CASE
                WHEN Remarks IS NULL OR Remarks = '' THEN ''
                ELSE ' | '
            END,
            'Contractor assigned through Phase 4 procedure'
        )
    WHERE Action_ID = p_action_id;

    COMMIT;

    SET p_result = 'Active contractor assigned successfully';

END$$

DELIMITER ;

SET @result = '';

CALL sp_assign_contractor_to_action(1, 2, @result);

SELECT @result AS Assignment_Result;


DELIMITER $$

DROP PROCEDURE IF EXISTS sp_mark_compliance_compliant$$

CREATE PROCEDURE sp_mark_compliance_compliant(
    IN p_compliance_record_id INT,
    OUT p_result VARCHAR(200)
)
BEGIN
    DECLARE v_status VARCHAR(30) DEFAULT NULL;
    DECLARE v_submission_date DATE DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_result = 'Compliance review failed; transaction rolled back';
        RESIGNAL;
    END;

    START TRANSACTION;

    BEGIN
        DECLARE CONTINUE HANDLER FOR NOT FOUND
            SET v_status = NULL;

        SELECT Status, Submission_Date
        INTO v_status, v_submission_date
        FROM ComplianceRecord
        WHERE Compliance_Record_ID = p_compliance_record_id
        FOR UPDATE;
    END;

    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Compliance record does not exist';
    END IF;

    IF v_submission_date IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A submission date is required before approval';
    END IF;

    IF v_status NOT IN ('Submitted', 'Under Review') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only Submitted or Under Review records can be approved';
    END IF;

    UPDATE ComplianceRecord
    SET Status = 'Compliant',
        Review_Date = CURRENT_DATE(),
        Remarks = CONCAT(
            COALESCE(Remarks, ''),
            CASE
                WHEN Remarks IS NULL OR Remarks = '' THEN ''
                ELSE ' | '
            END,
            'Reviewed and marked Compliant'
        )
    WHERE Compliance_Record_ID = p_compliance_record_id;

    COMMIT;

    SET p_result = 'Compliance record marked Compliant';

END$$

DELIMITER ;


SET @result = '';

CALL sp_mark_compliance_compliant(1, @result);

SELECT Compliance_Record_ID, Status, Submission_Date
FROM ComplianceRecord;

SET @result = '';

CALL sp_mark_compliance_compliant(2, @result);

SELECT @result AS Compliance_Result;

SHOW CREATE TABLE ComplianceRecord;

SELECT CONSTRAINT_NAME, CHECK_CLAUSE
FROM information_schema.CHECK_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = DATABASE()
AND CONSTRAINT_NAME = 'chk_compliance_review_date';

SELECT Compliance_Record_ID, Status, Submission_Date, Review_Date
FROM ComplianceRecord
WHERE Compliance_Record_ID = 2;



DELIMITER $$

DROP PROCEDURE IF EXISTS sp_mark_compliance_compliant$$

CREATE PROCEDURE sp_mark_compliance_compliant(
    IN p_compliance_record_id INT,
    OUT p_result VARCHAR(200)
)
BEGIN
    DECLARE v_status VARCHAR(30) DEFAULT NULL;
    DECLARE v_submission_date DATE DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_result = 'Compliance review failed; transaction rolled back';
        RESIGNAL;
    END;

    START TRANSACTION;

    BEGIN
        DECLARE CONTINUE HANDLER FOR NOT FOUND
            SET v_status = NULL;

        SELECT Status, Submission_Date
        INTO v_status, v_submission_date
        FROM ComplianceRecord
        WHERE Compliance_Record_ID = p_compliance_record_id
        FOR UPDATE;
    END;

    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Compliance record does not exist';
    END IF;

    IF v_submission_date IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Submission date is required before approval';
    END IF;

    IF v_submission_date > CURRENT_DATE() THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Future submission date cannot be approved';
    END IF;

    IF v_status NOT IN ('Submitted', 'Under Review') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only Submitted or Under Review records can be approved';
    END IF;

    UPDATE ComplianceRecord
    SET Status = 'Compliant',
        Review_Date = CURRENT_DATE(),
        Remarks = CONCAT(
            COALESCE(Remarks, ''),
            CASE
                WHEN Remarks IS NULL OR Remarks = '' THEN ''
                ELSE ' | '
            END,
            'Reviewed and marked Compliant'
        )
    WHERE Compliance_Record_ID = p_compliance_record_id;

    COMMIT;

    SET p_result = 'Compliance record marked Compliant';

END$$

DELIMITER ;

SELECT Compliance_Record_ID
FROM ComplianceRecord
WHERE Status IN ('Submitted', 'Under Review')
AND Submission_Date IS NOT NULL
AND Submission_Date <= CURRENT_DATE();

SET @result = '';

CALL sp_mark_compliance_compliant(3, @result);

SELECT @result AS Compliance_Result;

SELECT Compliance_Record_ID, Status, Submission_Date, Review_Date, Remarks
FROM ComplianceRecord
WHERE Compliance_Record_ID = 3;



DELIMITER $$

DROP FUNCTION IF EXISTS fn_open_observation_count$$

CREATE FUNCTION fn_open_observation_count(
    p_mine_id INT
)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_mine_count INT DEFAULT 0;
    DECLARE v_observation_count INT DEFAULT 0;

    SELECT COUNT(*)
    INTO v_mine_count
    FROM Mine
    WHERE Mine_ID = p_mine_id;

    IF v_mine_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Mine does not exist';
    END IF;

    SELECT COUNT(*)
    INTO v_observation_count
    FROM Observation AS o
    INNER JOIN Inspection AS i
        ON i.Inspection_ID = o.Inspection_ID
    WHERE i.Mine_ID = p_mine_id
      AND o.Status IN ('Open', 'Under Review');

    RETURN v_observation_count;

END$$

DELIMITER ;



DELIMITER $$

DROP FUNCTION IF EXISTS fn_mine_compliance_percentage$$

CREATE FUNCTION fn_mine_compliance_percentage(
    p_mine_id INT
)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
    DECLARE v_mine_count INT DEFAULT 0;
    DECLARE v_total_records INT DEFAULT 0;
    DECLARE v_compliant_records INT DEFAULT 0;

    SELECT COUNT(*)
    INTO v_mine_count
    FROM Mine
    WHERE Mine_ID = p_mine_id;

    IF v_mine_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Mine does not exist';
    END IF;

    SELECT COUNT(*),
           COALESCE(
               SUM(CASE
                   WHEN Status = 'Compliant' THEN 1
                   ELSE 0
               END), 0
           )
    INTO v_total_records, v_compliant_records
    FROM ComplianceRecord
    WHERE Mine_ID = p_mine_id;

    IF v_total_records = 0 THEN
        RETURN 0.00;
    END IF;

    RETURN ROUND(
        (v_compliant_records / v_total_records) * 100, 2
    );

END$$

DELIMITER ;

SELECT Mine_ID FROM Mine;

SELECT fn_mine_compliance_percentage(1)
AS Compliance_Percentage;



DELIMITER $$

DROP TRIGGER IF EXISTS trg_validate_compliance_record_bi$$

CREATE TRIGGER trg_validate_compliance_record_bi
BEFORE INSERT ON ComplianceRecord
FOR EACH ROW
BEGIN
    DECLARE v_requirement_status VARCHAR(20);

    SET v_requirement_status = NULL;

    SELECT Status
    INTO v_requirement_status
    FROM ComplianceRequirement
    WHERE Requirement_ID = NEW.Requirement_ID;

    IF v_requirement_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Compliance requirement does not exist';
    END IF;

    IF v_requirement_status <> 'Active' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Inactive requirement cannot create a new compliance record';
    END IF;

    IF NEW.Submission_Date IS NOT NULL
       AND NEW.Due_Date IS NOT NULL
       AND NEW.Submission_Date < NEW.Due_Date THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Submission date cannot be earlier than due date';
    END IF;

    IF NEW.Review_Date IS NOT NULL
       AND NEW.Submission_Date IS NOT NULL
       AND NEW.Review_Date < NEW.Submission_Date THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Review date cannot be earlier than submission date';
    END IF;

    IF NEW.Status = 'Compliant'
       AND (NEW.Submission_Date IS NULL OR NEW.Review_Date IS NULL) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Compliant status requires submission and review dates';
    END IF;
END$$

DELIMITER ;

SHOW TRIGGERS LIKE 'ComplianceRecord';


DELIMITER $$

CREATE TRIGGER trg_validate_corrective_action_bu
BEFORE UPDATE ON CorrectiveAction
FOR EACH ROW
BEGIN
    DECLARE v_contractor_status VARCHAR(20) DEFAULT NULL;

    IF NEW.Due_Date < NEW.Assigned_Date THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Due date cannot be earlier than assigned date';
    END IF;

    IF NEW.Completion_Date IS NOT NULL
       AND NEW.Completion_Date < NEW.Assigned_Date THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Completion date cannot be earlier than assigned date';
    END IF;

    IF NEW.Verified_Date IS NOT NULL
       AND NEW.Verified_Date < NEW.Assigned_Date THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Verified date cannot be earlier than assigned date';
    END IF;

    IF NEW.Status = 'Closed'
       AND (NEW.Completion_Date IS NULL OR NEW.Verified_Date IS NULL) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Action cannot be Closed before completion and verification';
    END IF;

    IF NEW.Contractor_ID IS NOT NULL
       AND NOT (NEW.Contractor_ID <=> OLD.Contractor_ID) THEN

        SELECT Status
        INTO v_contractor_status
        FROM Contractor
        WHERE Contractor_ID = NEW.Contractor_ID;

        IF v_contractor_status IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Selected contractor does not exist or has no status';
        ELSEIF v_contractor_status <> 'Active' THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Only Active contractors can be assigned';
        END IF;

    END IF;
END$$

DELIMITER ;


SELECT *
FROM CorrectiveAction
LIMIT 5;


SELECT Action_ID, Assigned_Date, Due_Date,
       Completion_Date, Verified_Date,
       Status, Contractor_ID
FROM CorrectiveAction
WHERE Action_ID = 1;

UPDATE CorrectiveAction
SET Due_Date = DATE_ADD(Assigned_Date, INTERVAL 10 DAY)
WHERE Action_ID = 1;

SELECT Action_ID, Assigned_Date, Due_Date,
       Completion_Date, Verified_Date,
       Status, Contractor_ID
FROM CorrectiveAction
WHERE Action_ID = 1;

UPDATE CorrectiveAction
SET Status = 'Closed',
    Completion_Date = NULL,
    Verified_Date = NULL
WHERE Action_ID = 1;