ui <- dashboardPage(
  skin = "red",
  dashboardHeader(title = "DIG Trial Explorer"),
  
  dashboardSidebar(
    sidebarMenu(
      menuItem("Overview", tabName = "overview", icon = icon("info-circle")),
      menuItem("Baseline Demographics", tabName = "demographics", icon = icon("users")),
      menuItem("Survival Analysis", tabName = "survival", icon = icon("heartbeat")),
      menuItem("Variable Relationships", tabName = "relationships", icon = icon("chart-line")),
      menuItem("Data Table", tabName = "datatable", icon = icon("table"))
    )
  ),
  
  dashboardBody(
    tabItems(
      #TAB 1: OVERVIEW 
      tabItem(
        tabName = "overview",
        fluidRow(
          valueBoxOutput("box_total", width = 3),
          valueBoxOutput("box_digoxin", width = 3),
          valueBoxOutput("box_mortality", width = 3),
          valueBoxOutput("box_followup", width = 3)
        ),
        fluidRow(
          box(
            title = "Hospitalization Breakdown: Placebo vs. Digoxin",
            status = "primary", solidHeader = TRUE, collapsible = TRUE, width = 8,
            plotOutput("hosp_breakdown_plot", height = "380px")
          ),
          box(
            title = "Chart Controls & Key Takeaway",
            status = "info", solidHeader = TRUE, collapsible = TRUE, width = 4,
            radioButtons(
              inputId = "hosp_metric",
              label = "Display Metric:",
              choices = c("Percentage of Patients (%)" = "pct",
                          "Number of Patients (n)" = "count"),
              selected = "pct"
            ),
            selectInput(
              inputId = "hosp_nyha",
              label = "NYHA Functional Class:",
              choices = c("All Classes" = "All", "Class I", "Class II", "Class III", "Class IV"),
              selected = "All"
            ),
            hr(),
            p(strong("Clinical Trade-Off:"),
              "Overall mortality was nearly identical between the 2 groups (35.1% Placebo vs. 34.8% Digoxin), but Digoxin reduced WHF hospitalizations (26.8% vs. 34.7%) with a small rise in Digoxin toxicity (2.0% vs. 0.9%).")
          )
        ),
        fluidRow(
          box(
            title = "About the DIG Trial",
            status = "primary", solidHeader = TRUE, collapsible = TRUE, width = 12,
            p("This dashboard explores clinical data from the DIG randomized clinical trial (6,800 heart failure patients comparing Digoxin against Placebo)."),
            tags$ul(
              tags$li(strong("Baseline Demographics:"), " Compare distributions of age, ejection fraction, BMI, blood pressure, and lab measurements by treatment arm."),
              tags$li(strong("Survival Analysis:"), " Explore survival curves for mortality and the composite death/WHF endpoint."),
              tags$li(strong("Variable Relationships:"), " Examine linear relationships and correlations between continuous clinical variables."),
              tags$li(strong("Data Table:"), " Search and view cleaned patient records.")
            )
            )
          )
        ),
      
      #TAB 2: BASELINE DEMOGRAPHICS
      tabItem(
        tabName = "demographics",
        fluidRow(
          box(
            title = "Controls", status = "primary", solidHeader = TRUE, collapsible = TRUE, width = 3,
            selectInput(
              inputId = "demo_var",
              label = "Select Variable:",
              choices = cont_vars,
              selected = "AGE"
            ),
            radioButtons(
              inputId = "demo_plot_type",
              label = "Plot Type:",
              choices = c("Histogram" = "hist", "Boxplot" = "box"),
              selected = "hist"
            ),
            checkboxGroupInput(
              inputId = "demo_sex",
              label = "Filter by Sex:",
              choices = c("Male", "Female"),
              selected = c("Male", "Female")
            ),
            selectInput(
              inputId = "demo_hyper",
              label = "Hypertension Status:",
              choices = c("All", "Yes", "No"),
              selected = "All"
            )
          ),
          box(
            title = "Distribution by Treatment Group",
            status = "primary", solidHeader = TRUE, collapsible = TRUE, width = 9,
            plotOutput("demo_plot", height = "420px")
          )
        ),
        fluidRow(
          box(
            title = "Summary Statistics",
            status = "info", solidHeader = TRUE, collapsible = TRUE, width = 12,
            tableOutput("demo_summary")
          )
        )
      ),
      
      #TAB 3: SURVIVAL ANALYSIS
      tabItem(
        tabName = "survival",
        fluidRow(
          box(
            title = "Survival Controls", status = "primary", solidHeader = TRUE, 
            collapsible = TRUE, width = 3,
            radioButtons(
              inputId = "surv_endpoint",
              label = "Clinical Result:",
              choices = c("Mortality (DEATH)" = "death",
                          "Death or WHF Hospitalization (DWHF)" = "dwhf"),
              selected = "death"
            ),
            selectInput(
              inputId = "surv_group",
              label = "Filter curves by:",
              choices = c(
                "Overall Cohort" = "1",
                "Treatment Group" = "TRTMT",
                "Treatment + CVD Status" = "TRTMT + CVD",
                "NYHA Functional Class" = "FUNCTCLS",
                "History of Diabetes" = "DIABETES",
                "History of Hypertension" = "HYPERTEN",
                "Previous MI" = "PREVMI",
                "Sex" = "SEX"
              ),
              selected = "TRTMT"
            ),
            sliderInput(
              inputId = "surv_ejf",
              label = "Ejection Fraction Range (%):",
              min = min(dig_df$EJF_PER, na.rm = TRUE),
              max = max(dig_df$EJF_PER, na.rm = TRUE),
              value = c(min(dig_df$EJF_PER, na.rm = TRUE),
                        max(dig_df$EJF_PER, na.rm = TRUE))
            ),
            
          ),
          box(
            title = "Step Curve",
            status = "primary", solidHeader = TRUE, collapsible = TRUE, width = 9,
            plotOutput("surv_plot", height = "440px")
          )
        ),
        fluidRow(
          box(
            title = "Event Summary",
            status = "info", solidHeader = TRUE, collapsible = TRUE, width = 12,
            tableOutput("surv_table")
          )
        )
      ),
      
      #TAB 4: VARIABLE RELATIONSHIPS
      tabItem(
        tabName = "relationships",
        fluidRow(
          box(
            title = "Plot factors", status = "primary", solidHeader = TRUE, 
            collapsible = TRUE, width = 3,
            selectInput(
              inputId = "rel_x",
              label = "X-Axis Variable:",
              choices = cont_vars,
              selected = "DIABP"
            ),
            selectInput(
              inputId = "rel_y",
              label = "Y-Axis Variable:",
              choices = cont_vars,
              selected = "SYSBP"
            ),
            selectInput(
              inputId = "rel_facet",
              label = "Facet Wrap By:",
              choices = c(cat_vars, "None" = "None"),
              selected = "HYPERTEN"
            ),
            checkboxInput(
              inputId = "rel_lm",
              label = "Show Linear Regression Line",
              value = TRUE
            ),
          ),
          box(
            title = "Linear Relationship plot",
            status = "primary", solidHeader = TRUE, collapsible = TRUE, width = 9,
            plotOutput("rel_plot", height = "440px")
          )
        ),
        fluidRow(
          box(
            title = "Correlation table",
            status = "info", solidHeader = TRUE, collapsible = TRUE, width = 12,
            tableOutput("rel_corr_table")
          )
        )
      ),
      
      #TAB 5: DATA TABLE
      tabItem(
        tabName = "datatable",
        fluidRow(
          box(
            title = "Explore DIG Dataset",
            status = "primary", solidHeader = TRUE, collapsible = TRUE, width = 
              12,
            dataTableOutput("raw_table")
          )
        )
      )
    )
  )
)
