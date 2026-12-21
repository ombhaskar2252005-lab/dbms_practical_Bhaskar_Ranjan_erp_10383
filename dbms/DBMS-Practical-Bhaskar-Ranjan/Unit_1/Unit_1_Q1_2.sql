-- Name: Bhaskar Ranjan
-- Roll Number: RU-25-10383
-- Unit Number: 1
-- Question Number: 1.2
-- Practical Title: Relational Database Design for a Clinic
-- Platform: PostgreSQL

DROP TABLE IF EXISTS Billing, Prescription, Appointment, Doctor, Patient CASCADE;

CREATE TABLE Patient (
    patient_id INT PRIMARY KEY,
    patient_name VARCHAR(60) NOT NULL,
    phone VARCHAR(15) UNIQUE,
    date_of_birth DATE,
    city VARCHAR(40)
);

CREATE TABLE Doctor (
    doctor_id INT PRIMARY KEY,
    doctor_name VARCHAR(60) NOT NULL,
    specialization VARCHAR(50) NOT NULL
);

CREATE TABLE Appointment (
    appointment_id INT PRIMARY KEY,
    patient_id INT NOT NULL REFERENCES Patient(patient_id),
    doctor_id INT NOT NULL REFERENCES Doctor(doctor_id),
    appointment_date DATE NOT NULL,
    appointment_time TIME NOT NULL,
    status VARCHAR(20) DEFAULT 'Scheduled'
        CHECK (status IN ('Scheduled', 'Completed', 'Cancelled'))
);

CREATE TABLE Prescription (
    prescription_id INT PRIMARY KEY,
    appointment_id INT NOT NULL REFERENCES Appointment(appointment_id),
    medicine_name VARCHAR(60) NOT NULL,
    dosage VARCHAR(40) NOT NULL
);

CREATE TABLE Billing (
    bill_id INT PRIMARY KEY,
    appointment_id INT NOT NULL REFERENCES Appointment(appointment_id),
    amount NUMERIC(10,2) NOT NULL CHECK (amount >= 0),
    payment_status VARCHAR(20) DEFAULT 'Pending'
        CHECK (payment_status IN ('Pending', 'Paid'))
);

INSERT INTO Patient VALUES
(1, 'Aarav Sharma', '9876500001', '2004-03-12', 'Bhilai'),
(2, 'Riya Verma', '9876500002', '2003-08-21', 'Durg');

INSERT INTO Doctor VALUES
(101, 'Dr. Mehta', 'Cardiology'),
(102, 'Dr. Singh', 'Dermatology');

INSERT INTO Appointment VALUES
(1001, 1, 101, '2026-12-22', '10:00', 'Scheduled'),
(1002, 2, 102, '2026-12-22', '11:30', 'Completed');

INSERT INTO Prescription VALUES
(501, 1002, 'Skin ointment', 'Apply twice daily');

INSERT INTO Billing VALUES
(801, 1001, 500.00, 'Pending'),
(802, 1002, 750.00, 'Paid');

-- Display appointment details with patient and doctor names.
SELECT a.appointment_id, p.patient_name, d.doctor_name,
       a.appointment_date, a.appointment_time, a.status
FROM Appointment a
JOIN Patient p ON a.patient_id = p.patient_id
JOIN Doctor d ON a.doctor_id = d.doctor_id
ORDER BY a.appointment_id;

-- Display billing details.
SELECT bill_id, appointment_id, amount, payment_status
FROM Billing
ORDER BY bill_id;
