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
    per <- round(100 * n_dig / nrow(dig_df), 1)
    valueBox(
      paste0(per, "%"),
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
    
    if (input$hosp_metric == "per") {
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
  
  #TAB 2: BASELINE DEMOGRAPHICS
  
  demo_filtered <- reactive({
    df <- dig_df %>%
      filter(SEX %in% input$demo_sex)
    
    if (input$demo_hyper != "All") {
      df <- df %>% filter(HYPERTEN == input$demo_hyper)
    }
    
    df$selected_var <- df[[input$demo_var]]
    df %>% filter(!is.na(selected_var))
  })
  
  output$demo_plot <- renderPlot({
    df <- demo_filtered()
    if (nrow(df) == 0) return(NULL)
    
    if (input$demo_plot_type == "hist") {
      ggplot(df, aes(x = selected_var, fill = TRTMT)) +
        geom_histogram(alpha = 0.5, position = "identity", bins = 30) +
        scale_fill_manual(values = c("Placebo" = "blue", "Digoxin" = "red")) +
        labs(x = input$demo_var, y = "Number of Patients", fill = "Treatment") +
        theme_light()
    } else {
      ggplot(df, aes(x = TRTMT, y = selected_var, fill = TRTMT)) +
        geom_boxplot(alpha = 0.7) +
        scale_fill_manual(values = c("Placebo" = "blue", "Digoxin" = "red")) +
        labs(x = "Treatment Group", y = input$demo_var, fill = "Treatment") +
        theme_light()
    }
  })
  
  output$demo_summary <- renderTable({
    df <- demo_filtered()
    if (nrow(df) == 0) return(NULL)
    
    df %>%
      group_by(TRTMT) %>%
      summarise(
        N = n(),
        Mean = round(mean(selected_var), 2),
        SD = round(sd(selected_var), 2),
        Median = round(median(selected_var), 2)
      )
  }) 
  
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
    
    legend("bottomright", legend = labels, col = colors, lwd = 2)
  })
  
  output$surv_table <- renderTable({
    df <- surv_filtered()
    if (nrow(df) == 0) return(NULL)
    
    df %>%
      group_by(Group) %>%
      summarise(
        Patients = n(),
        Events = sum(Status == 1),
        Event_Rate_Per = round(mean(Status == 1) * 100, 1),
        Median_Months = median(Time)
      )
  })
   
  #TAB 4: VARIABLE RELATIONSHIPS
  rel_filtered <- reactive({
    df <- dig_df
    df$x_var <- df[[input$rel_x]]
    df$y_var <- df[[input$rel_y]]
    
    if (input$rel_facet != "None") {
      df$facet_var <- df[[input$rel_facet]]
    } else {
      df$facet_var <- "All Patients"
    }
    
    df %>% filter(!is.na(x_var) & !is.na(y_var) & !is.na(TRTMT) & !is.na(facet_var))
  })
  
  output$rel_plot <- renderPlot({
    df <- rel_filtered()
    if (nrow(df) == 0) return(NULL)
    
    plot <- ggplot(df, aes(x = x_var, y = y_var, color = TRTMT)) +
      geom_jitter(alpha = input$rel_alpha) +
      scale_color_manual(values = c("Placebo" = "blue", "Digoxin" = "red")) +
      labs(x = input$rel_x, y = input$rel_y, color = "Treatment") +
      theme_light()
    
    if (input$rel_lm) {
      plot <- plot + geom_smooth(method = "lm", se = FALSE)
    }
    
    if (input$rel_facet != "None") {
      plot <- plot + facet_wrap(~ facet_var)
    }
    
    plot
  })
  
  output$rel_corr_table <- renderTable({
    df <- rel_filtered()
    if (nrow(df) < 3) return(NULL)
    
    df %>%
      group_by(TRTMT, facet_var) %>%
      summarise(
        N = n(),
        Correlation = round(cor(x_var, y_var), 3)
      )
  })
  #TAB 5: DATA TABLE
  
  output$raw_table <- renderDataTable({
    dig_df %>% select(-DEATH_num, -DWHF_num)
  }, options = list(scrollX = TRUE))
  
}