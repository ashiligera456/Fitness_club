-- FITNESS CLUB MEMBERSHIP, TRAINING AND SESSION MANAGEMENT SYSTEM
-- Consolidated MySQL 8.0 script based on the submitted Phase 2/3 schema and Phase 4 programs.
-- Run in MySQL Workbench. Execute in order. Back up existing tables before using DROP statements.

CREATE DATABASE IF NOT EXISTS FitnessClubDB;
USE FitnessClubDB;

-- OPTIONAL RESET (uncomment only if you want to delete existing project tables)
-- SET FOREIGN_KEY_CHECKS=0;
-- DROP TABLE IF EXISTS Attendance_Record, Session_Booking, Payment, Fitness_Session,
--   Facility, Fitness_Program, Trainer_Specialization, Membership, Membership_Plan,
--   Member, Trainer, Gym_Branch;
-- SET FOREIGN_KEY_CHECKS=1;

-- PHASE 3: TABLE CREATION
CREATE TABLE Member (
  Member_ID INT PRIMARY KEY,
  First_Name VARCHAR(50) NOT NULL,
  Last_Name VARCHAR(50) NOT NULL,
  Date_of_Birth DATE,
  Gender VARCHAR(20),
  Email VARCHAR(254) NOT NULL UNIQUE,
  Phone VARCHAR(20) NOT NULL,
  Registration_Date DATE NOT NULL,
  House_No VARCHAR(20), Street VARCHAR(100), City VARCHAR(60),
  State VARCHAR(60), PIN_Code VARCHAR(10)
);

CREATE TABLE Membership_Plan (
  Plan_ID INT PRIMARY KEY,
  Plan_Name VARCHAR(80) NOT NULL UNIQUE,
  Duration_Months SMALLINT NOT NULL CHECK (Duration_Months > 0),
  Plan_Fee DECIMAL(10,2) NOT NULL CHECK (Plan_Fee > 0),
  Description VARCHAR(500),
  Access_Type VARCHAR(20) NOT NULL
    CHECK (Access_Type IN ('Regular','Premium','Full Access'))
);

CREATE TABLE Trainer (
  Trainer_ID INT PRIMARY KEY,
  Trainer_Name VARCHAR(100) NOT NULL,
  Phone VARCHAR(20) NOT NULL,
  Email VARCHAR(254) NOT NULL UNIQUE,
  Hire_Date DATE NOT NULL,
  Employment_Status VARCHAR(20) NOT NULL
    CHECK (Employment_Status IN ('Active','On_Leave','Inactive'))
);

CREATE TABLE Gym_Branch (
  Branch_ID INT PRIMARY KEY,
  Branch_Name VARCHAR(100) NOT NULL,
  Phone VARCHAR(20) NOT NULL,
  Email VARCHAR(254),
  Building VARCHAR(50),
  Street VARCHAR(100) NOT NULL,
  City VARCHAR(60) NOT NULL,
  State VARCHAR(60) NOT NULL,
  PIN_Code VARCHAR(10) NOT NULL,
  Opening_Time TIME NOT NULL,
  Closing_Time TIME NOT NULL,
  CHECK (Closing_Time > Opening_Time),
  UNIQUE (Branch_Name, Building, Street, City, State, PIN_Code)
);

CREATE TABLE Membership (
  Membership_ID INT PRIMARY KEY,
  Member_ID INT NOT NULL,
  Plan_ID INT NOT NULL,
  Start_Date DATE NOT NULL,
  End_Date DATE NOT NULL,
  Membership_Status VARCHAR(20) NOT NULL
    CHECK (Membership_Status IN ('Active','Expired','Suspended','Cancelled')),
  Activation_Date DATE,
  CHECK (End_Date > Start_Date),
  CHECK (Activation_Date IS NULL OR Activation_Date >= Start_Date),
  FOREIGN KEY (Member_ID) REFERENCES Member(Member_ID),
  FOREIGN KEY (Plan_ID) REFERENCES Membership_Plan(Plan_ID)
);

CREATE TABLE Trainer_Specialization (
  Trainer_ID INT NOT NULL,
  Specialization VARCHAR(80) NOT NULL,
  PRIMARY KEY (Trainer_ID, Specialization),
  FOREIGN KEY (Trainer_ID) REFERENCES Trainer(Trainer_ID)
);

CREATE TABLE Fitness_Program (
  Program_ID INT PRIMARY KEY,
  Program_Name VARCHAR(100) NOT NULL,
  Goal VARCHAR(250),
  Difficulty_Level VARCHAR(20) NOT NULL
    CHECK (Difficulty_Level IN ('Beginner','Intermediate','Advanced')),
  Start_Date DATE NOT NULL,
  End_Date DATE NOT NULL,
  Program_Status VARCHAR(20) NOT NULL
    CHECK (Program_Status IN ('Active','Completed','Discontinued')),
  Member_ID INT NOT NULL,
  Trainer_ID INT NOT NULL,
  CHECK (End_Date >= Start_Date),
  FOREIGN KEY (Member_ID) REFERENCES Member(Member_ID),
  FOREIGN KEY (Trainer_ID) REFERENCES Trainer(Trainer_ID)
);

CREATE TABLE Facility (
  Facility_ID INT PRIMARY KEY,
  Facility_Name VARCHAR(100) NOT NULL,
  Facility_Type VARCHAR(60) NOT NULL,
  Capacity INT NOT NULL CHECK (Capacity > 0),
  Facility_Status VARCHAR(25) NOT NULL
    CHECK (Facility_Status IN ('Available','Under_Maintenance','Closed')),
  Branch_ID INT NOT NULL,
  FOREIGN KEY (Branch_ID) REFERENCES Gym_Branch(Branch_ID)
);

CREATE TABLE Fitness_Session (
  Session_ID INT PRIMARY KEY,
  Session_Name VARCHAR(100) NOT NULL,
  Session_Date DATE NOT NULL,
  Start_Time TIME NOT NULL,
  End_Time TIME NOT NULL,
  Capacity INT NOT NULL CHECK (Capacity > 0),
  Session_Status VARCHAR(20) NOT NULL
    CHECK (Session_Status IN ('Scheduled','Completed','Cancelled')),
  Trainer_ID INT NOT NULL,
  Branch_ID INT NOT NULL,
  Facility_ID INT NOT NULL,
  CHECK (End_Time > Start_Time),
  FOREIGN KEY (Trainer_ID) REFERENCES Trainer(Trainer_ID),
  FOREIGN KEY (Branch_ID) REFERENCES Gym_Branch(Branch_ID),
  FOREIGN KEY (Facility_ID) REFERENCES Facility(Facility_ID)
);

CREATE TABLE Session_Booking (
  Booking_ID INT PRIMARY KEY,
  Member_ID INT NOT NULL,
  Session_ID INT NOT NULL,
  Booking_Date DATE NOT NULL,
  Booking_Status VARCHAR(20) NOT NULL
    CHECK (Booking_Status IN ('Booked','Attended','Cancelled','No_Show')),
  Check_In_Time TIME,
  UNIQUE (Member_ID, Session_ID),
  FOREIGN KEY (Member_ID) REFERENCES Member(Member_ID),
  FOREIGN KEY (Session_ID) REFERENCES Fitness_Session(Session_ID)
);

CREATE TABLE Attendance_Record (
  Attendance_ID INT PRIMARY KEY,
  Booking_ID INT NOT NULL UNIQUE,
  Attendance_Status VARCHAR(20) NOT NULL
    CHECK (Attendance_Status IN ('Present','Absent','Late')),
  Recorded_Time TIMESTAMP NOT NULL,
  FOREIGN KEY (Booking_ID) REFERENCES Session_Booking(Booking_ID)
);

CREATE TABLE Payment (
  Payment_ID INT PRIMARY KEY,
  Member_ID INT NOT NULL,
  Membership_ID INT NOT NULL,
  Payment_Date DATE NOT NULL,
  Amount DECIMAL(10,2) NOT NULL CHECK (Amount > 0),
  Payment_Method VARCHAR(20) NOT NULL
    CHECK (Payment_Method IN ('Cash','Card','UPI','Bank_Transfer')),
  Payment_Status VARCHAR(20) NOT NULL
    CHECK (Payment_Status IN ('Pending','Successful','Failed','Refunded')),
  Transaction_Reference VARCHAR(100) UNIQUE,
  FOREIGN KEY (Member_ID) REFERENCES Member(Member_ID),
  FOREIGN KEY (Membership_ID) REFERENCES Membership(Membership_ID)
);

-- PHASE 3: SAMPLE DATA
INSERT INTO Member VALUES
(1,'Aarav','Sharma','2003-04-12','Male','aarav@example.com','9876500001','2026-01-05','12A','Model Town','Ludhiana','Punjab','141002');

INSERT INTO Membership_Plan VALUES
(10,'Premium Monthly',1,1500.00,'Monthly premium gym access','Premium');

INSERT INTO Trainer VALUES
(5,'Rohan Verma','9876500005','rohan@example.com','2024-06-01','Active');

INSERT INTO Gym_Branch VALUES
(20,'Fitness Club Ludhiana','0161-5550100','ludhiana@fitness.example','Main Building','Model Town Road','Ludhiana','Punjab','141002','06:00:00','22:00:00');

INSERT INTO Membership VALUES
(100,1,10,'2026-11-01','2026-12-01','Expired','2026-11-01');

INSERT INTO Trainer_Specialization VALUES
(5,'Strength Training'),(5,'Weight Management');

INSERT INTO Fitness_Program VALUES
(30,'Strength Starter','Build strength','Beginner','2026-11-01','2026-12-01','Active',1,5);

INSERT INTO Facility VALUES
(40,'Studio A','Workout Studio',30,'Available',20);

-- Sample session 60 is historical in the submitted sample; use a future date for booking procedure tests.
INSERT INTO Fitness_Session VALUES
(60,'Yoga Basics','2026-11-15','08:00:00','09:00:00',20,'Scheduled',5,20,40);

INSERT INTO Session_Booking VALUES
(70,1,60,'2026-11-10','Booked',NULL);

INSERT INTO Attendance_Record VALUES
(80,70,'Present','2026-11-15 09:05:00');

INSERT INTO Payment VALUES
(90,1,100,'2026-11-01',1500.00,'UPI','Successful','UPI-TXN-0090');

-- BASIC SELECT / FILTER / SORT
SELECT * FROM Member;
SELECT * FROM Membership_Plan;
SELECT * FROM Membership;
SELECT * FROM Trainer;
SELECT * FROM Trainer_Specialization;
SELECT * FROM Fitness_Program;
SELECT * FROM Gym_Branch;
SELECT * FROM Facility;
SELECT * FROM Fitness_Session;
SELECT * FROM Session_Booking;
SELECT * FROM Attendance_Record;
SELECT * FROM Payment;

SELECT * FROM Member WHERE City='Ludhiana';
SELECT * FROM Membership WHERE Membership_Status='Active';
SELECT * FROM Fitness_Session WHERE Session_Status='Scheduled';
SELECT * FROM Payment WHERE Payment_Status='Successful';
SELECT * FROM Membership_Plan ORDER BY Plan_Fee DESC;

-- AGGREGATE QUERIES
SELECT COUNT(*) AS Total_Members FROM Member;
SELECT COUNT(*) AS Total_Trainers FROM Trainer;
SELECT SUM(Amount) AS Total_Successful_Payments
FROM Payment WHERE Payment_Status='Successful';
SELECT Membership_ID, SUM(Amount) AS Amount_Paid
FROM Payment WHERE Payment_Status='Successful'
GROUP BY Membership_ID;

-- JOIN QUERIES
SELECT m.Member_ID, m.First_Name, m.Last_Name, ms.Membership_ID,
       mp.Plan_Name, ms.Start_Date, ms.End_Date, ms.Membership_Status
FROM Member m
JOIN Membership ms ON ms.Member_ID=m.Member_ID
JOIN Membership_Plan mp ON mp.Plan_ID=ms.Plan_ID;

SELECT sb.Booking_ID, m.First_Name, m.Last_Name, fs.Session_Name,
       fs.Session_Date, t.Trainer_Name, gb.Branch_Name
FROM Session_Booking sb
JOIN Member m ON m.Member_ID=sb.Member_ID
JOIN Fitness_Session fs ON fs.Session_ID=sb.Session_ID
JOIN Trainer t ON t.Trainer_ID=fs.Trainer_ID
JOIN Gym_Branch gb ON gb.Branch_ID=fs.Branch_ID;

SELECT p.Payment_ID, m.First_Name, p.Amount, p.Payment_Date,
       p.Payment_Method, p.Payment_Status, ms.Membership_ID, mp.Plan_Name
FROM Payment p
JOIN Member m ON m.Member_ID=p.Member_ID
JOIN Membership ms ON ms.Membership_ID=p.Membership_ID
JOIN Membership_Plan mp ON mp.Plan_ID=ms.Plan_ID;

SELECT sb.Booking_ID, m.First_Name, fs.Session_Name,
       ar.Attendance_Status, ar.Recorded_Time
FROM Session_Booking sb
JOIN Member m ON m.Member_ID=sb.Member_ID
JOIN Fitness_Session fs ON fs.Session_ID=sb.Session_ID
LEFT JOIN Attendance_Record ar ON ar.Booking_ID=sb.Booking_ID;

-- SUBQUERY / REPORT QUERIES
SELECT * FROM Membership_Plan
WHERE Plan_Fee > (SELECT AVG(Plan_Fee) FROM Membership_Plan);

SELECT m.Member_ID, m.First_Name, m.Last_Name
FROM Member m
WHERE EXISTS (SELECT 1 FROM Membership ms WHERE ms.Member_ID=m.Member_ID);

SELECT fs.Session_ID, fs.Session_Name, fs.Capacity,
       COUNT(sb.Booking_ID) AS Booking_Count
FROM Fitness_Session fs
LEFT JOIN Session_Booking sb
  ON sb.Session_ID=fs.Session_ID AND sb.Booking_Status<>'Cancelled'
GROUP BY fs.Session_ID, fs.Session_Name, fs.Capacity;

-- PHASE 4: CURSORS, PROCEDURES, FUNCTIONS AND TRIGGERS
DELIMITER $$

CREATE PROCEDURE sp_membership_expiry_report()
BEGIN
  DECLARE done INT DEFAULT 0;
  DECLARE v_mid INT;
  DECLARE v_member INT;
  DECLARE v_status VARCHAR(20);
  DECLARE v_end DATE;
  DECLARE v_days INT;
  DECLARE cur CURSOR FOR
    SELECT Membership_ID, Member_ID, Membership_Status, End_Date
    FROM Membership ORDER BY End_Date;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done=1;

  OPEN cur;
  read_loop: LOOP
    FETCH cur INTO v_mid,v_member,v_status,v_end;
    IF done=1 THEN LEAVE read_loop; END IF;
    SET v_days=DATEDIFF(v_end,CURDATE());
    SELECT v_mid AS Membership_ID, v_member AS Member_ID,
           v_status AS Status, v_end AS End_Date,
           v_days AS Days_Remaining;
  END LOOP;
  CLOSE cur;
END$$

CREATE PROCEDURE sp_session_capacity_report()
BEGIN
  DECLARE done INT DEFAULT 0;
  DECLARE v_sid INT;
  DECLARE v_name VARCHAR(100);
  DECLARE v_capacity INT;
  DECLARE v_status VARCHAR(20);
  DECLARE v_booked INT;
  DECLARE v_left INT;
  DECLARE cur CURSOR FOR
    SELECT Session_ID,Session_Name,Capacity,Session_Status
    FROM Fitness_Session ORDER BY Session_Date,Session_ID;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done=1;

  OPEN cur;
  session_loop: LOOP
    FETCH cur INTO v_sid,v_name,v_capacity,v_status;
    IF done=1 THEN LEAVE session_loop; END IF;
    SELECT COUNT(*) INTO v_booked
    FROM Session_Booking
    WHERE Session_ID=v_sid AND Booking_Status<>'Cancelled';
    SET v_left=GREATEST(v_capacity-v_booked,0);
    SELECT v_sid AS Session_ID,v_name AS Session_Name,
           v_status AS Session_Status,v_capacity AS Capacity,
           v_booked AS Booked,v_left AS Seats_Remaining;
  END LOOP;
  CLOSE cur;
END$$

CREATE PROCEDURE sp_record_membership_payment(
  IN p_payment_id INT, IN p_member_id INT,
  IN p_membership_id INT, IN p_amount DECIMAL(10,2),
  IN p_method VARCHAR(20), IN p_reference VARCHAR(100))
BEGIN
  DECLARE v_owner INT DEFAULT NULL;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;
  START TRANSACTION;
  IF p_amount IS NULL OR p_amount<=0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Payment amount must be positive';
  END IF;
  SELECT Member_ID INTO v_owner FROM Membership
  WHERE Membership_ID=p_membership_id;
  IF v_owner IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Membership not found';
  END IF;
  IF v_owner<>p_member_id THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Member does not own this membership';
  END IF;
  INSERT INTO Payment
  (Payment_ID,Member_ID,Membership_ID,Payment_Date,Amount,
   Payment_Method,Payment_Status,Transaction_Reference)
  VALUES
  (p_payment_id,p_member_id,p_membership_id,CURDATE(),p_amount,
   p_method,'Successful',p_reference);
  COMMIT;
END$$

CREATE PROCEDURE sp_book_fitness_session(
  IN p_booking_id INT, IN p_member_id INT, IN p_session_id INT)
BEGIN
  DECLARE v_date DATE DEFAULT NULL;
  DECLARE v_status VARCHAR(20);
  DECLARE v_capacity INT;
  DECLARE v_count INT;
  DECLARE v_exists INT DEFAULT 0;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;
  START TRANSACTION;
  SELECT COUNT(*) INTO v_exists FROM Member WHERE Member_ID=p_member_id;
  IF v_exists=0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Member not found';
  END IF;
  SELECT Session_Date,Session_Status,Capacity
    INTO v_date,v_status,v_capacity
  FROM Fitness_Session WHERE Session_ID=p_session_id FOR UPDATE;
  IF v_date IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Session not found';
  END IF;
  IF v_status<>'Scheduled' OR v_date<CURDATE() THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Session is not open for booking';
  END IF;
  SELECT COUNT(*) INTO v_count FROM Session_Booking
  WHERE Session_ID=p_session_id AND Booking_Status<>'Cancelled';
  IF v_count>=v_capacity THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Session is full';
  END IF;
  INSERT INTO Session_Booking
  (Booking_ID,Member_ID,Session_ID,Booking_Date,Booking_Status,Check_In_Time)
  VALUES(p_booking_id,p_member_id,p_session_id,CURDATE(),'Booked',NULL);
  COMMIT;
END$$

CREATE FUNCTION fn_membership_duration_days(p_id INT)
RETURNS INT
READS SQL DATA
BEGIN
  DECLARE v_start DATE DEFAULT NULL;
  DECLARE v_end DATE DEFAULT NULL;
  SELECT Start_Date,End_Date INTO v_start,v_end
  FROM Membership WHERE Membership_ID=p_id;
  IF v_start IS NULL OR v_end IS NULL THEN RETURN -1; END IF;
  RETURN DATEDIFF(v_end,v_start);
END$$

CREATE FUNCTION fn_membership_balance(p_id INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
  DECLARE v_fee DECIMAL(10,2) DEFAULT NULL;
  DECLARE v_paid DECIMAL(10,2) DEFAULT 0.00;
  SELECT mp.Plan_Fee INTO v_fee
  FROM Membership ms
  JOIN Membership_Plan mp ON mp.Plan_ID=ms.Plan_ID
  WHERE ms.Membership_ID=p_id;
  IF v_fee IS NULL THEN RETURN -1.00; END IF;
  SELECT COALESCE(SUM(Amount),0.00) INTO v_paid
  FROM Payment
  WHERE Membership_ID=p_id AND Payment_Status='Successful';
  RETURN GREATEST(v_fee-v_paid,0.00);
END$$

CREATE TRIGGER trg_membership_dates_insert
BEFORE INSERT ON Membership
FOR EACH ROW
BEGIN
  IF NEW.End_Date<=NEW.Start_Date THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='End_Date must be later than Start_Date';
  END IF;
  IF NEW.Activation_Date IS NOT NULL AND NEW.Activation_Date<NEW.Start_Date THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Activation_Date cannot precede Start_Date';
  END IF;
END$$

CREATE TRIGGER trg_membership_dates_update
BEFORE UPDATE ON Membership
FOR EACH ROW
BEGIN
  IF NEW.End_Date<=NEW.Start_Date THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='End_Date must be later than Start_Date';
  END IF;
  IF NEW.Activation_Date IS NOT NULL AND NEW.Activation_Date<NEW.Start_Date THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Activation_Date cannot precede Start_Date';
  END IF;
END$$

CREATE TRIGGER trg_payment_owner_insert
BEFORE INSERT ON Payment
FOR EACH ROW
BEGIN
  DECLARE v_owner INT DEFAULT NULL;
  SELECT Member_ID INTO v_owner
  FROM Membership WHERE Membership_ID=NEW.Membership_ID;
  IF v_owner IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Referenced membership does not exist';
  END IF;
  IF v_owner<>NEW.Member_ID THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Payment member must own membership';
  END IF;
  IF NEW.Amount<=0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Payment amount must be positive';
  END IF;
END$$

CREATE TRIGGER trg_payment_owner_update
BEFORE UPDATE ON Payment
FOR EACH ROW
BEGIN
  DECLARE v_owner INT DEFAULT NULL;
  SELECT Member_ID INTO v_owner
  FROM Membership WHERE Membership_ID=NEW.Membership_ID;
  IF v_owner IS NULL OR v_owner<>NEW.Member_ID THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Payment member must own membership';
  END IF;
  IF NEW.Amount<=0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Payment amount must be positive';
  END IF;
END$$

DELIMITER ;

-- PHASE 4: RUN PROGRAMS / FUNCTIONS
CALL sp_membership_expiry_report();
CALL sp_session_capacity_report();

-- For a successful booking test, first create a future Scheduled session with free capacity.
-- CALL sp_book_fitness_session(71,1,<FUTURE_SESSION_ID>);

-- Example payment procedure test; use a new Payment_ID and transaction reference each time.
-- CALL sp_record_membership_payment(91,1,100,250.00,'UPI','UPI-TXN-TEST-0091');

SELECT Membership_ID, fn_membership_duration_days(Membership_ID) AS Duration_Days
FROM Membership;
SELECT Membership_ID, fn_membership_balance(Membership_ID) AS Outstanding_Balance
FROM Membership;

-- INSPECT / VERIFY
SHOW TABLES;
DESCRIBE Member;
DESCRIBE Membership;
DESCRIBE Fitness_Session;
DESCRIBE Payment;

-- Negative tests: run separately; each is expected to fail.
-- Duplicate member email:
-- INSERT INTO Member (Member_ID,First_Name,Last_Name,Email,Phone,Registration_Date)
-- VALUES (999,'Test','Member','aarav@example.com','9000000000',CURDATE());

-- Invalid membership date range:
-- UPDATE Membership SET End_Date=Start_Date WHERE Membership_ID=100;

-- Invalid payment ownership (member 2 does not own membership 100):
-- INSERT INTO Payment VALUES
-- (999,2,100,CURDATE(),100.00,'UPI','Successful','BAD-OWNER-TEST');
