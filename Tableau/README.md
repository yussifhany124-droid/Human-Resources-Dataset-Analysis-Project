# Tableau: HR Attrition Dashboard

Packaged Tableau workbook (`HR_Tableau_Final_Project_(Outlirs)$$`) built on the cleaned HR data: 11 worksheets, 2 dashboards and a story.

## Data
`Employee.csv` from the Python step, shaped into one flat model (HR Employee Model) and saved as an extract inside the package, so it opens as is.

## What is inside
- Four KPI tiles: Attrition, Headcount, Median Salary, Satisfaction
- States (bar), Treemap of headcount by department and role, Heatmap of satisfaction band by department
- Age vs Salary with outliers, Salary vs Attrition against the company rate, Satisfaction trend by review year, Overtime impact
- Dashboard 1: overview. Dashboard 2: deep dive. Plus a Story.
- Parameters: Min Headcount (default 9) and Satisfaction Metric
- Key calculated fields: Attrition Rate, Company Attrition Rate, Satisfaction Index, Salary Band, Tenure Band

## How to open
Open the `.twbx` in Tableau Desktop 2018.1 or later, or publish it to Tableau Public.
