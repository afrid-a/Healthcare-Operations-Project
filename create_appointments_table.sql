DROP TABLE IF EXISTS appointments;

CREATE TABLE appointments (
    appointment_id TEXT, patient_id TEXT, doctor_id TEXT, appointment_date TEXT,
    appointment_day TEXT, appointment_day_of_week TEXT, appointment_month TEXT,
    appointment_quarter TEXT, appointment_year TEXT, appointment_hour TEXT,
    appointment_minute TEXT, time_slot TEXT, time_of_day TEXT, booking_date TEXT,
    booking_lead_days TEXT, booking_channel TEXT, appointment_type TEXT, specialty TEXT,
    city TEXT, state TEXT, hospital_name TEXT, patient_age TEXT, age_group TEXT,
    patient_gender TEXT, patient_city_tier TEXT, patient_chronic_condition TEXT,
    apollo_member TEXT, membership_type TEXT, reminder_type TEXT, reminders_sent TEXT,
    patient_prior_visits TEXT, patient_prior_no_shows TEXT, is_first_visit TEXT,
    repeat_visit TEXT, visit_reason TEXT, appointment_status TEXT, no_show TEXT,
    no_show_flag TEXT, cancellation_reason TEXT, consultation_fee TEXT, discount_pct TEXT,
    actual_fee_charged TEXT, insurance_coverage TEXT, insurance_provider TEXT,
    insurance_covered_amount TEXT, patient_out_of_pocket TEXT, revenue_realized TEXT,
    payment_mode TEXT, wait_time_minutes TEXT, consultation_duration_min TEXT,
    patient_satisfaction_score TEXT, doctor_utilization_pct TEXT
);

SELECT COUNT(*) FROM appointments;

SELECT appointment_date, appointment_day, appointment_day_of_week, appointment_month,
       appointment_quarter, appointment_year, appointment_hour, booking_date,
       wait_time_minutes, consultation_duration_min, patient_satisfaction_score
FROM appointments LIMIT 5;
-------------------------------------------------------------------------------------------------------- 1. Total appoin
-- 1. Total appointments
SELECT COUNT(*) AS total_appointments
FROM appointments;

-- 2. Total attended appointments
SELECT COUNT(*) AS attended_appointments
FROM appointments
WHERE appointment_status ILIKE 'completed';

-- 3. Total no-show appointments
SELECT COUNT(*) AS no_show_appointments
FROM appointments
WHERE appointment_status ILIKE '%no%show%';

-- 4. Overall no-show rate
SELECT ROUND(100.0 * COUNT(*) FILTER (WHERE appointment_status ILIKE '%no%show%') / COUNT(*), 2) AS no_show_rate_pct
FROM appointments;

-- 5. No-show rate by gender
SELECT patient_gender,
       COUNT(*) AS appointments,
       COUNT(*) FILTER (WHERE appointment_status ILIKE '%no%show%') AS no_shows,
       ROUND(100.0 * COUNT(*) FILTER (WHERE appointment_status ILIKE '%no%show%') / COUNT(*), 2) AS no_show_rate_pct
FROM appointments
GROUP BY patient_gender
ORDER BY no_show_rate_pct DESC;

-- 6. No-show rate by age group
SELECT age_group,
       COUNT(*) AS appointments,
       COUNT(*) FILTER (WHERE appointment_status ILIKE '%no%show%') AS no_shows,
       ROUND(100.0 * COUNT(*) FILTER (WHERE appointment_status ILIKE '%no%show%') / COUNT(*), 2) AS no_show_rate_pct
FROM appointments
GROUP BY age_group
ORDER BY no_show_rate_pct DESC;

-- 7. No-show rate by neighbourhood (city)
SELECT city AS neighbourhood,
       COUNT(*) AS appointments,
       COUNT(*) FILTER (WHERE appointment_status ILIKE '%no%show%') AS no_shows,
       ROUND(100.0 * COUNT(*) FILTER (WHERE appointment_status ILIKE '%no%show%') / COUNT(*), 2) AS no_show_rate_pct
FROM appointments
GROUP BY city
ORDER BY no_show_rate_pct DESC;

-- 8. No-show rate by weekday
SELECT appointment_day AS weekday,
       COUNT(*) AS appointments,
       COUNT(*) FILTER (WHERE appointment_status ILIKE '%no%show%') AS no_shows,
       ROUND(100.0 * COUNT(*) FILTER (WHERE appointment_status ILIKE '%no%show%') / COUNT(*), 2) AS no_show_rate_pct
FROM appointments
GROUP BY appointment_day
ORDER BY no_show_rate_pct DESC;

-- 9. Weekdays with the highest appointment volume
SELECT appointment_day AS weekday, COUNT(*) AS appointments
FROM appointments
GROUP BY appointment_day
ORDER BY appointments DESC;

-- 10. Waiting time (booking to appointment) vs no-shows
SELECT wait_bucket,
       COUNT(*) AS appointments,
       COUNT(*) FILTER (WHERE appointment_status ILIKE '%no%show%') AS no_shows,
       ROUND(100.0 * COUNT(*) FILTER (WHERE appointment_status ILIKE '%no%show%') / COUNT(*), 2) AS no_show_rate_pct
FROM (
    SELECT appointment_status,
           CASE
               WHEN NULLIF(booking_lead_days,'')::numeric = 0   THEN '1. Same day'
               WHEN NULLIF(booking_lead_days,'')::numeric <= 3  THEN '2. 1-3 days'
               WHEN NULLIF(booking_lead_days,'')::numeric <= 7  THEN '3. 4-7 days'
               WHEN NULLIF(booking_lead_days,'')::numeric <= 14 THEN '4. 8-14 days'
               WHEN NULLIF(booking_lead_days,'')::numeric <= 30 THEN '5. 15-30 days'
               ELSE '6. 30+ days'
           END AS wait_bucket
    FROM appointments
) t
GROUP BY wait_bucket
ORDER BY wait_bucket;

-- 11. No-show rate: patients who received SMS reminders
SELECT COUNT(*) AS appointments,
       COUNT(*) FILTER (WHERE appointment_status ILIKE '%no%show%') AS no_shows,
       ROUND(100.0 * COUNT(*) FILTER (WHERE appointment_status ILIKE '%no%show%') / COUNT(*), 2) AS no_show_rate_pct
FROM appointments
WHERE reminder_type ILIKE '%sms%';

-- 12. No-show rate: patients who did NOT receive SMS reminders
SELECT COUNT(*) AS appointments,
       COUNT(*) FILTER (WHERE appointment_status ILIKE '%no%show%') AS no_shows,
       ROUND(100.0 * COUNT(*) FILTER (WHERE appointment_status ILIKE '%no%show%') / COUNT(*), 2) AS no_show_rate_pct
FROM appointments
WHERE reminder_type IS NULL OR reminder_type NOT ILIKE '%sms%';

-- 13. Age groups with the highest appointment volume
SELECT age_group, COUNT(*) AS appointments
FROM appointments
GROUP BY age_group
ORDER BY appointments DESC;

-- 14. Patients with multiple appointments
SELECT COUNT(*) AS patients_with_multiple_appointments
FROM (SELECT patient_id FROM appointments GROUP BY patient_id HAVING COUNT(*) > 1) t;

-- 15. Average number of appointments per patient
SELECT ROUND(COUNT(*)::numeric / COUNT(DISTINCT patient_id), 2) AS avg_appointments_per_patient
FROM appointments;

-- 16. Patients with more than three missed appointments
SELECT patient_id,
       COUNT(*) FILTER (WHERE appointment_status ILIKE '%no%show%') AS missed_appointments
FROM appointments
GROUP BY patient_id
HAVING COUNT(*) FILTER (WHERE appointment_status ILIKE '%no%show%') > 3
ORDER BY missed_appointments DESC;

-- 17. Monthly appointment trend
SELECT DATE_TRUNC('month', NULLIF(appointment_date,'')::date)::date AS month,
       COUNT(*) AS appointments,
       COUNT(*) FILTER (WHERE appointment_status ILIKE '%no%show%') AS no_shows
FROM appointments
GROUP BY 1
ORDER BY 1;

-- 18. Appointment completion rate by neighbourhood
SELECT city AS neighbourhood,
       COUNT(*) AS appointments,
       COUNT(*) FILTER (WHERE appointment_status ILIKE 'completed') AS completed,
       ROUND(100.0 * COUNT(*) FILTER (WHERE appointment_status ILIKE 'completed') / COUNT(*), 2) AS completion_rate_pct
FROM appointments
GROUP BY city
ORDER BY completion_rate_pct ASC;

-- 19. Patient segments with the highest missed-appointment count
SELECT age_group, patient_gender, patient_city_tier,
       COUNT(*) AS appointments,
       COUNT(*) FILTER (WHERE appointment_status ILIKE '%no%show%') AS missed_appointments,
       ROUND(100.0 * COUNT(*) FILTER (WHERE appointment_status ILIKE '%no%show%') / COUNT(*), 2) AS no_show_rate_pct
FROM appointments
GROUP BY age_group, patient_gender, patient_city_tier
ORDER BY missed_appointments DESC
LIMIT 15;

-- 20. Top 10 neighbourhoods needing appointment-management improvement
SELECT city AS neighbourhood,
       COUNT(*) AS appointments,
       COUNT(*) FILTER (WHERE appointment_status ILIKE '%no%show%') AS no_shows,
       ROUND(100.0 * COUNT(*) FILTER (WHERE appointment_status ILIKE '%no%show%') / COUNT(*), 2) AS no_show_rate_pct,
       ROUND(100.0 * COUNT(*) FILTER (WHERE appointment_status ILIKE 'completed') / COUNT(*), 2) AS completion_rate_pct
FROM appointments
GROUP BY city
HAVING COUNT(*) >= 30
ORDER BY no_show_rate_pct DESC, no_shows DESC
LIMIT 10;

SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_name = 'appointments'
ORDER BY ordinal_position;


--------------------------------------------------------------------------------------------
SELECT COUNT(*) FROM appointments;

SELECT appointment_id, appointment_date, appointment_day, appointment_day_of_week,
       appointment_month, appointment_quarter, appointment_year, appointment_hour,
       booking_date, wait_time_minutes, consultation_duration_min,
       patient_satisfaction_score, appointment_status
FROM appointments
LIMIT 5;


SELECT appointment_status, COUNT(*) FROM appointments GROUP BY 1 ORDER BY 2 DESC;

SELECT no_show, no_show_flag, appointment_status, COUNT(*)
FROM appointments GROUP BY 1,2,3 ORDER BY 4 DESC;

SELECT time_of_day, COUNT(*) FROM appointments GROUP BY 1 ORDER BY 2 DESC;

SELECT appointment_type, COUNT(*) FROM appointments GROUP BY 1 ORDER BY 2 DESC;

SELECT appointment_id, COUNT(*) FROM appointments
GROUP BY 1 HAVING COUNT(*) > 1;

SELECT
  COUNT(*) FILTER (WHERE wait_time_minutes IS NULL OR wait_time_minutes = '') AS blank_wait,
  COUNT(*) FILTER (WHERE consultation_duration_min IS NULL OR consultation_duration_min = '') AS blank_duration,
  COUNT(*) FILTER (WHERE patient_satisfaction_score IS NULL OR patient_satisfaction_score = '') AS blank_score
FROM appointments;

SELECT appointment_status,
       COUNT(*) AS total_rows,
       COUNT(*) FILTER (WHERE wait_time_minutes IS NULL OR wait_time_minutes = '') AS blank_wait,
       COUNT(*) FILTER (WHERE patient_satisfaction_score IS NULL OR patient_satisfaction_score = '') AS blank_score
FROM appointments
GROUP BY appointment_status
ORDER BY total_rows DESC;
----------------------------------------------------------------------------------------------
SELECT COUNT(*) AS total_appointments
FROM appointments;

SELECT COUNT(*) AS attended_appointments
FROM appointments
WHERE appointment_status = 'Completed';

SELECT COUNT(*) AS no_show_appointments
FROM appointments
WHERE appointment_status = 'No-Show';


SELECT ROUND(100.0 * COUNT(*)FILTER (WHERE appointment_status = 'No-Show')
/ COUNT(*) FILTER (WHERE appointment_status <> 'Scheduled'), 2) AS no_show_rate_pct
FROM appointments;

-- Q5: No-show rate by gender
SELECT patient_gender,
       COUNT(*) AS appointments,
       COUNT(*) FILTER (WHERE appointment_status = 'No-Show') AS no_shows,
       ROUND(100.0 * COUNT(*) FILTER (WHERE appointment_status = 'No-Show')
             / COUNT(*), 2) AS no_show_rate_pct
FROM appointments
WHERE appointment_status <> 'Scheduled'
GROUP BY patient_gender
ORDER BY no_show_rate_pct DESC;

-- Q6: No-show rate by age group
SELECT age_group,
       COUNT(*) AS appointments,
       COUNT(*) FILTER (WHERE appointment_status = 'No-Show') AS no_shows,
       ROUND(100.0 * COUNT(*) FILTER (WHERE appointment_status = 'No-Show')
             / COUNT(*), 2) AS no_show_rate_pct
FROM appointments
WHERE appointment_status <> 'Scheduled'
GROUP BY age_group
ORDER BY no_show_rate_pct DESC;

-- Q7: No-show rate by neighbourhood (city is used as the neighbourhood)
SELECT city AS neighbourhood,
       COUNT(*) AS appointments,
       COUNT(*) FILTER (WHERE appointment_status = 'No-Show') AS no_shows,
       ROUND(100.0 * COUNT(*) FILTER (WHERE appointment_status = 'No-Show')
             / COUNT(*), 2) AS no_show_rate_pct
FROM appointments
WHERE appointment_status <> 'Scheduled'
GROUP BY city
ORDER BY no_show_rate_pct DESC;

-- Q8: No-show rate by weekday
SELECT appointment_day AS weekday,
       COUNT(*) AS appointments,
       COUNT(*) FILTER (WHERE appointment_status = 'No-Show') AS no_shows,
       ROUND(100.0 * COUNT(*) FILTER (WHERE appointment_status = 'No-Show')
             / COUNT(*), 2) AS no_show_rate_pct
FROM appointments
WHERE appointment_status <> 'Scheduled'
GROUP BY appointment_day
ORDER BY no_show_rate_pct DESC;

-- Q9: Weekdays with the highest appointment volume
SELECT appointment_day AS weekday,
       COUNT(*) AS appointments
FROM appointments
GROUP BY appointment_day
ORDER BY appointments DESC;
-- Q10: Days between booking and appointment vs no-shows
SELECT bucket,
       COUNT(*) AS appointments,
       COUNT(*) FILTER (WHERE appointment_status = 'No-Show') AS no_shows,
       ROUND(100.0 * COUNT(*) FILTER (WHERE appointment_status = 'No-Show')
             / COUNT(*), 2) AS no_show_rate_pct
FROM (
    SELECT appointment_status,
           CASE WHEN lead_days = 0   THEN '1. Same day'
                WHEN lead_days <= 7  THEN '2. 1-7 days'
                WHEN lead_days <= 14 THEN '3. 8-14 days'
                WHEN lead_days <= 30 THEN '4. 15-30 days'
                ELSE '5. Over 30 days' END AS bucket
    FROM (
        SELECT appointment_status,
               NULLIF(booking_lead_days, '')::numeric AS lead_days
        FROM appointments
        WHERE appointment_status <> 'Scheduled'
    ) x
    WHERE lead_days IS NOT NULL
) t
GROUP BY bucket
ORDER BY bucket;

-- Q11 and Q12: No-show rate by reminder type
SELECT reminder_type,
       COUNT(*) AS appointments,
       COUNT(*) FILTER (WHERE appointment_status = 'No-Show') AS no_shows,
       ROUND(100.0 * COUNT(*) FILTER (WHERE appointment_status = 'No-Show')
             / COUNT(*), 2) AS no_show_rate_pct
FROM appointments
WHERE appointment_status <> 'Scheduled'
GROUP BY reminder_type
ORDER BY no_show_rate_pct DESC;

-- Q11: No-show rate among patients who received SMS reminders
SELECT COUNT(*) AS appointments,
       COUNT(*) FILTER (WHERE appointment_status = 'No-Show') AS no_shows,
       ROUND(100.0 * COUNT(*) FILTER (WHERE appointment_status = 'No-Show')
             / COUNT(*), 2) AS no_show_rate_pct
FROM appointments
WHERE appointment_status <> 'Scheduled'
  AND reminder_type ILIKE '%SMS%';


-- Q12: No-show rate among patients who did not receive SMS reminders
SELECT COUNT(*) AS appointments,
       COUNT(*) FILTER (WHERE appointment_status = 'No-Show') AS no_shows,
       ROUND(100.0 * COUNT(*) FILTER (WHERE appointment_status = 'No-Show')
             / COUNT(*), 2) AS no_show_rate_pct
FROM appointments
WHERE appointment_status <> 'Scheduled'
  AND reminder_type = 'No Reminder';

  -- Q13: Age groups with the highest appointment volume
SELECT age_group,
       COUNT(*) AS appointments
FROM appointments
GROUP BY age_group
ORDER BY appointments DESC;

-- Q14: Patients with multiple appointments
SELECT COUNT(*) AS patients_with_multiple_appointments
FROM (
    SELECT patient_id
    FROM appointments
    GROUP BY patient_id
    HAVING COUNT(*) > 1
) t;

-- Q15: Average appointments per patient
SELECT COUNT(DISTINCT patient_id) AS total_patients,
       COUNT(*) AS total_appointments,
       ROUND(COUNT(*)::numeric / COUNT(DISTINCT patient_id), 2) AS avg_appointments_per_patient
FROM appointments;


-- Q16 (count): Number of patients with more than three missed appointments
SELECT COUNT(*) AS patients_with_more_than_3_no_shows
FROM (
    SELECT patient_id
    FROM appointments
    WHERE appointment_status = 'No-Show'
    GROUP BY patient_id
    HAVING COUNT(*) > 3
) t;

-- Q16 (list): Patients with more than three missed appointments
SELECT patient_id,
       COUNT(*) AS missed_appointments
FROM appointments
WHERE appointment_status = 'No-Show'
GROUP BY patient_id
HAVING COUNT(*) > 3
ORDER BY missed_appointments DESC
LIMIT 20;

-- Q17: Monthly appointment trend
SELECT TO_CHAR(appointment_date::date, 'YYYY-MM') AS month,
       COUNT(*) AS appointments,
       COUNT(*) FILTER (WHERE appointment_status = 'No-Show') AS no_shows,
       ROUND(100.0 * COUNT(*) FILTER (WHERE appointment_status = 'No-Show')
             / NULLIF(COUNT(*) FILTER (WHERE appointment_status <> 'Scheduled'), 0), 2) AS no_show_rate_pct
FROM appointments
GROUP BY 1
ORDER BY 1;

-- Q18: Appointment completion rate by neighbourhood (city is used as the neighbourhood)
SELECT city AS neighbourhood,
       COUNT(*) AS appointments,
       COUNT(*) FILTER (WHERE appointment_status = 'Completed') AS completed,
       ROUND(100.0 * COUNT(*) FILTER (WHERE appointment_status = 'Completed')
             / COUNT(*), 2) AS completion_rate_pct
FROM appointments
WHERE appointment_status <> 'Scheduled'
GROUP BY city
ORDER BY completion_rate_pct ASC;

-- Q19: Patient segments with the highest missed appointment count
SELECT age_group,
       patient_gender,
       COUNT(*) FILTER (WHERE appointment_status = 'No-Show') AS missed_appointments,
       ROUND(100.0 * COUNT(*) FILTER (WHERE appointment_status = 'No-Show')
             / COUNT(*), 2) AS no_show_rate_pct
FROM appointments
WHERE appointment_status <> 'Scheduled'
GROUP BY age_group, patient_gender
ORDER BY missed_appointments DESC
LIMIT 10;

-- Q20: Top 10 neighbourhoods needing appointment management improvements
SELECT city AS neighbourhood,
       COUNT(*) AS appointments,
       COUNT(*) FILTER (WHERE appointment_status = 'No-Show') AS no_shows,
       ROUND(100.0 * COUNT(*) FILTER (WHERE appointment_status = 'No-Show')
             / COUNT(*), 2) AS no_show_rate_pct,
       ROUND(100.0 * COUNT(*) FILTER (WHERE appointment_status = 'Completed')
             / COUNT(*), 2) AS completion_rate_pct,
       ROUND(COUNT(*) FILTER (WHERE appointment_status = 'No-Show')
             - COUNT(*) * (SELECT COUNT(*) FILTER (WHERE appointment_status = 'No-Show')::numeric
                                  / COUNT(*)
                           FROM appointments
                           WHERE appointment_status <> 'Scheduled')) AS excess_no_shows
FROM appointments
WHERE appointment_status <> 'Scheduled'
GROUP BY city
ORDER BY excess_no_shows DESC
LIMIT 10;