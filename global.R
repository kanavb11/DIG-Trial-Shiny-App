library(shiny)
library(shinydashboard)
library(dplyr)
library(tidyr)
library(ggplot2)
library(survival)
library(DT)

dig_raw <- read.csv("DIG.csv")

dig_df <- dig_raw %>%
  select(
    ID, TRTMT, AGE, SEX, RACE, BMI, EJF_PER, HEARTRTE,
    SYSBP, DIABP, CREAT, KLEVEL, CHFDUR, FUNCTCLS,
    HYPERTEN, DIABETES, PREVMI, ANGINA, ACEINHIB, DIURET,
    CVD, WHF, DIG, HOSP, NHOSP, HOSPDAYS,
    DEATH, DEATHDAY, DWHF, DWHFDAYS
  ) %>%
  mutate(KLEVEL = ifelse(KLEVEL > 20, NA, KLEVEL),
    
    TRTMT    = factor(TRTMT, levels = c(0, 1), labels = c("Placebo", "Digoxin")),
    SEX      = factor(SEX, levels = c(1, 2), labels = c("Male", "Female")),
    RACE     = factor(RACE, levels = c(1, 2), labels = c("White", "Nonwhite")),
    FUNCTCLS = factor(FUNCTCLS, levels = c(1, 2, 3, 4),
                      labels = c("Class I", "Class II", "Class III", "Class IV")),
    HYPERTEN = factor(HYPERTEN, levels = c(0, 1), labels = c("No", "Yes")),
    DIABETES = factor(DIABETES, levels = c(0, 1), labels = c("No", "Yes")),
    PREVMI   = factor(PREVMI, levels = c(0, 1), labels = c("No", "Yes")),
    ANGINA   = factor(ANGINA, levels = c(0, 1), labels = c("No", "Yes")),
    ACEINHIB = factor(ACEINHIB, levels = c(0, 1), labels = c("No", "Yes")),
    DIURET   = factor(DIURET, levels = c(0, 1), labels = c("No", "Yes")),
    CVD      = factor(CVD, levels = c(0, 1), labels = c("No", "Yes")),
    WHF      = factor(WHF, levels = c(0, 1), labels = c("No", "Yes")),
    DIG      = factor(DIG, levels = c(0, 1), labels = c("No", "Yes")),
    HOSP     = factor(HOSP, levels = c(0, 1), labels = c("No", "Yes")),
    
    DEATH_num  = as.numeric(DEATH),
    DEATH      = factor(DEATH, levels = c(0, 1), labels = c("Alive", "Death")),
    Month      = round(DEATHDAY / 30),
    
    DWHF_num   = as.numeric(DWHF),
    DWHF       = factor(DWHF, levels = c(0, 1),
                        labels = c("No Event", "Death / WHF Hosp")),
    DWHF_Month = round(DWHFDAYS / 30)
  )

cont_vari <- c(
  "Age (years)" = "AGE",
  "Ejection Fraction (%)" = "EJF_PER",
  "Body Mass Index (BMI)" = "BMI",
  "Heart Rate (bpm)" = "HEARTRTE",
  "Systolic BP (mmHg)" = "SYSBP",
  "Diastolic BP (mmHg)" = "DIABP",
  "Serum Creatinine (mg/dL)" = "CREAT",
  "Serum Potassium (mEq/L)" = "KLEVEL",
  "CHF Duration (Months)" = "CHFDUR",
  "Total Hospitalizations" = "NHOSP",
  "Follow-up Time (Months)" = "Month"
)

cat_vari <- c(
  "NYHA Functional Class" = "FUNCTCLS",
  "History of Hypertension" = "HYPERTEN",
  "History of Diabetes" = "DIABETES",
  "Previous Myocardial Infarction" = "PREVMI",
  "Sex" = "SEX",
  "Race" = "RACE",
  "CVD Hospitalization" = "CVD",
  "Worsening Heart Failure (WHF)" = "WHF"
)