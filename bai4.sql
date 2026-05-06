DROP DATABASE IF EXISTS RikkeiClinicDB;
CREATE DATABASE RikkeiClinicDB;
USE RikkeiClinicDB;

-- tạo bảng

CREATE TABLE Patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100),
    phone VARCHAR(15) UNIQUE
);

CREATE TABLE Patient_Invoices (
    patient_id INT PRIMARY KEY,
    total_due DECIMAL(18,2),
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

-- dữ liệu

INSERT INTO Patients VALUES
(1, 'Nguyen Van An', '0901111222'),
(2, 'Tran Thi Binh', '0912222333');

INSERT INTO Patient_Invoices VALUES
(1, 1500000),
(2, 0);

-- tạo produce

DROP PROCEDURE IF EXISTS GetPatientDebt;

DELIMITER //

CREATE PROCEDURE GetPatientDebt (
    IN p_patient_id INT,
    IN p_phone VARCHAR(15),
    OUT p_total_due DECIMAL(18,2),
    OUT p_message VARCHAR(100)
)
BEGIN
    DECLARE v_exists INT;

    IF p_patient_id IS NULL AND p_phone IS NULL THEN
        SET p_total_due = 0;
        SET p_message = 'Lỗi: Thiếu thông tin tra cứu';

    ELSEIF p_patient_id IS NOT NULL THEN

        SELECT COUNT(*) INTO v_exists
        FROM Patients
        WHERE patient_id = p_patient_id;

        IF v_exists = 0 THEN
            SET p_total_due = 0;
            SET p_message = 'Không tìm thấy bệnh nhân';
        ELSE
            SELECT total_due INTO p_total_due
            FROM Patient_Invoices
            WHERE patient_id = p_patient_id;

            SET p_message = 'Tra cứu thành công';
        END IF;

    ELSE

        SELECT COUNT(*) INTO v_exists
        FROM Patients
        WHERE phone = p_phone;

        IF v_exists = 0 THEN
            SET p_total_due = 0;
            SET p_message = 'Không tìm thấy bệnh nhân';
        ELSE
            SELECT pi.total_due INTO p_total_due
            FROM Patient_Invoices pi
            JOIN Patients p ON pi.patient_id = p.patient_id
            WHERE p.phone = p_phone;

            SET p_message = 'Tra cứu thành công';
        END IF;

    END IF;

END 
// DELIMITER ;


