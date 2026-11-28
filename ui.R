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
      
      # --- TAB 3: SURVIVAL ANALYSIS (Partner B) ---
      tabItem(
        tabName = "survival",
        h2("Survival Analysis - Coming Soon")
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
