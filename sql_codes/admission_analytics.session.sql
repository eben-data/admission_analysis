CREATE TABLE lab_dim(
    lab_no VARCHAR(50) PRIMARY KEY,
    age INT,
    gender VARCHAR(10),
    glucose DECIMAL(10,2),
    cholesterol DECIMAL(10,2),
    triglycerides DECIMAL(10,2),
    hba1c DECIMAL(10,2)
);




CREATE TABLE patient_fact(
    patient_id VARCHAR(50) PRIMARY KEY,
    age INT,
    gender VARCHAR(10),
    medical_condition VARCHAR(100),
    bmi DECIMAL(5,2),
    smoking BOOLEAN,
    alcohol BOOLEAN,
    physical_activity VARCHAR(50),
    diet_score DECIMAL(5,2),
    family_history BOOLEAN,
    average_stress_level DECIMAL(5,2),
    average_sleep_hours DECIMAL(5,2),
    lab_no VARCHAR(50),
    FOREIGN KEY (lab_no) REFERENCES lab_dim(lab_no)
);


CREATE TABLE admission_dim(
    patient_id VARCHAR(50),
    lab_no VARCHAR(50),
    gender VARCHAR(10),
    systolic_bp DECIMAL(10,2),
    bmi DECIMAL(5,2),
    oxygen_saturation DECIMAL(5,2),
    days_on_admission INT,
    FOREIGN KEY(patient_id) REFERENCES patient_fact(patient_id),
    FOREIGN KEY(lab_no) REFERENCES lab_dim(lab_no)
);

-- Import and load files to created tables 

COPY lab_dim
FROM 'C:\DATA ANALYTICS\admission_analysis\lab_dim.csv'
WITH (
        FORMAT csv, 
        HEADER true, 
        DELIMITER ',', 
        ENCODING 'UTF8'
    );


COPY patient_fact
FROM 'C:\DATA ANALYTICS\admission_analysis\patient_fact.csv'
WITH (
        FORMAT csv, 
        HEADER true, 
        DELIMITER ',', 
        ENCODING 'UTF8'
    );

SELECT * FROM patient_fact;

COPY admission_dim
FROM 'C:\DATA ANALYTICS\admission_analysis\admission_dim.csv'
WITH (
        FORMAT csv, 
        HEADER true, 
        DELIMITER ',', 
        ENCODING 'UTF8'
    );

SELECT * FROM admission_dim;

/* An exploratory analysis done from this synthetic dataset would seek to answer the following questions:
    1. What medical conditions was seen more frequently in patients admitted to our wards?
    2. Patients with what medical conditions spent the most time on admission?
    3. Are there healthy patients at risk of any of the medical conditions stated in this dataset based on identifiable risk factors?
    4. How can we stratify the healthy patients based on their level of risk?
*/




-- What medical conditions was seen more frequently in patients admitted to our wards?

SELECT
    medical_condition,
    COUNT(patient_id) AS patient_number
FROM
    patient_fact
WHERE
    medical_condition IS NOT NULL AND medical_condition <> 'Healthy'
GROUP BY
    medical_condition
ORDER BY patient_number DESC;





-- 2. Patients with what medical conditions spent the most time on admission?

SELECT
    medical_condition,
    ROUND(AVG(days_on_admission),0) AS avg_days_spent
FROM
    patient_fact
LEFT JOIN
    admission_dim
ON patient_fact.patient_id = admission_dim.patient_id
WHERE
    medical_condition IS NOT NULL AND medical_condition <> 'Healthy'
GROUP BY medical_condition
ORDER BY avg_days_spent DESC;




-- 3. Identifying risks in healthy patients

WITH healthy_patients AS (
    SELECT *
    FROM patient_fact
    WHERE medical_condition = 'Healthy'
)

SELECT
    COUNT(*) FILTER (WHERE smoking = TRUE) AS healthy_smokers,
    COUNT(*) FILTER (WHERE alcohol = TRUE) AS healthy_drinkers,
    COUNT(*) FILTER (WHERE family_history = TRUE) AS healthy_family_history,
    COUNT(*) FILTER (WHERE bmi >25.00) AS Overweight,
    COUNT(*) FILTER (
        WHERE smoking = TRUE
          AND alcohol = TRUE
          AND family_history = TRUE
          AND bmi > 25.00
    ) AS healthy_all_four
FROM healthy_patients;





--  Risk stratification of healthy patients

WITH healthy_patients AS (
    SELECT *
    FROM patient_fact
    WHERE medical_condition = 'Healthy'
),

risk_score AS (
    SELECT
        patient_id,
        (
            CASE WHEN smoking = TRUE THEN 1 ELSE 0 END +
            CASE WHEN alcohol = TRUE THEN 1 ELSE 0 END +
            CASE WHEN family_history = TRUE THEN 1 ELSE 0 END +
            CASE WHEN bmi > 25 THEN 1 ELSE 0 END
        ) AS risk_factors
    FROM healthy_patients
),

risk_classification AS (
    SELECT
        patient_id,
        risk_factors,
        CASE
            WHEN risk_factors = 0 THEN 'No Risk'
            WHEN risk_factors = 1 THEN 'Low Risk'
            WHEN risk_factors = 2 THEN 'Moderate Risk'
            WHEN risk_factors >= 3 THEN 'High Risk'
        END AS risk_level
    FROM risk_score
)

SELECT
    risk_level,
    COUNT(*) AS patient_count
FROM risk_classification
GROUP BY risk_level
ORDER BY
    patient_count;






