# Optimizing Hospital Resources and Reducing Avoidable Costs: A Data-Driven Analysis of Disease Burden, Length of Stay, and Risk Factor.

## Project Overview
This project applies data analytics to healthcare operations with the goal of identifying opportunities to optimize hospital resource utilization, reduce potentially avoidable inpatient days, and support more efficient healthcare delivery.

Cost optimization is relevant not just to the patient but to the hospital management as well. This is relevant not just in the developed nations where health insurance exists but particularly in developing countries where most patients pay out-of-pocket. 

This analysis aims to assist the hospital to identify key areas where cost can be optimized and even prevented.

**In essence, this project asks and answers the question: How can healthcare organizations use patient and admission data to identify areas of high resource utilization and develop targeted strategies for hospital cost optimization without compromising patient care?**

## Objectives
1. Which medical conditions are more prevalent amongst patients found in our wards?
2. How does length of stay vary across medical conditions?
3. Which patient characteristics may be associated with increased future healthcare resource utilization or What lifestyle and demographic factors may represent opportunities for preventive intervention?
4. Where should hospital management prioritize cost-optimization efforts?
5. How can the findings be translated into practical healthcare-management recommendations?

## Data Source
This is a synthetic dataset sourced from [Healthcare synthetic data](https://www.kaggle.com/datasets/abdallaahmed77/healthcare-risk-factors-dataset).

We understand and recognize that information regarding patient care and management is highly sensitive and should not be publicly shared as it violates doctor-patient confidentiality.

The data (comprising information on 30,000 patients) from the original dataset were cleaned and separated into three distinct files:

1. A patient fact file which shows relaevant information about the patient.
2. An admission dimension file which shows information relating to the period on admission.
3. A laboratory dimension file which shows laboratory values obtained based on investigations performed on these patients while on admission.

## Tools
* Postgres
* VS Code
* Spreadsheet(WPS Office)
* Git

## Analysis
### 1. Disease Prevalence
To answer the first key question of this project, we employed sql. See code below:

```sql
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
```

#### Key Insights
![What is the most common condition seen in patients admitted to our wards](Data_visuals/Disease_prevalence.png)
**Cancer was the most common medical condition found amongst patients in our ward, followed closely by Arthritis and Asthma.**

### 2. Variation in length of stay.
To enable us ascertain the period spent on admission by patients we used the following sql code:
```sql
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
```

#### Key Insights
![Length of stay across various medical conditions](Data_visuals/Avg_days_on_admission.png)
**Patients with Cancer spent the most number of days on admission.**

### 3. Assessment of risk amongst healthy patients. 
The aim of this analysis was to identify the common risk factors for chronic diseases seen amongst relatively healthy patients in our ward. This information was derived using the sql code given below:
```sql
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
```

#### Key Insights
![alt text](Data_visuals/Risk_factors.png)
**Excessive weight and family history are the commonest risk factors found among healthy patients.**

## Risk Stratification amongst healthy patients. 
Using the risk factors of smoking, family history, alcohol consumption and overweight, I peoceeded to stratify classify the healthy patients into:
* No risk: Patients with none of the 4 risk factors.
* Low risk: Patients with one risk factor.
* Moderate risk: Patients with two risk factors
* High risk: Patients with > 3 risk factors. 

The code I employed for this is stated below:
```sql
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
```

![alt text](Data_visuals/Risk_stratification.png)

## Recommendations
### 1. Resource allocation
Based on our findings from this analysis, it was discovered that Patients with Cancer accounted for the most admisssion as well as the most duration spent on admission in the hospital during the period under review. Hence, more resources should be committed towards Improvement of care of Cancer patients. 
### 2. Develop a targeted strategy to reduce prolonged length of stay
Introduce a daily multidisciplinary review of patients approaching or exceeding the expected LOS for their diagnosis, with particular attention to patients with the hightest lenght-on-stay. This would involve reviewing:
* Delays in diagnostic investigations;
* Delays in specialist consultations;
* Availability of procedures;
* Treatment scheduling;
* Medication availability;
* Delayed clinical decision-making;
* Discharge coordination;
* Availability of appropriate post-discharge care.
### 3. Implementation of a disease preventive program in Healthy patients. 
This would prevent the onset of diseases with their associated costs. General measures such as the following can be taken:
* Smoking cessation counselling;
* Alcohol-use screening;
* Lifestyle counselling;
* Appropriate cardiovascular/metabolic screening;
* Nutrition and physical-activity counselling;
* Follow-up through primary care or outpatient services.

Alternatively we could adopt a risk-based preventive approach:

**No risk/ Low risk Patients**
* Routine preventive care

**Moderate risk**
* Targeted counselling and monitoring

**High risk**
* More intensive preventive intervention and follow-up.

**Prevention represents the biggest opportunity for future cost optimization.Cancer for instance accounts for majority of our admitted patients, thus by adopting a radical preventive approach in the management of healthy patients who have identifiable risk factors outlined above, we can significantly reduce inpatient resource utilization and future avoidable prolonged hospital stay.**
### 4. Periodic and regular evaluation of length of stay especially for patients with chronic disease in order to identify potential gaps and lapses in the execution of the above mentioned strategies, thus enabling the hospital to efficiently utilize hospital resources and reduce cost burden on the hospital as well as patients. 
## Conclusion

This analysis demonstrates how healthcare data can be used to identify opportunities for improving resource allocation, reducing potentially avoidable utilization, and strengthening preventive care.

The analysis of disease prevalence highlights the distribution of medical conditions within the patient population and provides an indication of where clinical and operational resources are most heavily required. However, prevalence alone does not fully capture the resource burden imposed on a hospital. By examining **length of stay alongside disease burden**, the analysis provides a more meaningful perspective on which conditions may be consuming greater amounts of inpatient capacity. The substantial variation in average length of stay across conditions, particularly the considerably longer stay associated with cancer compared with conditions such as hypertension and diabetes, suggests that disease-specific resource planning and targeted length-of-stay management may offer opportunities for improving hospital efficiency.

The analysis of risk factors among patients classified as healthy provides an additional preventive perspective. The presence of smoking, alcohol use, elevated BMI, and family history among patients without a recorded medical condition indicates that a proportion of the population may already possess characteristics associated with future health risks. Rather than viewing these patients solely as a group with no current medical condition, hospitals can use such information to identify opportunities for **early intervention, health education, screening, and preventive care**. The development of risk-factor categories based on the number of identified factors further demonstrates how routinely collected data can support patient segmentation and targeted preventive strategies.

Taken together, the findings suggest that hospital resource optimization should not be approached solely as a cost-cutting exercise. Instead, management should pursue a **data-driven balance between clinical need, operational efficiency, and prevention**. Resources should be prioritized toward conditions that generate substantial patient volume and prolonged hospitalization, while patients with identifiable modifiable risk factors should be targeted with appropriate preventive interventions before their health needs potentially escalate to more resource-intensive care.

Based on these findings, hospital management should consider strengthening **disease-specific resource planning, early discharge planning, multidisciplinary length-of-stay reviews, preventive risk-factor interventions, and continuous monitoring of potentially avoidable hospital days**. These interventions should be evaluated using both financial and clinical indicators to ensure that reductions in resource utilization do not compromise patient outcomes.

Ultimately, the analysis demonstrates the value of integrating multiple dimensions of healthcare data rather than examining individual metrics in isolation. **Disease prevalence identifies where the burden exists, length of stay indicates how that burden translates into inpatient resource utilization, and risk-factor analysis identifies opportunities to intervene earlier.** Combining these perspectives enables healthcare organizations to move from simply describing what has happened to identifying where targeted action may improve efficiency and support better long-term health outcomes.

It is important to recognize that this analysis is primarily **descriptive and exploratory**. The observed relationships should not be interpreted as evidence of causation, and the risk-factor classification developed in the analysis should be viewed as an analytical framework rather than a validated clinical risk score. Further analysis incorporating factors such as patient demographics, comorbidities, disease severity, treatment type, readmissions, and actual hospitalization costs would strengthen the ability to quantify avoidable resource utilization and establish the financial impact of specific interventions.

Overall, this project demonstrates how healthcare analytics can support a shift from **reactive resource consumption toward proactive resource management and prevention**. By continuously using data to identify high-burden conditions, understand drivers of prolonged hospitalization, and detect opportunities for early intervention, hospitals can make more informed decisions about where limited resources should be directed while working toward the dual objectives of **improving operational efficiency and maintaining high-quality patient care**.


