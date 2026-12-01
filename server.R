server <- function(input, output, session) {
  
  #TAB 1: OVERVIEW
  
  output$box_total <- renderValueBox({
    valueBox(
      nrow(dig_df),
      "Total Trial Patients",
      icon = icon("users"),
      color = "blue"
    )
  })
  
  output$box_digoxin <- renderValueBox({
    n_dig <- sum(dig_df$TRTMT == "Digoxin", na.rm = TRUE)
    pct <- round(100 * n_dig / nrow(dig_df), 1)
    valueBox(
      paste0(pct, "%"),
      paste0("Digoxin Arm (n = ", n_dig, ")"),
      icon = icon("medkit"),
      color = "olive"
    )
  })
  
  output$box_mortality <- renderValueBox({
    mort <- round(100 * mean(dig_df$DEATH_num, na.rm = TRUE), 1)
    valueBox(
      paste0(mort, "%"),
      "Overall Mortality Rate",
      icon = icon("heartbeat"),
      color = "red"
    )
  })
  
  output$box_followup <- renderValueBox({
    med_m <- median(dig_df$Month, na.rm = TRUE)
    valueBox(
      paste(med_m, "Months"),
      "Median Follow-Up Time",
      icon = icon("calendar"),
      color = "purple"
    )
  })
  
  output$hosp_breakdown_plot <- renderPlot({
    df <- dig_df
    if (input$hosp_nyha != "All") {
      df <- df %>% filter(FUNCTCLS == input$hosp_nyha)
    }
    
    hosp_summary <- df %>%
      select(TRTMT, HOSP, CVD, WHF, DIG) %>%
      gather(key = "Cause", value = "Status", HOSP, CVD, WHF, DIG) %>%
      group_by(TRTMT, Cause) %>%
      summarise(
        Count = sum(Status == "Yes", na.rm = TRUE),
        Percent = mean(Status == "Yes", na.rm = TRUE) * 100
      )
    
    if (input$hosp_metric == "pct") {
      hosp_summary$Value <- hosp_summary$Percent
      y_label <- "Patients Hospitalized (%)"
    } else {
      hosp_summary$Value <- hosp_summary$Count
      y_label <- "Number of Patients"
    }
    
    ggplot(hosp_summary, aes(x = Cause, y = Value, fill = TRTMT)) +
      geom_col(position = "dodge") +
      scale_fill_manual(values = c("Placebo" = "blue", "Digoxin" = "red")) +
      labs(x = "Hospitalization Type", y = y_label, fill = "Treatment Group") +
      theme_light()
  })
  
  # --- TAB 2: BASELINE DEMOGRAPHICS (Partner A) ---
  
  # --- TAB 3: SURVIVAL ANALYSIS (Partner B) ---
  
  # --- TAB 4: VARIABLE RELATIONSHIPS (Partner B) ---
  
  # --- TAB 5: DATA TABLE (Partner A) ---
  
}