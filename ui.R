ui <- dashboardPage(
  skin = "red",
  dashboardHeader(title = "DIG Trial Explorer"),
  
  # PART 1: Sidebar menu buttons
  dashboardSidebar(
    sidebarMenu(
      menuItem("Overview", tabName = "overview", icon = icon("info-circle")),
      menuItem("Baseline Demographics", tabName = "demographics", icon = icon("users")),
      menuItem("Survival Analysis", tabName = "survival", icon = icon("heartbeat")),
      menuItem("Variable Relationships", tabName = "relationships", icon = icon("chart-line")),
      menuItem("Data Table", tabName = "datatable", icon = icon("table"))
    )
  ),
  
  # PART 2: Tab page containers (each partner edits only their own tabItem)
  dashboardBody(
    tabItems(
      
      # --- TAB 1: OVERVIEW (Partner A) ---
      tabItem(
        tabName = "overview",
        h2("Overview Tab - Coming Soon")
      ),
      
      # --- TAB 2: BASELINE DEMOGRAPHICS (Partner A) ---
      tabItem(
        tabName = "demographics",
        h2("Baseline Demographics - Coming Soon")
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
      
      # --- TAB 4: VARIABLE RELATIONSHIPS (Partner B) ---
      tabItem(
        tabName = "relationships",
        h2("Variable Relationships - Coming Soon")
      ),
      
      # --- TAB 5: DATA TABLE (Partner A) ---
      tabItem(
        tabName = "datatable",
        h2("Data Table - Coming Soon")
      )
      
    )
  )
)
