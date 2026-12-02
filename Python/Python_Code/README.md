# Python: HR Data Cleaning

Cleans the five HR source files with **pandas** and **numpy** and writes cleaned copies plus a report. The source files are not changed, and nothing is permanently deleted.

## Files
- `clean_hr_data_$$.ipynb`: the cleaning notebook (9 steps, run the cells from top to bottom)
- `cleaning_report.json`: summary of what the cleaning found

## Input
Put the notebook next to a `Data_Set_HR` folder (or change `SOURCE_DIR` in the Settings cell). It reads:
`EducationLevel.csv`, `Employee.csv`, `PerformanceRating.csv`, `RatingLevel.csv`, `SatisfiedLevel.csv`

## What the notebook does
1. Imports the libraries (pandas, numpy)
2. Sets the input and output folders
3. Loads the CSVs, trims column names and text, turns blank cells into NaN, removes exact duplicate rows
4. Fixes dates: `HireDate` as YYYY-MM-DD, `ReviewDate` as M/D/YYYY (or YYYY-MM-DD). Anything else is flagged as invalid
5. Checks that `EmployeeID` is unique
6. Labels every review as `clean`, `before_hire` (review date earlier than hire date), `invalid_date` or `unknown_employee`
7. Finds employees with no valid review
8. Saves the cleaned files
9. Writes the cleaning report

## Output (in `Data_Set_HR/cleaned_output`)
- Cleaned versions of the 5 input files (`PerformanceRating.csv` keeps only clean reviews). Dates are written as YYYY-MM-DD
- `reviews_before_hire_exceptions.csv`: reviews dated before the hire date, with a `DataIssue` column
- `employees_without_valid_reviews.csv`
- `invalid_review_dates_exceptions.csv` and `unknown_employee_exceptions.csv` (only created if such rows exist)
- `cleaning_report.json`

## Results
| Check | Result |
|-------|--------|
| Employees | 1,470 |
| Performance reviews | 6,709 |
| Clean reviews written | 5,568 |
| Reviews dated before hire date (set aside) | 1,141 |
| Invalid or blank review dates | 0 |
| Reviews with unknown employee ID | 0 |
| Employees with no valid review | 253 |
| Exact duplicate rows | 0 |
| Duplicate EmployeeIDs | none |

## How to run
Extract the project folder first (do not open the notebook from inside a ZIP), open the notebook in Jupyter or VS Code, and choose Run All.

Requires Python 3 with pandas and numpy.
