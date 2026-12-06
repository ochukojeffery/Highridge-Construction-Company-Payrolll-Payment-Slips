Highridge Construction Payroll
A Python script that generates sample payroll data for Highridge Construction. It creates a set of employee records, assigns each employee a level, writes an individual payment slip for every valid employee, and produces a CSV summary of all processed records. Invalid records are skipped and reported instead of crashing the program.
Author: Ochuko Jeffery Obavbonovbe
---
Features
Generates 400 random employees (ID, name, gender, department, salary)
Produces one payment slip (`.txt`) per valid employee
Writes a summary file (`payroll_sum.csv`) of all processed employees
Assigns an employee level based on salary and gender
Deliberately includes bad records to demonstrate error handling
Reports skipped records at the end of the run
Reproducible output (fixed random seed)
Requirements
Python 3.6 or later (uses f-strings)
No third-party packages; only the standard library (`csv`, `os`, `random`)
Usage
```bash
python payroll.py
```
Run the command from the folder containing `payroll.py`. The output folder and summary file are created in that same location.
Configuration
Settings are constants at the top of `payroll.py`:
Constant	Default	Description
`NUMBER_OF_WORKERS`	`400`	Number of random employees to generate
`INCLUDE_BAD_RECORDS`	`True`	Adds a deliberately invalid record (missing salary) for testing error handling
`OUTPUT_DIRECTORY`	`"payment_record"`	Folder where payment slips are saved
`SUM_FILE`	`"payroll_sum.csv"`	Name of the summary CSV file
`MINUMUM_SALARY`, `MAXIMUM_SALARY`	`6000`, `40000`	Range for randomly generated salaries
`FIRST_NAMES`, `LAST_NAMES`	name lists	Pools used to build employee names
`GENDER`	`Male`, `Female`	Gender options
`DEPARTMENT`	`HSE`, `Security`, `Finance`, `Operations`, `Logistics`	Department options
How It Works
Build employees (`build_employees`): seeds the random generator (`44`) so results are the same on every run, then creates employees with IDs `EMP0001`, `EMP0002`, and so on, with a random name, gender, department and salary (rounded to 2 decimal places). Bad records are appended at the end.
Validate salary: each salary is converted to a float. Missing (`None`) or non-positive salaries are rejected.
Assign level: see the table below.
Write payment slip: a text file named after the employee ID is saved in the output folder.
Write summary: all successfully processed employees are written to `payroll_sum.csv`.
Report: the script prints how many slips were produced and lists any skipped records.
Employee Levels
Level	Condition
`Standards`	Default level
`A1`	Salary is above 10,000 and below 20,000
`A5-F`	Employee is Female and salary is above 7,500 and below 30,000 (takes priority over `A1`)
Output
Payment slips
Saved as `payment_record/EMP0001.txt`, `payment_record/EMP0002.txt`, and so on. Each slip contains:
```
============================================
                     PAYMENT SLIP
============================================
Employee ID    :EMP0001
Name           :<employee name>
Gender         :<gender>
Employee level :<level>
--------------------------------------------
```
Summary file
`payroll_sum.csv` contains one row per processed employee with the columns:
```
id, name, gender, department, level, salary
```
Console output
```
Processed <n> payment slips into 'payment_record'.
Summary written to 'payroll_sum.csv'.

<n> record(s) skipped:
     -EMP0401 (Bad Salary): ...
     -EMP0402 (Negative Salary): salary must be positive, got-1000.0
```
Error Handling
Output folder cannot be created: the script prints a message and exits.
Invalid salary (missing or not greater than zero): the record is skipped and listed in the final report.
Slip cannot be written: the record is skipped and reported.
Summary file cannot be written: the script prints a message and exits.
Test Records
Two intentionally invalid employees are appended to the data to test error handling:
ID	Name	Problem
`EMP0401`	Bad Salary	Salary is missing (`None`); only added when `INCLUDE_BAD_RECORDS = True`
`EMP0402`	Negative Salary	Salary is `-1000`
Both are skipped, so a default run produces 400 payment slips and reports 2 skipped records. Note that in the current code the "Negative Salary" record is added regardless of the `INCLUDE_BAD_RECORDS` setting.
Project Structure
```
.
├── payroll.py          # Main script
├── payroll_sum.csv     # Generated summary (after running)
└── payment_record/     # Generated payment slips (after running)
    ├── EMP0001.txt
    ├── EMP0002.txt
    └── ...
```
