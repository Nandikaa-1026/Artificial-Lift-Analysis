# Oil and Gas Well Production Analysis

## Overview
This project focuses on analyzing oil and gas well production data using SQL. The analysis evaluates overall wellbore performance, tracks time-series production trends, monitors downhole equipment health, and automatically flags sudden production anomalies. 

## Files in this Project
* **`Dataset.xlsx - Sheet1.csv`**: The primary dataset containing daily production metrics for multiple wellbores (e.g., 15/9-F-12, 15/9-F-14). Metrics include intake pressure, motor temperature, oil volume, water volume, and average choke size. *(Note: The SQL script references this file locally as `Dataset_AL.csv`)*.
* **`SQL Analysis.sql`**: A MySQL script containing the schema definition, data ingestion routine, and structured analytical queries. 
* **`Analysis.jpg`**: A visual dashboard/graphical representation summarizing the key insights and trends derived from the SQL analysis.

## Key Analytics and Insights
The `SQL Analysis.sql` script executes several essential petroleum engineering and data analysis workflows:

1. **Overall Production Summary**: Aggregates the total active days, lifetime oil and water volumes, and average intake pressures for each specific wellbore.
2. **Monthly Trend Analysis**: Groups data temporally to monitor how average production metrics shift on a month-by-month basis.
3. **Anomaly Detection**: Utilizes SQL window functions (`LAG`) to compare daily production rates and isolate instances where oil production drops suddenly (by more than 20% day-over-day).
4. **Equipment Health Monitoring**: Categorizes Electrical Submersible Pump (ESP) or motor temperatures into defined states (Cool, Normal, Hot) to track operating days under different thermal conditions.

## Prerequisites
* **Database**: MySQL Server (Script uses specific MySQL syntax like `SET FOREIGN_KEY_CHECKS` and `LOAD DATA INFILE`).
* **Client**: MySQL Workbench, DBeaver, or any compatible SQL IDE.

## Setup and Execution
1. **Prepare the Data**: Ensure the provided CSV file is saved locally. You may want to rename it to `Dataset_AL.csv` to match the script.
2. **Configure the Path**: Open `SQL Analysis.sql`. Locate the `LOAD DATA INFILE` command on line 9. Update the file path `"C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Dataset_AL.csv"` to point to the exact local directory where you saved the CSV file. Note that MySQL may require the file to be placed in its secure `Uploads` folder depending on your `secure_file_priv` settings.
3. **Run the Script**: Execute the script in your SQL environment. The script will automatically:
   * Select/Create the `Petro` database.
   * Build the `data_AL` table.
   * Load the data from the CSV.
   * Output the results for all analytical queries.