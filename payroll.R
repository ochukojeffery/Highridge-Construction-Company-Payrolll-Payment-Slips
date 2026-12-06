# Highridge Construction Payroll
# Ochuko Jeffery Obavbonovbe

NUMBER_OF_WORKERS   <- 400
INCLUDE_BAD_RECORDS <- TRUE
OUTPUT_DIRECTORY    <- "payment_record"
SUM_FILE            <- "payroll_sum.csv"
MINIMUM_SALARY      <- 6000
MAXIMUM_SALARY      <- 40000

FIRST_NAMES <- c("Joshua", "Maureen", "Erhime", "Esiri", "Beulah", "Godbless",
                 "Efosa", "Prince", "Solomon", "Jide", "Efe", "Kevwe",
                 "Ochuko", "Kelechi", "Paula", "Nosa", "Lawson")
LAST_NAMES  <- c("Ademola", "Akoma", "Kalio", "Alambo", "Okuhon", "Obule",
                 "Obas", "Idiake", "Osaru", "Akpe", "Esegbona", "Okene",
                 "Obavbonovbe", "Adeyemi", "Bidemi", "Oghenero", "Nsikak")
GENDER      <- c("Male", "Female")
DEPARTMENT  <- c("HSE", "Security", "Finance", "Operations", "Logistics")

build_employees <- function(n) {
  set.seed(44)
  employees <- data.frame(
    id         = sprintf("EMP%04d", seq_len(n)),
    name       = paste(sample(FIRST_NAMES, n, replace = TRUE),
                       sample(LAST_NAMES, n, replace = TRUE)),
    gender     = sample(GENDER, n, replace = TRUE),
    department = sample(DEPARTMENT, n, replace = TRUE),
    salary     = round(runif(n, MINIMUM_SALARY, MAXIMUM_SALARY), 2),
    stringsAsFactors = FALSE
  )

  if (INCLUDE_BAD_RECORDS) {
    employees <- rbind(employees, data.frame(
      id = sprintf("EMP%04d", n + 1), name = "Bad Salary",
      gender = "Male", department = "Logistics", salary = NA_real_,
      stringsAsFactors = FALSE))
  }
  # Note: as in the Python original, this record is added regardless of
  # INCLUDE_BAD_RECORDS. Move it inside the if-block above if that was unintended.
  employees <- rbind(employees, data.frame(
    id = sprintf("EMP%04d", n + 2), name = "Negative Salary",
    gender = "Female", department = "Finance", salary = -1000,
    stringsAsFactors = FALSE))

  employees
}

main <- function() {
  ok <- tryCatch({
    dir.create(OUTPUT_DIRECTORY, showWarnings = FALSE, recursive = TRUE)
    if (!dir.exists(OUTPUT_DIRECTORY)) stop("directory could not be created")
    TRUE
  }, error = function(err) {
    cat(sprintf("Cannot create output folder '%s': %s\n",
                OUTPUT_DIRECTORY, conditionMessage(err)))
    FALSE
  })
  if (!ok) return(invisible(NULL))

  employees    <- build_employees(NUMBER_OF_WORKERS)
  summary_rows <- list()
  errors       <- character(0)

  for (i in seq_len(nrow(employees))) {
    employee <- employees[i, ]

    result <- tryCatch({
      salary <- suppressWarnings(as.numeric(employee$salary))
      if (is.na(salary)) {
        stop(sprintf("salary is not a valid number, got %s", employee$salary))
      }
      if (salary <= 0) {
        stop(sprintf("salary must be positive, got %s", salary))
      }

      level <- "Standards"
      if (salary > 10000 && salary < 20000) {
        level <- "A1"
      }
      if (salary > 7500 && salary < 30000 && employee$gender == "Female") {
        level <- "A5-F"
      }

      slip <- c(
        strrep("=", 44),
        "                     PAYMENT SLIP",
        strrep("=", 44),
        paste0("Employee ID    :", employee$id),
        paste0("Name           :", employee$name),
        paste0("Gender         :", employee$gender),
        paste0("Employee level :", level),
        strrep("-", 44)
      )
      slip_path <- file.path(OUTPUT_DIRECTORY, paste0(employee$id, ".txt"))
      writeLines(slip, slip_path)

      list(row = data.frame(
        id         = employee$id,
        name       = employee$name,
        gender     = employee$gender,
        department = employee$department,
        level      = level,
        salary     = sprintf("%.2f", salary),
        stringsAsFactors = FALSE
      ), error = NULL)
    }, error = function(err) {
      list(row = NULL,
           error = sprintf("%s (%s): %s", employee$id, employee$name,
                           conditionMessage(err)))
    })

    if (!is.null(result$row)) {
      summary_rows[[length(summary_rows) + 1]] <- result$row
    } else {
      errors <- c(errors, result$error)
    }
  }

  summary_df <- if (length(summary_rows) > 0) {
    do.call(rbind, summary_rows)
  } else {
    data.frame(id = character(), name = character(), gender = character(),
               department = character(), level = character(),
               salary = character(), stringsAsFactors = FALSE)
  }

  written <- tryCatch({
    write.csv(summary_df, SUM_FILE, row.names = FALSE, quote = FALSE,
              fileEncoding = "UTF-8")
    TRUE
  }, error = function(err) {
    cat(sprintf("Cannot write summary file '%s': %s\n",
                SUM_FILE, conditionMessage(err)))
    FALSE
  })
  if (!written) return(invisible(NULL))

  cat(sprintf("Processed %d payment slips into '%s'.\n",
              nrow(summary_df), OUTPUT_DIRECTORY))
  cat(sprintf("Summary written to '%s'.\n", SUM_FILE))

  if (length(errors) > 0) {
    cat(sprintf("\n%d record(s) skipped:\n", length(errors)))
    for (e in errors) cat(sprintf("     -%s\n", e))
  }
}

if (sys.nframe() == 0) {
  main()
}
