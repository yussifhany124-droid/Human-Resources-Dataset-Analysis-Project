# Power BI Dashboard

Interactive HR analytics dashboard built in Power BI. It answers key business questions about employee attrition, performance, satisfaction and compensation.

**File:** `HR_Dashboard_Final_Project_(Outlirs)$$.pbix` (open with Power BI Desktop)

## Data
Five tables: Employee, PerformanceRating, RatingLevel, SatisfiedLevel and EducationLevel, cleaned in Python and related in the Power BI data model. Salary is treated as an annual amount.

## Pages

### 1. Home
Landing page of the report.

### 2. Executive Overview
High-level snapshot of the workforce.
- KPI cards: Total Employees, Attrition Count, Attrition (% of all), Avg Salary, Avg Tenure, Avg Age
- Employees by Gender, Employees by Department, Employees by State (% of all)
- Filters: Department, Gender, State

### 3. Attrition Analysis
Who leaves and why.
- KPI cards: Attrition Count, Attrition (% of all), Overtime Attrition (% of OT), Avg Tenure of Leavers
- Attrition by Job Role, Department, OverTime, Tenure, Business Travel and Age Group
- Attrition Rate by Distance Group (% of group who left)
- Marital Status (% of leavers)
- Filters: Department, Gender, State

### 4. Performance & Satisfaction
How employees rate their work and how managers rate them.
- KPI cards: Avg Job Satisfaction, Avg WLB, Avg Self Rating, Avg Manager Rating, Training Utilization
- Average Satisfaction by Type (bullet chart)
- Self vs Manager Rating by Department
- Manager Rating Distribution
- Trends Over Time
- Filters: Department, Gender, State

### 5. Compensation & Career
Pay and career progression.
- KPI cards: Avg Salary, Highest Dept Avg Salary, Max Salary, Avg Years Since Promotion
- Avg Salary by Gender, Education Level and Job Role
- Salary vs Tenure
- Attrition by Years Since Last Promotion
- Filters: Department, Gender, Education Level

## Notes
All pages use slicers, so every chart on a page updates when a filter is selected.
