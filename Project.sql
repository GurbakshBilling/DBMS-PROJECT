-- ============================================================
-- MEDICAL HEALTH PORTAL MANAGEMENT SYSTEM
-- Combined MySQL Workbench script for DBMS Project Phases I-IV
-- Course: 24CSE0209
--
-- Run on a fresh MySQL 8.0 database in this order:
-- 1) Phase II schema
-- 2) Phase III sample data
-- 3) Phase III DDL/DML/DQL practice
-- 4) Phase IV stored programs	
--
-- IMPORTANT:
-- - This script follows the uploaded project documents and CHO topics.
-- - The Phase III PDF omitted INSERT statements for Doctor even though
--   Appointment refers to Doctor_ID 201 and 202. They are supplied below.
-- - Phase IV's PDF says Lab_Report_ID 701 in two examples, but 701 is
--   Prescription_Item_ID in Phase III. The actual Lab_Report_ID is 801.
--   Therefore the executable examples below correctly use 801.
-- ============================================================


-- ============================================================
-- PHASE II: DATABASE AND TABLE CREATION (DDL)
-- ============================================================

CREATE DATABASE IF NOT EXISTS MedicalHealthPortal;
USE MedicalHealthPortal;

CREATE TABLE IF NOT EXISTS Department (
    Department_ID INT PRIMARY KEY,
    Department_Name VARCHAR(100) NOT NULL UNIQUE,
    Description VARCHAR(300),
    Location VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS Patient (
    Patient_ID INT PRIMARY KEY,
    First_Name VARCHAR(50) NOT NULL,
    Last_Name VARCHAR(50) NOT NULL,
    Date_of_Birth DATE NOT NULL,
    Gender VARCHAR(10),
    Phone VARCHAR(15) NOT NULL,
    Email VARCHAR(120) UNIQUE,
    Address VARCHAR(250),
    Blood_Group VARCHAR(5),
    Registration_Date DATE NOT NULL
);

CREATE TABLE IF NOT EXISTS Doctor (
    Doctor_ID INT PRIMARY KEY,
    First_Name VARCHAR(50) NOT NULL,
    Last_Name VARCHAR(50) NOT NULL,
    Qualification VARCHAR(100),
    Specialisation VARCHAR(100),
    Phone VARCHAR(15) UNIQUE,
    Email VARCHAR(120) UNIQUE,
    Experience INT CHECK (Experience >= 0),
    Consultation_Fee DECIMAL(10,2) CHECK (Consultation_Fee >= 0),
    Availability_Status VARCHAR(10) NOT NULL
        CHECK (Availability_Status IN ('Active','Inactive')),
    Department_ID INT NOT NULL,
    FOREIGN KEY (Department_ID) REFERENCES Department(Department_ID)
);

CREATE TABLE IF NOT EXISTS Appointment (
    Appointment_ID INT PRIMARY KEY,
    Patient_ID INT NOT NULL,
    Doctor_ID INT NOT NULL,
    Appointment_Date DATE NOT NULL,
    Appointment_Time TIME NOT NULL,
    Appointment_Type VARCHAR(30),
    Reason_for_Visit VARCHAR(250),
    Appointment_Status VARCHAR(15) NOT NULL
        CHECK (Appointment_Status IN ('Scheduled','Completed','Cancelled','No-Show')),
    Created_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (Doctor_ID, Appointment_Date, Appointment_Time),
    FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID),
    FOREIGN KEY (Doctor_ID) REFERENCES Doctor(Doctor_ID)
);

CREATE TABLE IF NOT EXISTS Medical_Record (
    Medical_Record_ID INT PRIMARY KEY,
    Patient_ID INT NOT NULL UNIQUE,
    Record_Creation_Date DATE NOT NULL,
    Allergies VARCHAR(500),
    Medical_Notes TEXT,
    Previous_Surgeries TEXT,
    Family_History TEXT,
    FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID)
);

CREATE TABLE IF NOT EXISTS Diagnosis (
    Diagnosis_ID INT PRIMARY KEY,
    Medical_Record_ID INT NOT NULL,
    Diagnosis_Name VARCHAR(150) NOT NULL,
    Diagnosis_Date DATE NOT NULL,
    Description VARCHAR(500),
    Severity VARCHAR(30),
    Diagnosis_Status VARCHAR(20) NOT NULL
        CHECK (Diagnosis_Status IN ('Active','Resolved','Under Treatment')),
    FOREIGN KEY (Medical_Record_ID) REFERENCES Medical_Record(Medical_Record_ID)
);

CREATE TABLE IF NOT EXISTS Prescription (
    Prescription_ID INT PRIMARY KEY,
    Appointment_ID INT NOT NULL UNIQUE,
    Doctor_ID INT NOT NULL,
    Prescription_Date DATE NOT NULL,
    Instructions VARCHAR(500),
    Valid_Until DATE,
    Prescription_Status VARCHAR(15) NOT NULL
        CHECK (Prescription_Status IN ('Active','Completed','Cancelled')),
    FOREIGN KEY (Appointment_ID) REFERENCES Appointment(Appointment_ID),
    FOREIGN KEY (Doctor_ID) REFERENCES Doctor(Doctor_ID),
    CHECK (Valid_Until IS NULL OR Valid_Until >= Prescription_Date)
);

CREATE TABLE IF NOT EXISTS Medication (
    Medication_ID INT PRIMARY KEY,
    Medication_Name VARCHAR(120) NOT NULL,
    Generic_Name VARCHAR(120),
    Manufacturer VARCHAR(100),
    Dosage_Form VARCHAR(50),
    Strength VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS Prescription_Item (
    Prescription_Item_ID INT PRIMARY KEY,
    Prescription_ID INT NOT NULL,
    Medication_ID INT NOT NULL,
    Dosage VARCHAR(60) NOT NULL,
    Frequency VARCHAR(60) NOT NULL,
    Duration INT CHECK (Duration > 0),
    Route VARCHAR(50),
    Instructions VARCHAR(300),
    FOREIGN KEY (Prescription_ID) REFERENCES Prescription(Prescription_ID),
    FOREIGN KEY (Medication_ID) REFERENCES Medication(Medication_ID),
    UNIQUE (Prescription_ID, Medication_ID)
);

CREATE TABLE IF NOT EXISTS Lab_Report (
    Lab_Report_ID INT PRIMARY KEY,
    Patient_ID INT NOT NULL,
    Test_Name VARCHAR(120) NOT NULL,
    Test_Date DATE NOT NULL,
    Result VARCHAR(500),
    Reference_Range VARCHAR(100),
    Report_Status VARCHAR(15) NOT NULL
        CHECK (Report_Status IN ('Pending','Completed','Reviewed')),
    Report_Date DATE,
    FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID),
    CHECK (Report_Date IS NULL OR Report_Date >= Test_Date)
);

CREATE TABLE IF NOT EXISTS Payment (
    Payment_ID INT PRIMARY KEY,
    Appointment_ID INT NOT NULL UNIQUE,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount > 0),
    Payment_Date DATE NOT NULL,
    Payment_Method VARCHAR(30) NOT NULL,
    Payment_Status VARCHAR(15) NOT NULL
        CHECK (Payment_Status IN ('Pending','Paid','Failed','Refunded')),
    Transaction_Reference VARCHAR(100) UNIQUE,
    FOREIGN KEY (Appointment_ID) REFERENCES Appointment(Appointment_ID)
);


-- ============================================================
-- PHASE III: SAMPLE DATA (DML)
-- Insert parent records before child records.
-- ============================================================

INSERT IGNORE INTO Department
(Department_ID, Department_Name, Description, Location)
VALUES
(1, 'Cardiology', 'Heart and cardiovascular care', 'Block A'),
(2, 'Dermatology', 'Skin and hair care', 'Block B'),
(3, 'General Medicine', 'General consultation', 'Block C');

INSERT IGNORE INTO Patient
(Patient_ID, First_Name, Last_Name, Date_of_Birth, Gender, Phone,
 Email, Address, Blood_Group, Registration_Date)
VALUES
(101, 'Aarav', 'Sharma', '2002-04-12', 'Male', '9876501001',
 'aarav@example.com', 'Rajpura', 'B+', '2026-10-01'),
(102, 'Meera', 'Kaur', '2001-08-22', 'Female', '9876501002',
 'meera@example.com', 'Patiala', 'O+', '2026-10-02');

-- These Doctor rows are necessary for the Appointment foreign keys.
INSERT IGNORE INTO Doctor
(Doctor_ID, First_Name, Last_Name, Qualification, Specialisation,
 Phone, Email, Experience, Consultation_Fee, Availability_Status, Department_ID)
VALUES
(201, 'Rahul', 'Verma', 'MBBS, MD', 'Cardiology',
 '9876502001', 'rahul.doctor@example.com', 10, 800.00, 'Active', 1),
(202, 'Simran', 'Gill', 'MBBS, MD', 'Dermatology',
 '9876502002', 'simran.doctor@example.com', 7, 600.00, 'Active', 2);

INSERT IGNORE INTO Appointment
(Appointment_ID, Patient_ID, Doctor_ID, Appointment_Date, Appointment_Time,
 Appointment_Type, Reason_for_Visit, Appointment_Status)
VALUES
(1001, 101, 201, '2026-10-10', '10:00:00', 'In-person',
 'Chest discomfort', 'Completed'),
(1002, 102, 202, '2026-10-11', '11:00:00', 'In-person',
 'Skin irritation', 'Completed');

INSERT IGNORE INTO Medical_Record
(Medical_Record_ID, Patient_ID, Record_Creation_Date, Allergies,
 Medical_Notes, Previous_Surgeries, Family_History)
VALUES
(401, 101, '2026-10-01', 'None reported', 'Routine monitoring',
 'None', 'Hypertension'),
(402, 102, '2026-10-02', 'Dust', 'Seasonal skin sensitivity',
 'None', 'None reported');

INSERT IGNORE INTO Diagnosis
(Diagnosis_ID, Medical_Record_ID, Diagnosis_Name, Diagnosis_Date,
 Description, Severity, Diagnosis_Status)
VALUES
(501, 401, 'Mild hypertension', '2026-10-10',
 'Blood pressure above normal', 'Mild', 'Under Treatment');

INSERT IGNORE INTO Prescription
(Prescription_ID, Appointment_ID, Doctor_ID, Prescription_Date,
 Instructions, Valid_Until, Prescription_Status)
VALUES
(601, 1001, 201, '2026-10-10', 'Monitor blood pressure',
 '2026-10-30', 'Active');

INSERT IGNORE INTO Medication
(Medication_ID, Medication_Name, Generic_Name, Manufacturer, Dosage_Form, Strength)
VALUES
(301, 'CardioSafe', 'Atenolol', 'HealthLabs', 'Tablet', '25 mg');

INSERT IGNORE INTO Prescription_Item
(Prescription_Item_ID, Prescription_ID, Medication_ID, Dosage,
 Frequency, Duration, Route, Instructions)
VALUES
(701, 601, 301, '1 tablet', 'Once daily', 20, 'Oral', 'After breakfast');

INSERT IGNORE INTO Lab_Report
(Lab_Report_ID, Patient_ID, Test_Name, Test_Date, Result,
 Reference_Range, Report_Status, Report_Date)
VALUES
(801, 101, 'Lipid Profile', '2026-10-10',
 'Within expected range', 'Lab reference range',
 'Completed', '2026-10-10');

INSERT IGNORE INTO Payment
(Payment_ID, Appointment_ID, Amount, Payment_Date, Payment_Method,
 Payment_Status, Transaction_Reference)
VALUES
(901, 1001, 800.00, '2026-10-10', 'UPI', 'Paid', 'TXN-1001');


-- ============================================================
-- PHASE III: DDL, DML AND DQL PRACTICE
-- ============================================================

-- ALTER TABLE examples (safe temporary column)
ALTER TABLE Lab_Report ADD COLUMN Remarks VARCHAR(250);
ALTER TABLE Lab_Report MODIFY COLUMN Remarks VARCHAR(300);
ALTER TABLE Lab_Report DROP COLUMN Remarks;

-- TRUNCATE and DROP on a scratch table only
CREATE TABLE IF NOT EXISTS DDL_Practice (
    Practice_ID INT PRIMARY KEY,
    Note_Text VARCHAR(100)
);
INSERT IGNORE INTO DDL_Practice VALUES
(1, 'Temporary row one'),
(2, 'Temporary row two');
TRUNCATE TABLE DDL_Practice;
DROP TABLE DDL_Practice;

-- INSERT, UPDATE and DELETE examples
INSERT IGNORE INTO Patient
(Patient_ID, First_Name, Last_Name, Date_of_Birth, Gender, Phone,
 Email, Address, Blood_Group, Registration_Date)
VALUES
(105, 'Vihaan', 'Arora', '2000-06-15', 'Male', '9876501005',
 'vihaan@example.com', 'Mohali', 'O+', '2026-10-05');

UPDATE Patient
SET Address = 'New Rajpura'
WHERE Patient_ID = 105;

DELETE FROM Patient
WHERE Patient_ID = 105;

-- SELECT, WHERE, ORDER BY, DISTINCT and LIMIT
SELECT * FROM Patient;

SELECT Patient_ID, First_Name, Last_Name
FROM Patient;

SELECT Patient_ID, First_Name, Blood_Group
FROM Patient
WHERE Blood_Group = 'B+';

SELECT Doctor_ID, First_Name, Consultation_Fee
FROM Doctor
ORDER BY Consultation_Fee DESC;

SELECT DISTINCT Appointment_Type
FROM Appointment;

SELECT Appointment_ID, Appointment_Date, Appointment_Status
FROM Appointment
ORDER BY Appointment_Date
LIMIT 3;

-- Relational algebra equivalents:
-- Selection: sigma Appointment_Status='Completed' (Appointment)
SELECT *
FROM Appointment
WHERE Appointment_Status = 'Completed';

-- Projection: pi First_Name, Last_Name (Patient)
SELECT First_Name, Last_Name
FROM Patient;

-- UNION: patient IDs having appointments OR lab reports
SELECT Patient_ID FROM Appointment
UNION
SELECT Patient_ID FROM Lab_Report;

-- Set difference: patients without appointments (MINUS equivalent)
SELECT p.Patient_ID
FROM Patient p
WHERE NOT EXISTS (
    SELECT 1
    FROM Appointment a
    WHERE a.Patient_ID = p.Patient_ID
);

-- Cartesian product (small example)
SELECT d.Doctor_ID, dep.Department_ID
FROM Doctor d
CROSS JOIN Department dep;

-- Join
SELECT a.Appointment_ID, p.First_Name, d.First_Name AS Doctor_Name
FROM Appointment a
JOIN Patient p ON a.Patient_ID = p.Patient_ID
JOIN Doctor d ON a.Doctor_ID = d.Doctor_ID;

-- Aggregate functions, GROUP BY and HAVING
SELECT COUNT(*) AS Total_Patients
FROM Patient;

SELECT AVG(Consultation_Fee) AS Average_Fee
FROM Doctor;

SELECT MIN(Consultation_Fee) AS Minimum_Fee,
       MAX(Consultation_Fee) AS Maximum_Fee
FROM Doctor;

SELECT Payment_Status, SUM(Amount) AS Total_Amount
FROM Payment
GROUP BY Payment_Status;

SELECT dep.Department_Name, COUNT(*) AS Doctor_Count
FROM Department dep
JOIN Doctor d ON dep.Department_ID = d.Department_ID
GROUP BY dep.Department_ID, dep.Department_Name
HAVING COUNT(*) > 1;

-- INNER JOIN
SELECT a.Appointment_ID,
       p.First_Name AS Patient,
       d.First_Name AS Doctor,
       a.Appointment_Date
FROM Appointment a
INNER JOIN Patient p ON a.Patient_ID = p.Patient_ID
INNER JOIN Doctor d ON a.Doctor_ID = d.Doctor_ID;

-- LEFT JOIN: all patients, even without appointments
SELECT p.Patient_ID, p.First_Name, a.Appointment_ID
FROM Patient p
LEFT JOIN Appointment a ON p.Patient_ID = a.Patient_ID;

-- RIGHT JOIN
SELECT p.Patient_ID, p.First_Name, a.Appointment_ID
FROM Patient p
RIGHT JOIN Appointment a ON p.Patient_ID = a.Patient_ID;

-- FULL OUTER JOIN equivalent in MySQL using LEFT + RIGHT and UNION
SELECT p.Patient_ID, p.First_Name, a.Appointment_ID
FROM Patient p
LEFT JOIN Appointment a ON p.Patient_ID = a.Patient_ID
UNION
SELECT p.Patient_ID, p.First_Name, a.Appointment_ID
FROM Patient p
RIGHT JOIN Appointment a ON p.Patient_ID = a.Patient_ID;

-- Subquery: doctors charging above average fee
SELECT Doctor_ID, First_Name, Consultation_Fee
FROM Doctor
WHERE Consultation_Fee > (
    SELECT AVG(Consultation_Fee)
    FROM Doctor
);

-- IN subquery: patients with at least one lab report
SELECT Patient_ID, First_Name
FROM Patient
WHERE Patient_ID IN (
    SELECT Patient_ID
    FROM Lab_Report
);

-- Correlated subquery: patients with at least one appointment
SELECT p.Patient_ID, p.First_Name
FROM Patient p
WHERE EXISTS (
    SELECT 1
    FROM Appointment a
    WHERE a.Patient_ID = p.Patient_ID
);

-- INTERSECT equivalent using INNER JOIN (portable MySQL)
SELECT DISTINCT a.Patient_ID
FROM Appointment a
INNER JOIN Lab_Report lr ON a.Patient_ID = lr.Patient_ID;

-- MINUS equivalent using NOT EXISTS
SELECT DISTINCT a.Patient_ID
FROM Appointment a
WHERE NOT EXISTS (
    SELECT 1
    FROM Lab_Report lr
    WHERE lr.Patient_ID = a.Patient_ID
);

-- VIEW
CREATE OR REPLACE VIEW Appointment_Details AS
SELECT a.Appointment_ID,
       a.Appointment_Date,
       a.Appointment_Time,
       p.Patient_ID,
       p.First_Name AS Patient_Name,
       d.First_Name AS Doctor_Name,
       dep.Department_Name
FROM Appointment a
JOIN Patient p ON a.Patient_ID = p.Patient_ID
JOIN Doctor d ON a.Doctor_ID = d.Doctor_ID
JOIN Department dep ON d.Department_ID = dep.Department_ID;

SELECT * FROM Appointment_Details;

-- Verify row counts of all eleven project tables
SELECT 'Department' AS Table_Name, COUNT(*) AS Total FROM Department
UNION ALL SELECT 'Patient', COUNT(*) FROM Patient
UNION ALL SELECT 'Doctor', COUNT(*) FROM Doctor
UNION ALL SELECT 'Appointment', COUNT(*) FROM Appointment
UNION ALL SELECT 'Medical_Record', COUNT(*) FROM Medical_Record
UNION ALL SELECT 'Diagnosis', COUNT(*) FROM Diagnosis
UNION ALL SELECT 'Prescription', COUNT(*) FROM Prescription
UNION ALL SELECT 'Medication', COUNT(*) FROM Medication
UNION ALL SELECT 'Prescription_Item', COUNT(*) FROM Prescription_Item
UNION ALL SELECT 'Lab_Report', COUNT(*) FROM Lab_Report
UNION ALL SELECT 'Payment', COUNT(*) FROM Payment;


-- ============================================================
-- PHASE III: OPTIONAL DCL (run only if your MySQL account has
-- permission to create users and grant privileges).
-- Replace the example password before use.
-- ============================================================

-- CREATE USER IF NOT EXISTS 'portal_reader'@'localhost'
-- IDENTIFIED BY 'ChangeThisPassword!';
-- GRANT SELECT ON MedicalHealthPortal.* TO 'portal_reader'@'localhost';
-- GRANT INSERT, UPDATE ON MedicalHealthPortal.Appointment
-- TO 'portal_reader'@'localhost';
-- REVOKE UPDATE ON MedicalHealthPortal.Appointment
-- FROM 'portal_reader'@'localhost';


-- ============================================================
-- PHASE IV: STORED PROGRAMS
-- Two cursors, two procedures, two functions, two triggers.
-- ============================================================

USE MedicalHealthPortal;

-- A1: Cursor procedure - Patient Appointment Report
DROP PROCEDURE IF EXISTS sp_cursor_patient_appointments;

DELIMITER $$

CREATE PROCEDURE sp_cursor_patient_appointments()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_patient_id INT;
    DECLARE v_patient_name VARCHAR(110);
    DECLARE v_appointment_id INT;
    DECLARE v_appointment_date DATE;
    DECLARE v_status VARCHAR(15);

    DECLARE cur_appointments CURSOR FOR
        SELECT p.Patient_ID,
               CONCAT(p.First_Name, ' ', p.Last_Name),
               a.Appointment_ID,
               a.Appointment_Date,
               a.Appointment_Status
        FROM Patient p
        JOIN Appointment a ON p.Patient_ID = a.Patient_ID
        ORDER BY p.Patient_ID, a.Appointment_Date;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_patient_appointments;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_patient_appointments;
    CREATE TEMPORARY TABLE tmp_patient_appointments (
        Patient_ID INT,
        Patient_Name VARCHAR(110),
        Appointment_ID INT,
        Appointment_Date DATE,
        Appointment_Status VARCHAR(15)
    );

    OPEN cur_appointments;

    appointment_loop: LOOP
        FETCH cur_appointments
        INTO v_patient_id, v_patient_name, v_appointment_id,
             v_appointment_date, v_status;

        IF v_done = 1 THEN
            LEAVE appointment_loop;
        END IF;

        INSERT INTO tmp_patient_appointments
        VALUES (v_patient_id, v_patient_name, v_appointment_id,
                v_appointment_date, v_status);
    END LOOP;

    CLOSE cur_appointments;

    SELECT * FROM tmp_patient_appointments
    ORDER BY Patient_ID, Appointment_Date;
END$$


-- A2: Cursor procedure - Patient Payment Totals
DROP PROCEDURE IF EXISTS sp_cursor_patient_payment_totals$$

CREATE PROCEDURE sp_cursor_patient_payment_totals()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_patient_id INT;
    DECLARE v_patient_name VARCHAR(110);
    DECLARE v_total DECIMAL(10,2);

    DECLARE cur_patients CURSOR FOR
        SELECT Patient_ID, CONCAT(First_Name, ' ', Last_Name)
        FROM Patient
        ORDER BY Patient_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_patient_payment_totals;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_patient_payment_totals;
    CREATE TEMPORARY TABLE tmp_patient_payment_totals (
        Patient_ID INT,
        Patient_Name VARCHAR(110),
        Total_Paid DECIMAL(10,2)
    );

    OPEN cur_patients;

    patient_loop: LOOP
        FETCH cur_patients INTO v_patient_id, v_patient_name;

        IF v_done = 1 THEN
            LEAVE patient_loop;
        END IF;

        SELECT IFNULL(SUM(pay.Amount), 0.00)
        INTO v_total
        FROM Payment pay
        JOIN Appointment a ON pay.Appointment_ID = a.Appointment_ID
        WHERE a.Patient_ID = v_patient_id
          AND pay.Payment_Status = 'Paid';

        INSERT INTO tmp_patient_payment_totals
        VALUES (v_patient_id, v_patient_name, v_total);
    END LOOP;

    CLOSE cur_patients;

    SELECT * FROM tmp_patient_payment_totals
    ORDER BY Patient_ID;
END$$

DELIMITER ;


-- B1: Stored procedure - Book an Appointment
DROP PROCEDURE IF EXISTS sp_book_appointment;

DELIMITER $$

CREATE PROCEDURE sp_book_appointment(
    IN p_appointment_id INT,
    IN p_patient_id INT,
    IN p_doctor_id INT,
    IN p_date DATE,
    IN p_time TIME,
    IN p_type VARCHAR(30),
    IN p_reason VARCHAR(250),
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_count INT DEFAULT 0;
    DECLARE v_doctor_status VARCHAR(10);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET p_message = 'Appointment booking failed';
        RESIGNAL;
    END;

    SELECT COUNT(*) INTO v_count
    FROM Patient
    WHERE Patient_ID = p_patient_id;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Patient does not exist';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM Doctor
    WHERE Doctor_ID = p_doctor_id;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Doctor does not exist';
    END IF;

    SELECT Availability_Status INTO v_doctor_status
    FROM Doctor
    WHERE Doctor_ID = p_doctor_id;

    IF v_doctor_status <> 'Active' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Doctor is not active';
    END IF;

    IF p_date < CURDATE() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Appointment date cannot be in the past';
    END IF;

    INSERT INTO Appointment
    (Appointment_ID, Patient_ID, Doctor_ID, Appointment_Date,
     Appointment_Time, Appointment_Type, Reason_for_Visit,
     Appointment_Status)
    VALUES
    (p_appointment_id, p_patient_id, p_doctor_id, p_date,
     p_time, p_type, p_reason, 'Scheduled');

    SET p_message = 'Appointment booked successfully';
END$$

DELIMITER ;


-- B2: Stored procedure - Update Laboratory Report Status
DROP PROCEDURE IF EXISTS sp_update_lab_report_status;

DELIMITER $$

CREATE PROCEDURE sp_update_lab_report_status(
    IN p_report_id INT,
    IN p_status VARCHAR(15),
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET p_message = 'Laboratory report update failed';
        RESIGNAL;
    END;

    IF p_status NOT IN ('Pending', 'Completed', 'Reviewed') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid laboratory report status';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM Lab_Report
    WHERE Lab_Report_ID = p_report_id;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Laboratory report does not exist';
    END IF;

    UPDATE Lab_Report
    SET Report_Status = p_status,
        Report_Date = CASE
            WHEN p_status IN ('Completed', 'Reviewed')
                 THEN COALESCE(Report_Date, CURDATE())
            ELSE Report_Date
        END
    WHERE Lab_Report_ID = p_report_id;

    SET p_message = 'Laboratory report status updated successfully';
END$$

DELIMITER ;


-- C1: Function - Patient Total Paid
DROP FUNCTION IF EXISTS fn_patient_total_paid;

DELIMITER $$

CREATE FUNCTION fn_patient_total_paid(p_patient_id INT)
RETURNS DECIMAL(10,2)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(10,2) DEFAULT 0.00;

    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
        SET v_total = NULL;

    IF p_patient_id IS NULL OR p_patient_id <= 0 THEN
        RETURN NULL;
    END IF;

    SELECT IFNULL(SUM(pay.Amount), 0.00)
    INTO v_total
    FROM Payment pay
    JOIN Appointment a ON pay.Appointment_ID = a.Appointment_ID
    WHERE a.Patient_ID = p_patient_id
      AND pay.Payment_Status = 'Paid';

    RETURN v_total;
END$$

DELIMITER ;


-- C2: Function - Prescription Medicine Count
DROP FUNCTION IF EXISTS fn_prescription_medicine_count;

DELIMITER $$

CREATE FUNCTION fn_prescription_medicine_count(p_prescription_id INT)
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_count INT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
        SET v_count = NULL;

    IF p_prescription_id IS NULL OR p_prescription_id <= 0 THEN
        RETURN NULL;
    END IF;

    SELECT COUNT(*)
    INTO v_count
    FROM Prescription_Item
    WHERE Prescription_ID = p_prescription_id;

    RETURN v_count;
END$$

DELIMITER ;


-- D2 support table: audit history for laboratory report status changes
CREATE TABLE IF NOT EXISTS Lab_Report_Status_Audit (
    Audit_ID INT PRIMARY KEY AUTO_INCREMENT,
    Lab_Report_ID INT NOT NULL,
    Old_Status VARCHAR(15),
    New_Status VARCHAR(15),
    Changed_At DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);


-- D1: Trigger - Validate Appointment Before Insert
DROP TRIGGER IF EXISTS trg_validate_appointment;

DELIMITER $$

CREATE TRIGGER trg_validate_appointment
BEFORE INSERT ON Appointment
FOR EACH ROW
BEGIN
    DECLARE v_doctor_status VARCHAR(10);

    IF NEW.Appointment_Date < CURDATE() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Appointment date cannot be in the past';
    END IF;

    SELECT MAX(Availability_Status)
    INTO v_doctor_status
    FROM Doctor
    WHERE Doctor_ID = NEW.Doctor_ID;

    IF v_doctor_status IS NULL OR v_doctor_status <> 'Active' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Doctor does not exist or is not active';
    END IF;
END$$

DELIMITER ;


-- D2: Trigger - Audit Lab Report Status Changes
DROP TRIGGER IF EXISTS trg_audit_lab_report_status;

DELIMITER $$

CREATE TRIGGER trg_audit_lab_report_status
AFTER UPDATE ON Lab_Report
FOR EACH ROW
BEGIN
    IF NOT (OLD.Report_Status <=> NEW.Report_Status) THEN
        INSERT INTO Lab_Report_Status_Audit
        (Lab_Report_ID, Old_Status, New_Status)
        VALUES
        (NEW.Lab_Report_ID, OLD.Report_Status, NEW.Report_Status);
    END IF;
END$$

DELIMITER ;


-- ============================================================
-- PHASE IV: EXECUTION / TEST COMMANDS
-- ============================================================

-- Cursor 1
CALL sp_cursor_patient_appointments();

-- Cursor 2
CALL sp_cursor_patient_payment_totals();

-- Stored procedure 1: future date and unused Appointment_ID
CALL sp_book_appointment(
    1099, 101, 201,
    DATE_ADD(CURDATE(), INTERVAL 7 DAY),
    '10:30:00',
    'In-person',
    'Routine consultation',
    @msg
);
SELECT @msg;
SELECT * FROM Appointment WHERE Appointment_ID = 1099;

-- Stored procedure 2:
-- NOTE: 801 is the Lab_Report_ID in Phase III sample data.
CALL sp_update_lab_report_status(801, 'Reviewed', @msg);
SELECT @msg;
SELECT * FROM Lab_Report WHERE Lab_Report_ID = 801;

-- Function 1
SELECT fn_patient_total_paid(101) AS Total_Paid;

-- Function 2
SELECT fn_prescription_medicine_count(601) AS Medicine_Count;

-- Trigger 2 audit result
SELECT *
FROM Lab_Report_Status_Audit
WHERE Lab_Report_ID = 801;

-- Trigger 1 invalid test examples (uncomment and run separately).
-- This should fail because the appointment date is in the past:
-- INSERT INTO Appointment
-- (Appointment_ID, Patient_ID, Doctor_ID, Appointment_Date,
--  Appointment_Time, Appointment_Type, Reason_for_Visit, Appointment_Status)
-- VALUES
-- (1200, 101, 201, '2020-01-01', '09:00:00',
--  'In-person', 'Invalid past date test', 'Scheduled');

-- This should fail if Doctor 202 is first changed to Inactive:
-- UPDATE Doctor SET Availability_Status = 'Inactive'
-- WHERE Doctor_ID = 202;
-- INSERT INTO Appointment
-- (Appointment_ID, Patient_ID, Doctor_ID, Appointment_Date,
--  Appointment_Time, Appointment_Type, Reason_for_Visit, Appointment_Status)
-- VALUES
-- (1201, 102, 202, DATE_ADD(CURDATE(), INTERVAL 8 DAY), '12:00:00',
--  'In-person', 'Inactive doctor test', 'Scheduled');
-- Restore doctor status afterwards:
-- UPDATE Doctor SET Availability_Status = 'Active'
-- WHERE Doctor_ID = 202;

-- Final verification
SELECT * FROM Appointment_Details;
SELECT * FROM Lab_Report_Status_Audit;




USE MedicalHealthPortal;

SHOW TABLES;

SELECT * FROM Patient;

SELECT * FROM Doctor;

SELECT * FROM Appointment;

SHOW PROCEDURE STATUS
WHERE Db = 'MedicalHealthPortal';

SHOW FUNCTION STATUS
WHERE Db = 'MedicalHealthPortal';

SHOW TRIGGERS;