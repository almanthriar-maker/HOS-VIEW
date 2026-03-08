-- ============================================
-- Hospital Management System - VIEWS Creation Tasks
-- Practice Exercise for Trainees
-- ============================================

USE HospitalManagementSystem;
GO

/*
============================================
INSTRUCTIONS FOR TRAINEES
============================================

Create the following 5 views for the Hospital Management System.
Each view should be named exactly as specified.
Test each view after creation by running: SELECT * FROM [ViewName];

============================================
*/



-- ============================================
-- View 1: ViewHighValuePatients
-- ============================================
/*
Create a view that displays patients who have spent more than $2000 in total,
including their total number of appointments.

Required columns:
- Patient_ID
- Patient full name (first + last)
- Phone number
- Total amount spent
- Total number of appointments

Order by total amount spent (highest first).
*/
create view HighValuePatients
as
select  Patient_ID,F_name + ' ' + L_name AS Patient_Name,Phone_no,

(SELECT SUM(Total_amount)
     FROM BILLING
     WHERE Patient_ID = PATIENT.Patient_ID) AS Total_Spent,

    (SELECT COUNT(*)
     FROM APPOINTMENT
     WHERE Patient_ID = PATIENT.Patient_ID) AS Total_Appointments

FROM PATIENT
WHERE 
    (SELECT SUM(Total_amount)
     FROM BILLING
     WHERE Patient_ID = PATIENT.Patient_ID) > 2000;

	 SELECT *
FROM HighValuePatients
ORDER BY Total_Spent DESC;


-- ============================================
-- View 2: ViewDoctorWorkload
-- ============================================
/*
Create a view that lists each doctor along with their total number of completed 
appointments and their average appointment revenue.

Required columns:
- Doctor_ID
- Doctor name
- Specialization
- Department name
- Total completed appointments
- Average revenue per appointment

Order by total completed appointments (highest first).
*/
create view DoctorWorkload 
AS
SELECT
    D.Doctor_ID,
    D.Name AS Doctor_Name,
    D.Specialization,
    Dep.Dept_name AS Department_Name,

    (SELECT COUNT(*)
     FROM APPOINTMENT A
     WHERE A.Doctor_ID = D.Doctor_ID
     AND A.Status = 'Completed') AS Total_Completed_Appointments,

    (SELECT AVG(B.Total_amount)
     FROM BILLING B
     JOIN APPOINTMENT A2 ON B.APPT_ID = A2.APPT_ID
     WHERE A2.Doctor_ID = D.Doctor_ID
     AND A2.Status = 'Completed') AS Avg_Revenue_Per_Appointment

FROM DOCTOR D
JOIN DEPARTMENT Dep 
    ON D.Dept_ID = Dep.Dept_ID;

SELECT *
FROM DoctorWorkload
ORDER BY Total_Completed_Appointments DESC;


-- ============================================
-- View 3: ViewPendingBills
-- ============================================
/*
Create a view showing all unpaid bills (status = 'Pending' or 'Overdue'),
grouped by payment status and ordered by due date.

Required columns:
- Bill_ID
- Patient full name
- Patient phone number
- Bill amount
- Payment status
- Due date
- Days overdue (difference between due date and current date)

Order by due date (oldest first).
*/
CREATE VIEW PendingBills 
AS
SELECT
    B.Bill_ID,
    P.F_name + ' ' + P.L_name AS Patient_Name,
    P.Phone_no,
    B.Total_amount AS Bill_Amount,
    B.Payment_status,
    B.Due_date,
    DATEDIFF(DAY, B.Due_date, GETDATE()) AS Days_Overdue
FROM BILLING B
JOIN PATIENT P 
    ON B.Patient_ID = P.Patient_ID
WHERE B.Payment_status IN ('Pending', 'Overdue');

SELECT *
FROM PendingBills
ORDER BY Due_date ASC;

-- ============================================
-- View 4: ViewServiceUtilization
-- ============================================
/*
Create a view summarizing service usage by department: 
total times each service was used and total revenue generated.

Required columns:
- Department name
- Service name
- Service type
- Unit price
- Times used (count of appointments using this service)
- Total revenue generated from this service

Only include services that have been used at least once.
Order by department name, then by total revenue (highest first).
*/
CREATE VIEW ServiceUtilization 
AS
SELECT
    D.Dept_name AS Department_Name,
    S.Service_name,
    S.Service_type,
    S.Unit_price,
    COUNT(A.APPT_ID) AS Times_Used,
    SUM(A.Subtotal) AS Total_Revenue
FROM SERVICE S
JOIN DEPARTMENT D 
    ON S.Dept_ID = D.Dept_ID
JOIN APP_SERVICE A 
    ON S.Service_ID = A.Service_ID
GROUP BY
    D.Dept_name,
    S.Service_name,
    S.Service_type,
    S.Unit_price
HAVING COUNT(A.APPT_ID) > 0;

SELECT *
FROM ServiceUtilization
ORDER BY Department_Name, Total_Revenue DESC;

-- ============================================
-- View 5: ViewAppointmentSchedule
-- ============================================
/*
Create a view showing all scheduled appointments along with patient contact details,
doctor information, and billing status.

Required columns:
- Appointment ID
- Appointment date
- Appointment time
- Patient full name
- Patient phone number
- Doctor name
- Department name
- Appointment type
- Payment status from billing

Only include appointments with status = 'Scheduled'.
Order by appointment date and time.
*/
CREATE VIEW AppointmentSchedule AS
SELECT
    A.APPT_ID AS Appointment_ID,
    A.Date AS Appointment_Date,
    A.Time AS Appointment_Time,
    P.F_name + ' ' + P.L_name AS Patient_Name,
    P.Phone_no,
    D.Name AS Doctor_Name,
    Dep.Dept_name AS Department_Name,
    A.Appointment_type,
    B.Payment_status
FROM APPOINTMENT A
JOIN PATIENT P 
    ON A.Patient_ID = P.Patient_ID
JOIN DOCTOR D 
    ON A.Doctor_ID = D.Doctor_ID
JOIN DEPARTMENT Dep 
    ON D.Dept_ID = Dep.Dept_ID
LEFT JOIN BILLING B 
    ON A.APPT_ID = B.APPT_ID
WHERE A.Status = 'Scheduled';

SELECT *
FROM AppointmentSchedule
ORDER BY Appointment_Date, Appointment_Time;

-- ============================================
-- TESTING YOUR VIEWS
-- ============================================
/*
After creating each view, test it with:

SELECT * FROM ViewHighValuePatients;
SELECT * FROM ViewDoctorWorkload;
SELECT * FROM ViewPendingBills;
SELECT * FROM ViewServiceUtilization;
SELECT * FROM ViewAppointmentSchedule;

Make sure the results match the requirements!
*/


-- ============================================
-- END OF VIEW CREATION TASKS
-- ============================================
