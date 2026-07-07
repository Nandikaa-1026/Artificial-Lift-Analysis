use Petro;
create table data_AL(
Date DATE, Wellbore_Name VARCHAR(20),Intake_Pressure FLOAT,Intake_Pressure_PSI FLOAT,Motor_Temperature FLOAT,
Motor_Temperature_F FLOAT,Bore_Oil_Vol INT,Bore_Water_vol INT,Total_Liquid_Rate FLOAT,Avg_Choke_Size FLOAT
);

SET FOREIGN_KEY_CHECKS = 0;
SET sql_mode = '';
LOAD DATA INFILE "C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Dataset_AL.csv"
INTO TABLE data_AL
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. Overall Production Summary per Well
SELECT 
    Wellbore_Name,
    MIN(Date) AS start_date,
    MAX(Date) AS end_date,
    COUNT(Date) AS total_active_days,
    SUM(CAST(REPLACE(Bore_Oil_Vol, ',', '') AS FLOAT)) AS total_oil_volume,
    SUM(CAST(REPLACE(Bore_Water_vol, ',', '') AS FLOAT)) AS total_water_volume,
    AVG(Intake_Pressure_PSI) AS avg_intake_pressure_psi
FROM 
    data_AL
GROUP BY 
    Wellbore_Name
ORDER BY 
    total_oil_volume DESC;
    
-- 2. Monthly Production Trend Analysis
SELECT 
    Wellbore_Name,
    SUBSTR(Date, 1, 7) AS production_month,
    AVG(CAST(REPLACE(Bore_Oil_Vol, ',', '') AS FLOAT)) AS avg_daily_oil,
    AVG(CAST(REPLACE(Bore_Water_vol, ',', '') AS FLOAT)) AS avg_daily_water,
    AVG(Total_Liquid_Rate) AS avg_total_liquid_rate
FROM 
    data_AL
GROUP BY 
    Wellbore_Name, 
    SUBSTR(Date, 1, 7)
ORDER BY 
    Wellbore_Name, 
    production_month;
    
-- 3. Identifying Peak Performance Days
SELECT 
    Date,
    Wellbore_Name,
    Total_Liquid_Rate,
    CAST(REPLACE(Bore_Oil_Vol, ',', '') AS FLOAT) AS oil_volume,
    Avg_Choke_Size,
    Intake_Pressure_PSI,
    Motor_Temperature_F
FROM 
    data_AL
ORDER BY 
    Total_Liquid_Rate DESC
LIMIT 10;

-- 4. Choke Size & Pressure Relationship (Categorical Analysis)
SELECT 
    CASE 
        WHEN Avg_Choke_Size < 20 THEN '1. Low Choke (0-20)'
        WHEN Avg_Choke_Size BETWEEN 20 AND 40 THEN '2. Medium Choke (20-40)'
        WHEN Avg_Choke_Size > 40 THEN '3. High Choke (40+)'
        ELSE 'Unknown'
    END AS choke_category,
    COUNT(*) AS days_in_category,
    AVG(Intake_Pressure_PSI) AS avg_intake_pressure,
    AVG(CAST(REPLACE(Bore_Oil_Vol, ',', '') AS FLOAT)) AS avg_oil_volume,
    AVG(Total_Liquid_Rate) AS avg_liquid_rate
FROM 
    data_AL
WHERE 
    Avg_Choke_Size IS NOT NULL
GROUP BY 
    CASE 
        WHEN Avg_Choke_Size < 20 THEN '1. Low Choke (0-20)'
        WHEN Avg_Choke_Size BETWEEN 20 AND 40 THEN '2. Medium Choke (20-40)'
        WHEN Avg_Choke_Size > 40 THEN '3. High Choke (40+)'
        ELSE 'Unknown'
    END
ORDER BY 
    choke_category;

-- 5. Water Cut (Water-to-Liquid Ratio) Calculation
SELECT 
    Date,
    Wellbore_Name,
    CAST(REPLACE(Bore_Oil_Vol, ',', '') AS FLOAT) AS oil_volume,
    CAST(REPLACE(Bore_Water_vol, ',', '') AS FLOAT) AS water_volume,
    Total_Liquid_Rate,
    -- Calculating Water Cut Percentage
    (CAST(REPLACE(Bore_Water_vol, ',', '') AS FLOAT) / 
     NULLIF(Total_Liquid_Rate, 0)) * 100 AS water_cut_percentage
FROM 
    data_AL
WHERE 
    Total_Liquid_Rate > 0 -- Prevents division by zero errors
ORDER BY 
    Date ASC;

-- 6. Identifying Anomalies: Finding Sudden Production Drops
WITH DailyProd AS (
    SELECT 
        Date,
        Wellbore_Name,
        CAST(REPLACE(Bore_Oil_Vol, ',', '') AS FLOAT) AS oil_volume,
        LAG(CAST(REPLACE(Bore_Oil_Vol, ',', '') AS FLOAT)) OVER (
            PARTITION BY Wellbore_Name ORDER BY Date
        ) AS prev_day_oil
    FROM 
        data_AL
)
SELECT 
    Date,
    Wellbore_Name,
    oil_volume,
    prev_day_oil,
    ((oil_volume - prev_day_oil) / NULLIF(prev_day_oil, 0)) * 100 AS pct_change
FROM 
    DailyProd
WHERE 
    ((oil_volume - prev_day_oil) / NULLIF(prev_day_oil, 0)) < -0.20 
ORDER BY 
    pct_change ASC;

-- 7. Equipment Health: Motor Temperature Analysis
SELECT 
    CASE 
        WHEN Motor_Temperature_F < 200 THEN '1. Cool (< 200°F)'
        WHEN Motor_Temperature_F BETWEEN 200 AND 230 THEN '2. Normal (200°F - 230°F)'
        WHEN Motor_Temperature_F > 230 THEN '3. Hot (> 230°F)'
        ELSE 'Unknown'
    END AS temp_state,
    COUNT(*) AS operating_days,
    AVG(Intake_Pressure_PSI) AS avg_intake_pressure,
    AVG(Total_Liquid_Rate) AS avg_liquid_rate
FROM 
    data_AL
WHERE 
    Motor_Temperature_F IS NOT NULL
GROUP BY 
    CASE 
        WHEN Motor_Temperature_F < 200 THEN '1. Cool (< 200°F)'
        WHEN Motor_Temperature_F BETWEEN 200 AND 230 THEN '2. Normal (200°F - 230°F)'
        WHEN Motor_Temperature_F > 230 THEN '3. Hot (> 230°F)'
        ELSE 'Unknown'
    END
ORDER BY 
    temp_state;