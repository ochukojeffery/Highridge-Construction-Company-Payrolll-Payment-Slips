import csv
import os
import random
# Highridge Construction Payroll
# Ochuko Jeffery Obavbonovbe

NUMBER_OF_WORKERS = 400
INCLUDE_BAD_RECORDS = True
OUTPUT_DIRECTORY = "payment_record"
SUM_FILE = "payroll_sum.csv"
MINUMUM_SALARY, MAXIMUM_SALARY = 6000, 40000
FIRST_NAMES = ["Joshua", "Maureen", "Erhime", "Esiri", "Beulah", "Godbless", "Efosa", "Prince", "Solomon","Jide", "Efe", "Kevwe", "Ochuko", "Kelechi", "Paula", "Nosa", "Lawson"]
LAST_NAMES = ["Ademola", "Akoma", "Kalio", "Alambo", "Okuhon", "Obule", "Obas", "Idiake", "Osaru","Akpe", "Esegbona", "Okene", "Obavbonovbe", "Adeyemi", "Bidemi", "Oghenero", "Nsikak"]
GENDER = ["Male", "Female"]
DEPARTMENT = ["HSE" , "Security", "Finance", "Operations", "Logistics"]
def build_employees(n):
    random.seed(44)
    employees =[]
    for i in range(1, n + 1):
        employees.append({
            "id": f"EMP{i:04d}",
            "name": f"{random.choice(FIRST_NAMES)} {random.choice(LAST_NAMES)}",
            "gender": random.choice(GENDER),
            "department": random.choice(DEPARTMENT),
            "salary": round(random.uniform(MINUMUM_SALARY, MAXIMUM_SALARY), 2),  
        })
    if INCLUDE_BAD_RECORDS:
       employees.append({"id": f"EMP{n + 1:04d}", "name": "Bad Salary",
                              "gender": "Male", "department": "Logistics", "salary": None})
    employees.append({"id": f"EMP{n + 2:04d}", "name": "Negative Salary",
                              "gender": "Female", "department": "Finance", "salary": -1000})
    
    return employees

def main():
    try:
        os.makedirs(OUTPUT_DIRECTORY, exist_ok=True)
    except OSError as err:
        print(f"Cannot output folder '{OUTPUT_DIRECTORY}': {err}")
        return
    employees = build_employees(NUMBER_OF_WORKERS)
    summary_rows = []
    errors = []
    for employee in employees:
        try:
            salary = float(employee["salary"])
            if salary <= 0:
                raise ValueError(f"salary must be positive, got{salary}")

            level = "Standards"
            if 10000 < salary < 20000:
                level = "A1"
            if 7500 < salary < 30000 and employee["gender"] =="Female":
                level = "A5-F"

            slip = (
                "=" *44 +"\n"
                "                     PAYMENT SLIP\n"
                + "=" *44 +"\n"
                f"Employee ID    :{employee['id']}\n"
                f"Name           :{employee['name']}\n"
                f"Gender         :{employee['gender']}\n"
                f"Employee level :{level}\n"
                + "-" *44 +"\n"
                  )
            slip_path = os.path.join(OUTPUT_DIRECTORY, f"{employee['id']}.txt")
            with open(slip_path, "w", encoding="utf-8") as f:
                  f.write(slip)       

            summary_rows.append({
                  "id": employee["id"],
                  "name": employee["name"],
                  "gender": employee["gender"],
                  "department": employee["department"],
                  "level": level,
                  "salary": f"{salary:.2f}", 
            })
        except (ValueError, TypeError) as err:
                 errors.append(f"{employee['id']} ({employee['name']}): {err}")
        except OSError as err:
                errors.append(f"{employee['id']}: could not write slip: {err}")
    try:
     with open(SUM_FILE, "w", newline="", encoding="utf-8") as f:
          writer = csv.DictWriter(
             f, fieldnames=["id", "name", "gender", "department", "level", "salary"])
          writer.writeheader()
          writer.writerows(summary_rows)
    except OSError as err:
        print(f"Cannot write summary file '{SUM_FILE}': {err}")
        return
    print(f"Processed {len(summary_rows)} payment slips into '{OUTPUT_DIRECTORY}'.")
    print(f"Summary written to '{SUM_FILE}'.")
    if errors:
        print(f"\n{len(errors)} record(s) skipped:")
        for e in errors:
           print(f"     -{e}")

if __name__ == "__main__":
      main()