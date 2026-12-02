# SQL: HR Data Warehouse (SQL Server)

T-SQL script that builds a small star schema for the HR dataset in a `hr` schema, loads the cleaned CSV files, and runs analysis queries.

## Requirements
- SQL Server (T-SQL, uses `BULK INSERT`)
- The cleaned files from the Python step: `Employee.csv`, `PerformanceRating.csv`, `reviews_before_hire_exceptions.csv`, `employees_without_valid_reviews.csv`, plus the three level files (education, satisfaction, rating)

## Before you run
Change `@DataDir` in the load batch to the folder that holds your CSV files. Then select `@DataDir`, `@opts`, `@sql` and the `BULK INSERT` lines together and execute them in one go.

## What the script does
1. Creates the `hr` schema and drops old objects so it can be re-run
2. Creates staging tables (`stg_*`, all text columns)
3. Loads the CSV files into staging with `BULK INSERT`
4. Creates the dimension tables: `dim_employee`, `dim_date`, `dim_education_level`, `dim_satisfaction_level`, `dim_rating_level`
5. Creates the fact table `fact_performance_review`
6. Creates data-quality tables: `dq_review_before_hire` and `dq_employee_without_valid_review`
7. Fills everything from staging (dimensions first, `dim_date` is generated)
8. Creates views: `vw_review_detail`, `vw_department_kpis`, `vw_attrition_by_job_role`
9. Runs the analysis queries

## Analysis queries
- Payroll analysis by state
- Performance and ratings by department
- `CASE` classification of salary and performance
- Subquery: employees with salary above average
- KPI aggregations

## Schema
Star schema: `fact_performance_review` links to `dim_employee` and `dim_date`, and the level dimensions describe education, satisfaction and rating values.

## How to run
Open the script in SSMS or Azure Data Studio, set `@DataDir`, then run the batches in order.
