-- =========================================================
-- Healthcare Database (MySQL)
-- Creates DB, tables, inserts seed data
-- =========================================================

-- Create and select database
CREATE DATABASE IF NOT EXISTS healthcare_db;
USE healthcare_db;

-- =====================
-- Tables
-- =====================
CREATE TABLE patients (
    patient_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    gender VARCHAR(10),
    date_of_birth DATE,
    phone VARCHAR(20),
    address VARCHAR(100)
);

CREATE TABLE doctors (
    doctor_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    specialty VARCHAR(50),
    phone VARCHAR(20)
);

CREATE TABLE visits (
    visit_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    visit_date DATE NOT NULL,
    diagnosis VARCHAR(255),
    consultation_fee DECIMAL(10,2) DEFAULT 0,
    CONSTRAINT fk_visits_patient
        FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_visits_doctor
        FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_visits_patient (patient_id),
    INDEX idx_visits_doctor (doctor_id),
    INDEX idx_visits_date (visit_date)
);

CREATE TABLE prescriptions (
    prescription_id INT AUTO_INCREMENT PRIMARY KEY,
    visit_id INT NOT NULL,
    medicine_name VARCHAR(100) NOT NULL,
    dosage VARCHAR(50),
    duration_days INT,
    CONSTRAINT fk_prescriptions_visit
        FOREIGN KEY (visit_id) REFERENCES visits(visit_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_prescriptions_visit (visit_id)
);

CREATE TABLE billing (
    bill_id INT AUTO_INCREMENT PRIMARY KEY,
    visit_id INT NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    payment_status VARCHAR(20) NOT NULL,
    payment_date DATE NULL,
    CONSTRAINT fk_billing_visit
        FOREIGN KEY (visit_id) REFERENCES visits(visit_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_billing_visit (visit_id),
    INDEX idx_billing_status (payment_status)
);

-- =====================
-- Data
-- =====================

INSERT INTO patients (first_name, last_name, gender, date_of_birth, phone, address) VALUES
('John', 'Doe', 'Male', '1985-02-15', '555-1111', '123 Oak Street'),
('Jane', 'Smith', 'Female', '1990-06-21', '555-2222', '456 Pine Street'),
('Michael', 'Brown', 'Male', '1975-10-05', '555-3333', '789 Maple Ave'),
('Olivia', 'Johnson', 'Female', '1995-03-18', '555-7777', '12 Elm Lane');

INSERT INTO doctors (first_name, last_name, specialty, phone) VALUES
('Emily', 'Clark', 'Cardiology', '555-4444'),
('Daniel', 'Lee', 'Pediatrics', '555-5555'),
('Sophia', 'Wong', 'Dermatology', '555-6666'),
('Arjun', 'Patel', 'General Medicine', '555-9999');

INSERT INTO visits (patient_id, doctor_id, visit_date, diagnosis, consultation_fee) VALUES
(1, 1, '2024-10-01', 'Hypertension', 150.00),
(2, 2, '2024-10-02', 'Flu', 80.00),
(3, 3, '2024-10-03', 'Skin Allergy', 120.00),
(1, 3, '2024-10-10', 'Rash', 100.00),
(4, 4, '2024-11-01', 'Fever', 90.00),
(2, 4, '2024-11-05', 'Headache', 70.00);

INSERT INTO prescriptions (visit_id, medicine_name, dosage, duration_days) VALUES
(1, 'Amlodipine', '5mg', 30),
(2, 'Oseltamivir', '75mg', 5),
(3, 'Cetirizine', '10mg', 7),
(4, 'Hydrocortisone Cream', 'Apply twice daily', 14),
(5, 'Paracetamol', '500mg', 3),
(6, 'Ibuprofen', '400mg', 5);

INSERT INTO billing (visit_id, total_amount, payment_status, payment_date) VALUES
(1, 150.00, 'Paid', '2024-10-01'),
(2, 80.00, 'Paid', '2024-10-02'),
(3, 120.00, 'Pending', NULL),
(4, 100.00, 'Paid', '2024-10-10'),
(5, 90.00, 'Paid', '2024-11-01'),
(6, 70.00, 'Pending', NULL);

-- =====================
-- Analytics Queries
-- =====================

-- 1) Total billing amount per patient
-- SELECT CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
--        SUM(b.total_amount) AS total_billed
-- FROM patients p
-- JOIN visits v ON p.patient_id = v.patient_id
-- JOIN billing b ON v.visit_id = b.visit_id
-- GROUP BY patient_name
-- ORDER BY total_billed DESC;

-- 2) Top doctors by number of visits
-- SELECT CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
--        COUNT(v.visit_id) AS total_visits
-- FROM doctors d
-- JOIN visits v ON d.doctor_id = v.doctor_id
-- GROUP BY doctor_name
-- ORDER BY total_visits DESC;

-- 3) Pending payments
-- SELECT CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
--        b.total_amount
-- FROM billing b
-- JOIN visits v ON b.visit_id = v.visit_id
-- JOIN patients p ON v.patient_id = p.patient_id
-- WHERE b.payment_status = 'Pending';

-- 4) Prescription summary by doctor
-- SELECT CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
--        COUNT(pr.prescription_id) AS total_prescriptions
-- FROM doctors d
-- JOIN visits v ON d.doctor_id = v.doctor_id
-- JOIN prescriptions pr ON v.visit_id = pr.visit_id
-- GROUP BY doctor_name
-- ORDER BY total_prescriptions DESC;

-- 5) Average consultation fee by specialty
-- SELECT d.specialty,
--        AVG(v.consultation_fee) AS avg_fee
-- FROM doctors d
-- JOIN visits v ON d.doctor_id = v.doctor_id
-- GROUP BY d.specialty
-- ORDER BY avg_fee DESC;