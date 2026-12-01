 server <- function(input, output, session) {
  
  # --- TAB 1: OVERVIEW (Partner A) ---
  
  # --- TAB 2: BASELINE DEMOGRAPHICS (Partner A) ---
   
   #TAB 3: SURVIVAL ANALYSIS
surv_filtered <- reactive({
    df <- dig_df %>%
      filter(EJF_PER >= input$surv_ejf[1] & EJF_PER <= input$surv_ejf[2])
    
    if (input$surv_endpoint == "death") {
      df$Time <- df$Month
      df$Status <- df$DEATH_num
    } else {
      df$Time <- df$DWHF_Month
      df$Status <- df$DWHF_num
    }
    
    if (input$surv_group == "1") {
      df$Group <- "Overall"
    } else if (input$surv_group == "TRTMT + CVD") {
      df <- df %>% filter(!is.na(TRTMT) & !is.na(CVD))
      df$Group <- paste(df$TRTMT, "- CVD:", df$CVD)
    } else {
      df$Group <- df[[input$surv_group]]
    }
    
    df %>% filter(!is.na(Time) & !is.na(Status) & !is.na(Group))
  })
  
  output$surv_plot <- renderPlot({
    df <- surv_filtered()
    if (nrow(df) == 0) return(NULL)
    
    fit <- survfit(Surv(Time, Status) ~ Group, data = df)
    colors <- c("blue", "red", "green", "purple")
    labels <- levels(factor(df$Group))
    
    plot(fit,
         col = colors,
         lwd = 2,
         ylim = c(0, 1),
         xlab = "Follow-Up Time (Months)",
         ylab = "Survival Probability",
         main = "Survival Curve")
    
    legend("bottomright", legend = labels, col = colors[1:length(labels)], lwd = 2)
  })
  
  output$surv_table <- renderTable({
    df <- surv_filtered()
    if (nrow(df) == 0) return(NULL)
    
    df %>%
      group_by(Group) %>%
      summarise(
        Patients = n(),
        Events = sum(Status == 1),
        Event_Rate_Pct = round(mean(Status == 1) * 100, 1),
        Median_Months = median(Time)
      )
  })
   
  # --- TAB 4: VARIABLE RELATIONSHIPS (Partner B) ---
  
  # --- TAB 5: DATA TABLE (Partner A) ---
  
}