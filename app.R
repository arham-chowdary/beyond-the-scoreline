# ============================================================
# Beyond the Scoreline
# ============================================================


# ------------------------------------------------------------
# PACKAGES
# ------------------------------------------------------------

library(shiny)
library(readr)
library(dplyr)
library(tidyr)
library(ggplot2)
library(plotly)


# ------------------------------------------------------------
# LOAD LOCAL SUBMITTED DATA
# ------------------------------------------------------------

team_data <- read_csv(
  "data/team_season_final.csv",
  show_col_types = FALSE
)

player_data <- read_csv(
  "data/player_season_final.csv",
  show_col_types = FALSE
) %>%
  mutate(
    ucl_participation_flag =
      tolower(trimws(as.character(ucl_participation))) %in%
      c("yes", "true", "1"),
    
    per90_eligible_flag =
      tolower(trimws(as.character(per90_eligible))) %in%
      c("yes", "true", "1")
  )


# ------------------------------------------------------------
# HELPER FUNCTIONS
# ------------------------------------------------------------

z_score <- function(x) {
  
  s <- sd(x, na.rm = TRUE)
  
  if (is.na(s) || s == 0) {
    return(rep(0, length(x)))
  }
  
  (x - mean(x, na.rm = TRUE)) / s
}


safe_cor <- function(x, y) {
  
  ok <- complete.cases(x, y)
  
  if (sum(ok) < 3) {
    return(NA_real_)
  }
  
  suppressWarnings(
    cor(
      x[ok],
      y[ok],
      method = "spearman"
    )
  )
}


format_rho <- function(x) {
  
  if (is.na(x)) {
    return("Not available")
  }
  
  sprintf("%.2f", x)
}


# ------------------------------------------------------------
# UI
# ------------------------------------------------------------

ui <- fluidPage(
  
  tags$head(
    
    tags$style(
      HTML("

      body {
        background-color: #f5f7fa;
        font-family: Arial, sans-serif;
        color: #202124;
      }

      .container-fluid {
        max-width: 1550px;
        padding-left: 24px;
        padding-right: 24px;
      }

      .hero {
        background: white;
        border-radius: 16px;
        padding: 24px 30px;
        margin-top: 18px;
        margin-bottom: 16px;
        text-align: center;
        box-shadow: 0 2px 10px rgba(0,0,0,0.07);
      }

      .hero h1 {
        font-size: 44px;
        font-weight: 700;
        margin-top: 0;
        margin-bottom: 5px;
      }

      .hero h3 {
        margin-top: 4px;
        font-weight: 500;
      }

      .hero p {
        max-width: 950px;
        margin: 10px auto 0 auto;
        font-size: 16px;
        color: #555;
      }

      .control-bar {
        background: white;
        border: 1px solid #dddddd;
        border-radius: 12px;
        padding: 15px 20px 8px 20px;
        margin-bottom: 15px;
        box-shadow: 0 2px 7px rgba(0,0,0,0.05);
      }

      .control-label {
        font-size: 13px;
        font-weight: bold;
        color: #555;
        text-transform: uppercase;
        letter-spacing: 0.5px;
      }

      .nav-pills {
        margin-bottom: 18px;
      }

      .nav-pills > li > a {
        border-radius: 8px;
        font-weight: 600;
        font-size: 15px;
        padding: 11px 22px;
      }

      .story-panel {
        background: white;
        border-radius: 14px;
        padding: 25px;
        margin-bottom: 18px;
        box-shadow: 0 2px 10px rgba(0,0,0,0.07);
      }

      .page-title {
        font-size: 32px;
        font-weight: 700;
        margin-top: 0;
        margin-bottom: 6px;
      }

      .page-question {
        font-size: 20px;
        color: #444;
        margin-bottom: 15px;
      }

      .explanation {
        background: #f4f6f8;
        border-left: 4px solid #555;
        padding: 12px 16px;
        border-radius: 5px;
        margin-bottom: 15px;
        line-height: 1.5;
      }

      .selected-context {
        background: #fff8dc;
        border: 1px solid #ead88a;
        border-radius: 8px;
        padding: 11px 14px;
        margin-bottom: 15px;
      }

      .takeaway-card {
        background: #f7f8fa;
        border: 1px solid #dddddd;
        border-radius: 12px;
        padding: 18px;
        min-height: 145px;
        margin-bottom: 15px;
      }

      .takeaway-card h4 {
        font-weight: 700;
        margin-top: 0;
      }

      .big-number {
        font-size: 30px;
        font-weight: 700;
        margin-top: 8px;
        margin-bottom: 3px;
      }

      .club-summary {
        background: #f5f8ff;
        border: 1px solid #cdd9ef;
        border-radius: 12px;
        padding: 18px;
        margin-top: 15px;
      }

      .info-panel {
        background: white;
        border-radius: 12px;
        padding: 18px 22px;
        margin-bottom: 18px;
        box-shadow: 0 2px 8px rgba(0,0,0,0.05);
      }

      .method-note {
        font-size: 13px;
        color: #666;
        margin-top: 10px;
      }

      .source-links a {
        margin-right: 12px;
      }

      details {
        margin-top: 8px;
      }

      summary {
        cursor: pointer;
        font-weight: bold;
        margin-bottom: 8px;
      }

      .shiny-input-container {
        width: 100%;
      }

      ")
    )
  ),
  
  
  # ==========================================================
  # HEADER
  # ==========================================================
  
  div(
    class = "hero",
    
    h1("Beyond the Scoreline"),
    
    h3("What Drives Champions League Success?"),
    
    p(
      "Explore how on-field performance, estimated squad market value and ",
      "individual Champions League contributions are associated with tournament ",
      "progression and Ballon d'Or recognition across four seasons."
    )
  ),
  
  
  # ==========================================================
  # GLOBAL CONTROLS
  # ==========================================================
  
  div(
    class = "control-bar",
    
    fluidRow(
      
      column(
        width = 4,
        
        div(
          class = "control-label",
          "Season"
        ),
        
        selectInput(
          inputId = "season",
          label = NULL,
          
          choices = c(
            "2021/22",
            "2022/23",
            "2023/24",
            "2024/25"
          ),
          
          selected = "2024/25"
        )
      ),
      
      column(
        width = 4,
        
        div(
          class = "control-label",
          "Selected club"
        ),
        
        selectInput(
          inputId = "club",
          label = NULL,
          choices = "All Clubs"
        )
      ),
      
      column(
        width = 4,
        
        div(
          class = "control-label",
          "Player position"
        ),
        
        selectInput(
          inputId = "position",
          label = NULL,
          
          choices = c(
            "All Positions",
            "Forward",
            "Midfielder",
            "Defender",
            "Goalkeeper"
          ),
          
          selected = "All Positions"
        )
      )
    )
  ),
  
  
  # ==========================================================
  # STORY PAGES
  # ==========================================================
  
  tabsetPanel(
    
    id = "story_page",
    type = "pills",
    
    
    # ========================================================
    # PAGE 1 — PERFORMANCE
    # ========================================================
    
    tabPanel(
      title = "Performance",
      value = "performance",
      
      div(
        class = "story-panel",
        
        div(
          class = "page-title",
          "Performance Heatmap"
        ),
        
        div(
          class = "page-question",
          "Which club characteristics are linked with deeper progression?"
        ),
        
        uiOutput("performance_context"),
        
        div(
          class = "explanation",
          
          strong("How to read this view: "),
          
          "Each column represents a Champions League progression stage. ",
          "Each row represents a performance characteristic. ",
          "The stage-level averages are standardised within the selected season, ",
          "allowing metrics with different units to be compared using the same colour scale. ",
          "Hover over any cell for the original stage average."
        ),
        
        plotlyOutput(
          "performance_heatmap",
          height = "620px"
        ),
        
        p(
          class = "method-note",
          
          "The selected club is linked to this view by highlighting the tournament ",
          "stage that club reached. Colours describe relative performance within the ",
          "selected season and do not imply that any metric caused progression."
        )
      )
    ),
    
    
    # ========================================================
    # PAGE 2 — RESOURCES
    # ========================================================
    
    tabPanel(
      title = "Resources",
      value = "resources",
      
      div(
        class = "story-panel",
        
        div(
          class = "page-title",
          "Market Value vs Progression"
        ),
        
        div(
          class = "page-question",
          "How does estimated squad market value relate to tournament progression?"
        ),
        
        uiOutput("resources_context"),
        
        div(
          class = "explanation",
          
          strong("Interaction: "),
          
          "Hover over a point for club details. Click a club point to select it. ",
          "That selection becomes the global club selection and is carried to the ",
          "Performance and Recognition pages. Higher positions on the y-axis represent deeper tournament progression."
        ),
        
        plotlyOutput(
          "resource_scatter",
          height = "610px"
        ),
        
        p(
          class = "method-note",
          
          "The x-axis uses a logarithmic scale because estimated squad values vary ",
          "substantially between participating clubs. Market values are estimates and ",
          "the relationship shown here is associative rather than causal."
        )
      )
    ),
    
    
    # ========================================================
    # PAGE 3 — RECOGNITION
    # ========================================================
    
    tabPanel(
      title = "Recognition",
      value = "recognition",
      
      div(
        class = "story-panel",
        
        div(
          class = "page-title",
          "UCL Contributions vs Ballon d'Or Rank"
        ),
        
        div(
          class = "page-question",
          "How do Champions League contributions relate to Ballon d'Or ranking?"
        ),
        
        uiOutput("recognition_context"),
        
        div(
          class = "explanation",
          
          strong("How to read this view: "),
          
          "Each point represents a Ballon d'Or nominee who participated in the ",
          "corresponding Champions League season and has an eligible per-90 measure. ",
          "Rank 1 appears at the top because a lower ranking number represents a better result. ",
          "Use the position filter to compare positional groups."
        ),
        
        plotlyOutput(
          "recognition_scatter",
          height = "610px"
        ),
        
        p(
          class = "method-note",
          
          "This view describes Ballon d'Or nominees who participated in the Champions ",
          "League. It should not be interpreted as a model of nomination likelihood ",
          "for all football players."
        )
      )
    ),
    
    
    # ========================================================
    # PAGE 4 — TAKEAWAY
    # ========================================================
    
    tabPanel(
      title = "Takeaway",
      value = "takeaway",
      
      div(
        class = "story-panel",
        
        div(
          class = "page-title",
          "Success Goes Beyond a Single Factor"
        ),
        
        div(
          class = "page-question",
          "What do the three perspectives reveal when viewed together?"
        ),
        
        uiOutput("takeaway_content")
      )
    )
  ),
  
  
  # ==========================================================
  # USER GUIDANCE + SOURCES
  # ==========================================================
  
  div(
    class = "info-panel",
    
    tags$details(
      
      tags$summary(
        "How to use this interactive story"
      ),
      
      tags$p(
        "1. Choose a Champions League season using the control at the top."
      ),
      
      tags$p(
        "2. Choose a club manually, or click a club in the Resources scatter plot."
      ),
      
      tags$p(
        "3. The selected club is carried across the linked story views."
      ),
      
      tags$p(
        "4. On the Recognition page, use Player Position to refine the eligible nominees shown; this filter affects the Recognition view only."
      ),
      
      tags$p(
        "5. Hover over chart elements to reveal exact values and contextual information."
      ),
      
      tags$p(
        "6. Use the four story tabs to move between Performance, Resources, Recognition and Takeaway."
      )
    ),
    
    tags$details(
      
      tags$summary(
        "Data and interpretation"
      ),
      
      tags$p(
        "The application reads only from the submitted local project files ",
        "team_season_final.csv and player_season_final.csv."
      ),
      
      tags$p(
        "Visual patterns represent associations in the project data. They do not ",
        "demonstrate that performance, market value or individual contributions ",
        "cause a particular tournament or award outcome."
      )
    ),
    
    hr(),
    
    div(
      class = "source-links",
      
      strong("Original data sources: "),
      
      tags$a(
        href = "https://github.com/dcaribou/transfermarkt-datasets",
        target = "_blank",
        "Transfermarkt-derived data"
      ),
      
      tags$a(
        href = "https://www.uefa.com/uefachampionsleague/history/seasons/2025/statistics/",
        target = "_blank",
        "UEFA Champions League statistics"
      ),
      
      tags$a(
        href = "https://github.com/SpoicyCurri/ballon-d-ata",
        target = "_blank",
        "Ballon d'Or data"
      )
    )
  )
)


# ============================================================
# SERVER
# ============================================================

server <- function(input, output, session) {
  
  
  # ----------------------------------------------------------
  # SEASON TEAM DATA
  # ----------------------------------------------------------
  
  season_team <- reactive({
    
    team_data %>%
      filter(
        season_label == input$season
      )
  })
  
  
  # ----------------------------------------------------------
  # SEASON PLAYER DATA
  # ----------------------------------------------------------
  
  season_players <- reactive({
    
    player_data %>%
      filter(
        season_label == input$season
      )
  })
  
  
  # ----------------------------------------------------------
  # UPDATE AVAILABLE PLAYER POSITIONS WHEN SEASON CHANGES
  # ----------------------------------------------------------
  
  observeEvent(
    input$season,
    {
      
      position_order <- c(
        "Forward",
        "Midfielder",
        "Defender",
        "Goalkeeper"
      )
      
      available_positions <- season_players() %>%
        filter(
          ucl_participation_flag,
          per90_eligible_flag,
          !is.na(goal_contributions_per_90),
          !is.na(rank),
          !is.na(position_group)
        ) %>%
        pull(position_group) %>%
        unique()
      
      available_positions <- position_order[
        position_order %in% available_positions
      ]
      
      previous_position <- isolate(input$position)
      
      selected_position <-
        if (
          !is.null(previous_position) &&
          previous_position %in% available_positions
        ) {
          previous_position
        } else {
          "All Positions"
        }
      
      updateSelectInput(
        session = session,
        inputId = "position",
        choices = c(
          "All Positions",
          available_positions
        ),
        selected = selected_position
      )
    },
    ignoreInit = FALSE
  )
  
  
  # ----------------------------------------------------------
  # UPDATE CLUB LIST WHEN SEASON CHANGES
  # ----------------------------------------------------------
  
  observeEvent(
    input$season,
    {
      
      clubs <- season_team() %>%
        arrange(club_name) %>%
        pull(club_name) %>%
        unique()
      
      previous_club <- isolate(input$club)
      
      selected_club <-
        if (
          !is.null(previous_club) &&
          previous_club %in% clubs
        ) {
          previous_club
        } else {
          "All Clubs"
        }
      
      updateSelectInput(
        session = session,
        inputId = "club",
        choices = c(
          "All Clubs",
          clubs
        ),
        selected = selected_club
      )
    },
    ignoreInit = FALSE
  )
  
  
  # ----------------------------------------------------------
  # SELECTED CLUB ROW
  # ----------------------------------------------------------
  
  selected_club_data <- reactive({
    
    if (
      is.null(input$club) ||
      input$club == "All Clubs"
    ) {
      return(NULL)
    }
    
    season_team() %>%
      filter(
        club_name == input$club
      ) %>%
      slice(1)
  })
  
  
  # ==========================================================
  # PERFORMANCE PAGE
  # ==========================================================
  
  
  # ----------------------------------------------------------
  # PREPARE STAGE-LEVEL HEATMAP
  # ----------------------------------------------------------
  
  performance_heatmap_data <- reactive({
    
    stage_data <- season_team() %>%
      
      group_by(
        progression,
        progression_score
      ) %>%
      
      summarise(
        
        goals_per_match =
          mean(
            goals_per_match,
            na.rm = TRUE
          ),
        
        attempts_on_target_per_match =
          mean(
            attempts_on_target_per_match,
            na.rm = TRUE
          ),
        
        passes_accuracy =
          mean(
            passes_accuracy,
            na.rm = TRUE
          ),
        
        tackles_per_match =
          mean(
            tackles_per_match,
            na.rm = TRUE
          ),
        
        saves_per_match =
          mean(
            saves_per_match,
            na.rm = TRUE
          ),
        
        clean_sheet_rate =
          mean(
            clean_sheet_rate,
            na.rm = TRUE
          ),
        
        .groups = "drop"
      )
    
    
    stage_order <- stage_data %>%
      arrange(
        progression_score
      ) %>%
      pull(
        progression
      )
    
    
    stage_data %>%
      
      pivot_longer(
        
        cols = c(
          goals_per_match,
          attempts_on_target_per_match,
          passes_accuracy,
          tackles_per_match,
          saves_per_match,
          clean_sheet_rate
        ),
        
        names_to = "metric",
        values_to = "actual_value"
      ) %>%
      
      group_by(
        metric
      ) %>%
      
      mutate(
        relative_value =
          z_score(
            actual_value
          )
      ) %>%
      
      ungroup() %>%
      
      mutate(
        
        metric_label =
          recode(
            
            metric,
            
            goals_per_match =
              "Goals / match",
            
            attempts_on_target_per_match =
              "Shots on target / match",
            
            passes_accuracy =
              "Pass accuracy",
            
            tackles_per_match =
              "Tackles / match",
            
            saves_per_match =
              "Saves / match",
            
            clean_sheet_rate =
              "Clean-sheet rate"
          ),
        
        
        display_value =
          case_when(
            
            metric == "passes_accuracy" ~
              paste0(
                round(actual_value, 1),
                "%"
              ),
            
            metric == "clean_sheet_rate" ~
              paste0(
                round(
                  actual_value * 100,
                  1
                ),
                "%"
              ),
            
            TRUE ~
              sprintf(
                "%.2f",
                actual_value
              )
          ),
        
        
        progression =
          factor(
            progression,
            levels = stage_order
          ),
        
        
        metric_label =
          factor(
            
            metric_label,
            
            levels = c(
              "Goals / match",
              "Shots on target / match",
              "Pass accuracy",
              "Tackles / match",
              "Saves / match",
              "Clean-sheet rate"
            )
          ),
        
        
        hover_text =
          paste0(
            
            "<b>",
            progression,
            "</b>",
            
            "<br>",
            metric_label,
            
            "<br>Stage average: ",
            display_value,
            
            "<br>Relative score: ",
            round(
              relative_value,
              2
            )
          )
      )
  })
  
  
  # ----------------------------------------------------------
  # PERFORMANCE HEATMAP
  # ----------------------------------------------------------
  
  output$performance_heatmap <- renderPlotly({
    
    d <- performance_heatmap_data()
    
    
    p <- ggplot(
      
      d,
      
      aes(
        x = progression,
        y = metric_label,
        fill = relative_value,
        text = hover_text
      )
      
    ) +
      
      geom_tile(
        colour = "white",
        linewidth = 1
      )
    
    
    # Highlight the stage reached by the selected club
    selected <- selected_club_data()
    
    if (!is.null(selected)) {
      
      selected_stage <-
        selected$progression[1]
      
      
      highlight_data <-
        d %>%
        filter(
          as.character(progression) ==
            selected_stage
        )
      
      
      p <- p +
        
        geom_tile(
          
          data = highlight_data,
          
          aes(
            x = progression,
            y = metric_label
          ),
          
          inherit.aes = FALSE,
          
          fill = NA,
          colour = "#111111",
          linewidth = 1.7
        )
    }
    
    
    p <- p +
      
      scale_fill_gradient2(
        
        low = "#4575B4",
        mid = "#F7F7F7",
        high = "#D73027",
        
        midpoint = 0,
        
        name = "Relative\nperformance"
      ) +
      
      labs(
        x = "Tournament progression",
        y = NULL
      ) +
      
      theme_minimal(
        base_size = 13
      ) +
      
      theme(
        
        panel.grid =
          element_blank(),
        
        axis.text.x =
          element_text(
            angle = 20,
            hjust = 1
          ),
        
        legend.position =
          "bottom"
      )
    
    
    ggplotly(
      p,
      tooltip = "text",
      height = 620
    ) %>%
      
      config(
        displaylogo = FALSE
      )
  })
  
  
  # ----------------------------------------------------------
  # PERFORMANCE SELECTED CONTEXT
  # ----------------------------------------------------------
  
  output$performance_context <- renderUI({
    
    selected <- selected_club_data()
    
    
    if (is.null(selected)) {
      
      div(
        class = "selected-context",
        
        strong("Linked selection: "),
        
        "Choose a club from the control bar or click a club on the Resources page. ",
        "Its progression stage will then be outlined on this heatmap."
      )
      
    } else {
      
      div(
        class = "selected-context",
        
        strong(
          paste0(
            "Selected club: ",
            selected$club_name
          )
        ),
        
        br(),
        
        paste0(
          "Progression: ",
          selected$progression,
          ". The corresponding stage is outlined on the heatmap."
        )
      )
    }
  })
  
  
  # ==========================================================
  # RESOURCES PAGE
  # ==========================================================
  
  
  output$resource_scatter <- renderPlotly({
    
    d <- season_team() %>%
      
      mutate(
        
        selected =
          ifelse(
            input$club != "All Clubs" &
              club_name == input$club,
            "Selected club",
            "Other clubs"
          ),
        
        
        hover_text =
          paste0(
            
            "<b>",
            club_name,
            "</b>",
            
            "<br>Stage: ",
            progression,
            
            "<br>Progression score: ",
            progression_score,
            
            "<br>Estimated squad value: €",
            round(
              estimated_squad_value_million_eur,
              1
            ),
            "m",
            
            "<br>Valuation coverage: ",
            round(
              valuation_coverage_percent,
              1
            ),
            "%"
          )
      )
    
    
    p <- ggplot(
      
      d,
      
      aes(
        
        x =
          estimated_squad_value_million_eur,
        
        y =
          progression_score,
        
        key =
          club_name,
        
        text =
          hover_text
      )
      
    ) +
      
      geom_point(
        
        aes(
          size = selected,
          colour = selected
        ),
        
        alpha = 0.85
      ) +
      
      scale_x_log10() +
      
      scale_size_manual(
        
        values = c(
          "Other clubs" = 3.5,
          "Selected club" = 7
        ),
        
        guide = "none"
      ) +
      
      scale_colour_manual(
        
        values = c(
          "Other clubs" = "#4D4D4D",
          "Selected club" = "#D73027"
        ),
        
        guide = "none"
      ) +
      
      scale_y_continuous(
        breaks = {
          stage_map <- d %>%
            distinct(progression_score, progression) %>%
            arrange(progression_score)
          stage_map$progression_score
        },
        labels = {
          stage_map <- d %>%
            distinct(progression_score, progression) %>%
            arrange(progression_score)
          stage_map$progression
        }
      ) +
      
      labs(
        
        x =
          "Estimated squad market value (€m, log scale)",
        
        y =
          "Tournament progression"
      ) +
      
      theme_minimal(
        base_size = 14
      )
    
    
    ggplotly(
      
      p,
      
      tooltip = "text",
      source = "resources"
      
    ) %>%
      
      config(
        displaylogo = FALSE
      )
  })
  
  
  # ----------------------------------------------------------
  # CLICK A RESOURCE POINT -> SELECT CLUB GLOBALLY
  # ----------------------------------------------------------
  
  resource_click <- reactive({
    
    event_data(
      "plotly_click",
      source = "resources",
      priority = "event"
    )
  })
  
  
  observeEvent(
    resource_click(),
    {
      
      click <- resource_click()
      
      
      if (
        !is.null(click$key) &&
        click$key %in%
        season_team()$club_name
      ) {
        
        updateSelectInput(
          
          session = session,
          
          inputId = "club",
          
          selected = click$key
        )
      }
    }
  )
  
  
  # ----------------------------------------------------------
  # RESOURCE CONTEXT
  # ----------------------------------------------------------
  
  output$resources_context <- renderUI({
    
    selected <- selected_club_data()
    
    
    if (is.null(selected)) {
      
      div(
        class = "selected-context",
        
        strong("Linked interaction: "),
        
        "Click any club point to select it and carry that club into the other story pages."
      )
      
    } else {
      
      div(
        class = "selected-context",
        
        strong(
          selected$club_name
        ),
        
        paste0(
          " — ",
          selected$progression,
          " | Estimated squad value: €",
          round(
            selected$estimated_squad_value_million_eur,
            1
          ),
          "m"
        )
      )
    }
  })
  
  
  # ==========================================================
  # RECOGNITION PAGE
  # ==========================================================
  
  
  recognition_data <- reactive({
    
    d <- season_players() %>%
      
      filter(
        ucl_participation_flag,
        per90_eligible_flag,
        !is.na(player_name),
        !is.na(goal_contributions_per_90),
        !is.na(rank)
      )
    
    
    if (
      input$position !=
      "All Positions"
    ) {
      
      d <- d %>%
        
        filter(
          position_group ==
            input$position
        )
    }
    
    
    d %>%
      
      mutate(
        
        selected =
          ifelse(
            
            input$club !=
              "All Clubs" &
              
              !is.na(primary_club) &
              
              primary_club ==
              input$club,
            
            "Selected club",
            
            "Other nominees"
          ),
        
        
        hover_text =
          paste0(
            
            "<b>",
            player_name,
            "</b>",
            
            "<br>Position: ",
            position_group,
            
            "<br>Primary club: ",
            primary_club,
            
            "<br>UCL stage: ",
            primary_club_progression,
            
            "<br>Goals: ",
            goals,
            
            "<br>Assists: ",
            assists,
            
            "<br>G+A per 90: ",
            round(
              goal_contributions_per_90,
              2
            ),
            
            "<br>Ballon d'Or rank: ",
            rank
          )
      )
  })
  
  
  output$recognition_scatter <- renderPlotly({
    
    d <- recognition_data()
    
    
    validate(
      need(
        nrow(d) > 0,
        "No eligible players match the current filters."
      )
    )
    
    
    p <- ggplot(
      
      d,
      
      aes(
        
        x =
          goal_contributions_per_90,
        
        y =
          rank,
        
        text =
          hover_text
      )
      
    ) +
      
      geom_point(
        
        aes(
          size = selected,
          colour = selected
        ),
        
        alpha = 0.85
      ) +
      
      scale_y_reverse() +
      
      scale_size_manual(
        
        values = c(
          "Other nominees" = 3.5,
          "Selected club" = 7
        ),
        
        guide = "none"
      ) +
      
      scale_colour_manual(
        
        values = c(
          "Other nominees" = "#6F42C1",
          "Selected club" = "#D73027"
        ),
        
        guide = "none"
      ) +
      
      labs(
        
        x =
          "Goal contributions per 90 minutes",
        
        y =
          "Ballon d'Or rank"
      ) +
      
      theme_minimal(
        base_size = 14
      )
    
    
    ggplotly(
      p,
      tooltip = "text"
    ) %>%
      
      config(
        displaylogo = FALSE
      )
  })
  
  
  # ----------------------------------------------------------
  # RECOGNITION CONTEXT
  # ----------------------------------------------------------
  
  output$recognition_context <- renderUI({
    
    if (
      input$club ==
      "All Clubs"
    ) {
      
      div(
        class = "selected-context",
        
        strong("Linked selection: "),
        
        "Select a club to highlight Ballon d'Or nominees whose primary Champions League club matches that selection."
      )
      
    } else {
      
      n_players <-
        recognition_data() %>%
        
        filter(
          !is.na(primary_club),
          primary_club ==
            input$club
        ) %>%
        
        nrow()
      
      
      div(
        class = "selected-context",
        
        strong(
          paste0(
            "Selected club: ",
            input$club
          )
        ),
        
        br(),
        
        paste0(
          n_players,
          " matching nominee",
          ifelse(
            n_players == 1,
            "",
            "s"
          ),
          " shown under the current season and position filters."
        )
      )
    }
  })
  
  
  # ==========================================================
  # TAKEAWAY PAGE
  # ==========================================================
  
  
  output$takeaway_content <- renderUI({
    
    td <- season_team()
    
    
    # --------------------------------------------------------
    # PERFORMANCE CORRELATIONS
    # --------------------------------------------------------
    
    performance_metrics <- c(
      
      "Goals / match" =
        "goals_per_match",
      
      "Shots on target / match" =
        "attempts_on_target_per_match",
      
      "Pass accuracy" =
        "passes_accuracy",
      
      "Tackles / match" =
        "tackles_per_match",
      
      "Saves / match" =
        "saves_per_match",
      
      "Clean-sheet rate" =
        "clean_sheet_rate"
    )
    
    
    performance_rhos <-
      
      sapply(
        
        performance_metrics,
        
        function(metric) {
          
          safe_cor(
            td[[metric]],
            td$progression_score
          )
        }
      )
    
    
    strongest_index <-
      which.max(
        abs(
          performance_rhos
        )
      )
    
    
    strongest_name <-
      names(
        performance_rhos
      )[strongest_index]
    
    
    strongest_rho <-
      performance_rhos[
        strongest_index
      ]
    
    
    # --------------------------------------------------------
    # RESOURCE CORRELATION
    # --------------------------------------------------------
    
    resource_rho <-
      
      safe_cor(
        
        td$estimated_squad_value_million_eur,
        
        td$progression_score
      )
    
    
    # --------------------------------------------------------
    # RECOGNITION CORRELATION
    # --------------------------------------------------------
    
    pd <-
      season_players() %>%
      
      filter(
        
        ucl_participation_flag,
        per90_eligible_flag,
        !is.na(player_name),
        !is.na(goal_contributions_per_90),
        !is.na(rank)
      )
    
    
    recognition_rho <-
      
      safe_cor(
        
        pd$goal_contributions_per_90,
        
        pd$rank
      )
    
    
    selected <- selected_club_data()
    
    
    tagList(
      
      fluidRow(
        
        column(
          width = 4,
          
          div(
            class = "takeaway-card",
            
            h4("Performance"),
            
            div(
              class = "big-number",
              
              paste0(
                "ρ = ",
                format_rho(
                  strongest_rho
                )
              )
            ),
            
            p(
              paste0(
                strongest_name,
                " has the strongest absolute association with progression among the displayed performance metrics for ",
                input$season,
                "."
              )
            )
          )
        ),
        
        
        column(
          width = 4,
          
          div(
            class = "takeaway-card",
            
            h4("Resources"),
            
            div(
              class = "big-number",
              
              paste0(
                "ρ = ",
                format_rho(
                  resource_rho
                )
              )
            ),
            
            p(
              paste0(
                "Spearman association between estimated squad market value and progression for ",
                input$season,
                "."
              )
            )
          )
        ),
        
        
        column(
          width = 4,
          
          div(
            class = "takeaway-card",
            
            h4("Recognition"),
            
            div(
              class = "big-number",
              
              paste0(
                "ρ = ",
                format_rho(
                  recognition_rho
                )
              )
            ),
            
            p(
              "Association between UCL goal contributions per 90 and Ballon d'Or rank among eligible UCL-participating nominees. Negative values mean higher contributions tend to align with better numerical ranks."
            )
          )
        )
      ),
      
      
      div(
        class = "explanation",
        
        strong("Overall takeaway: "),
        
        "The three views show that Champions League progression and individual recognition ",
        "are associated with several dimensions rather than one single determinant. ",
        "Performance characteristics, estimated squad resources and individual contributions ",
        "provide complementary perspectives and should be interpreted together."
      ),
      
      
      if (is.null(selected)) {
        
        div(
          class = "club-summary",
          
          h4("Explore a club"),
          
          p(
            "Choose a club from the global control or click a club on the Resources page to see its linked summary here."
          )
        )
        
      } else {
        
        nominees <-
          
          season_players() %>%
          
          filter(
            ucl_participation_flag,
            per90_eligible_flag,
            !is.na(primary_club),
            primary_club ==
              selected$club_name
          ) %>%
          
          nrow()
        
        
        div(
          class = "club-summary",
          
          h4(
            paste0(
              "Selected Club — ",
              selected$club_name
            )
          ),
          
          fluidRow(
            
            column(
              width = 3,
              
              strong("Progression"),
              br(),
              selected$progression
            ),
            
            column(
              width = 3,
              
              strong("Estimated squad value"),
              br(),
              paste0(
                "€",
                round(
                  selected$estimated_squad_value_million_eur,
                  1
                ),
                "m"
              )
            ),
            
            column(
              width = 3,
              
              strong("Goals per match"),
              br(),
              round(
                selected$goals_per_match,
                2
              )
            ),
            
            column(
              width = 3,
              
              strong("Ballon d'Or nominees"),
              br(),
              nominees
            )
          )
        )
      },
      
      
      p(
        class = "method-note",
        
        "Spearman correlations summarise monotonic associations and should not be interpreted as causal effects. ",
        "The 2024/25 season also uses a different league-phase format and should be compared with earlier seasons cautiously."
      )
    )
  })
}


# ============================================================
# RUN APPLICATION
# ============================================================

shinyApp(
  ui = ui,
  server = server
)