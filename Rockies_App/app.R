library(shiny)
library(bslib)
library(tidyverse)
library(plotly)
library(reactable)
library(tidymodels)
library(xgboost)
library(glmnet)

all_hitters=readRDS("data/all_hitters.rds")
gap_fit=readRDS("models/gap_final_fit.rds")
road_fit=readRDS("models/road_final_fit.rds")
Screen=readRDS("data/Screen_FA.rds")
MLB_benchmark=readRDS("data/MLB_benchmark.rds")
model_comparison=readRDS("data/model_comparison.rds")
gap_importance=readRDS("data/gap_importance.rds")
road_importance=readRDS("data/road_importance.rds")
advanced_importance=readRDS("data/advanced_importance.rds")

# Generate Model Estimates
col_hitters=all_hitters |>
  filter(Team=="COL")

col_hitters=col_hitters |>
  mutate(
    Estimated_Gap=predict(
      gap_fit,new_data=col_hitters
    )$.pred,
    
    Estimated_Road=predict(
      road_fit,new_data=col_hitters
    )$.pred
  )

ui=page_navbar(
  title="Rockies Hitter Analytics",
  
  theme=bs_theme(
    version=5,
    bootswatch="flatly",
    primary="#33006F",
    secondary="#C4CED4",
    bg="#F5F5F5",
    fg="#171717"
  ),
  nav_panel(
    "Home",
    
    # Project Header
    div(
      style="background:#33006F; color:white;
           padding:40px; border-radius:10px;
           margin-bottom:20px;",
      
      h1("Rockies Hitter Analytics"),
      
      h4(
        "Understanding the Home–Road Performance Gap
      and Identifying Offensive Strategies"
      ),
      
      br(),
      
      p("Derek Wu | Southern Methodist University"),
      p("STAT 6341 Final Project | 2026")
    ),
    
    # Project Overview
    layout_columns(
      fill=FALSE,
      
      value_box(
        title="Seasons of Rockies Data",
        value="34",
        theme="primary"
      ),
      
      value_box(
        title="Teams Analyzed",
        value="6",
        theme="primary"
      ),
      
      value_box(
        title="Free Agents Class",
        value="2027",
        theme="primary"
      ),
      
      col_widths=c(4,4,4)
    ),
    
    # Research Objectives
    card(
      fill=FALSE,
      card_header("Research Objectives"),
      
      tags$ul(
        tags$li(
          "Investigate the Rockies' historical
        home–road performance gap."
        ),
        
        tags$li(
          "Identify offensive characteristics associated
        with road performance."
        ),
        
        tags$li(
          "Compare offensive profiles across six MLB teams."
        ),
        
        tags$li(
          "Develop a data-driven player screening framework
        for potential acquisitions."
        )
      )
    ),
    
    # Dashboard Navigation
    h3("Explore the Dashboard"),
    
    layout_columns(
      fill=FALSE,
      
      card(
        fill=FALSE,
        card_header("Team Analysis"),
        p("Compare offensive performance and historical
        trends across six MLB teams.")
      ),
      
      card(
        fill=FALSE,
        card_header("Roster Composition"),
        p("Examine historical roster composition based
        on power and walk rate.")
      ),
      
      card(
        fill=FALSE,
        card_header("Player Evaluation"),
        p("Evaluate individual Rockies hitters using
        actual and model-estimated performance.")
      ),
      
      card(
        fill=FALSE,
        card_header("Player Screening"),
        p("Screen potential acquisitions based on offensive
        production, plate discipline, and power.")
      ),
      
      card(
        fill=FALSE,
        card_header("Research Explorer"),
        p("Explore model comparisons, variable importance,
        and key research findings.")
      ),
      
      col_widths=c(6,6,6,6,12)
    ),
    
    # Data Sources
    card(
      fill=FALSE,
      card_header("Data Sources"),
      
      p(
        tags$a(
          "Baseball Reference",
          href="https://www.baseball-reference.com/",
          target="_blank"
        ),
        " | ",
        tags$a(
          "FanGraphs",
          href="https://www.fangraphs.com/",
          target="_blank"
        )
      )
    )
    ),
  
  nav_panel(
    "Team Analysis",
    h2("Team Batting"),
    
    p("Compare the Rockies' offensive characteristics with five MLB teams."),
    
    layout_sidebar(
      sidebar=sidebar(
        width=280,
        
        sliderInput(
          "team_years",
          "Season Range",
          min=1998,
          max=2026,
          value=c(1998,2026),
          step=1,
          sep=""
        ),
        
        selectInput(
          "team_metric",
          "Batting Metric",
          choices=c(
            "Walk Rate"="BB_rate",
            "Strikeout Rate"="K_rate",
            "Walk-to-Strikeout Ratio"="BB_K",
            "Home Run Rate"="HR_rate",
            "Isolated Power"="ISO",
            "Road Quality"="Road_Quality"
          ),
          selected="BB_K"
        )
      ),
      
      layout_columns(
        card(
          card_header("Team Comparison"),
          plotlyOutput("team_comparison",height="350px")
        ),
        
        card(
          card_header("Yearly Trends"),
          plotlyOutput("team_trend",height="350px")
        ),
        col_widths=c(6,6)
      ),
      
      card(
        card_header("Team Batting Statistics"),
        reactableOutput("team_table")
      )
    )
  ),
  
  nav_panel(
    "Roster Composition",
    h2("Roster Composition"),
    card(
      card_header("Hitter Composition Analysis"),
      
      layout_columns(
        sliderInput(
          "composition_years",
          "Season Range",
          min=1998,
          max=2026,
          value=c(1998,2026),
          step=1,
          sep=""
        ),
        
        selectInput(
          "composition_team",
          "Select Team",
          choices=c("COL","LAD","SDP","SFG","ARI","TEX"),
          selected="COL"
        ),
        col_widths=c(6,6)
      ),
      
      layout_columns(
        plotlyOutput("composition_plot",height="500px"),
        plotlyOutput("composition_bar",height="500px"),
        col_widths=c(6,6)
      )
    )
  ),
  
  nav_panel(
    "Player Evaluation",
    h2("Player Evaluation"),
    
    p("Evaluate individual Rockies hitters using observed and model-estimated performance."),
    
    layout_sidebar(
      sidebar=sidebar(
        width=280,
        
        selectInput(
          "player_year",
          "Select Season",
          choices=sort(
            unique(col_hitters$Season),
            decreasing=TRUE
          ),
          selected=2026
        ),
        
        selectInput(
          "player_name",
          "Select Player",
          choices=NULL
        ),
        
        hr(),
        
        h5("Performance Profile"),
        textOutput("player_profile")
      ),
      
      layout_columns(
        value_box(
          title="Actual OPS Gap",
          value=textOutput("actual_gap"),
          theme="primary"
        ),
        
        value_box(
          title="Estimated OPS Gap",
          value=textOutput("estimated_gap"),
          theme="primary"
        ),
        
        value_box(
          title="Actual Road Quality",
          value=textOutput("actual_road"),
          theme="primary"
        ),
        
        value_box(
          title="Estimated Road Quality",
          value=textOutput("estimated_road"),
          theme="primary"
        ),
        
        col_widths=c(3,3,3,3)
      ),
      
      card(
        card_header("Home-Road Performance Profile"),
        plotlyOutput("player_quadrant",height="500px")
      ),
      
      card(
        card_header("Player Batting Statistics"),
        reactableOutput("player_stats")
      )
    )
  ),
  
  nav_panel(
    "Player Screening",
    
    h2("Player Screening"),
    
    p("Evaluate potential player acquisitions based on plate discipline and power using 2023–2026 MLB benchmarks."),
    p(
      "This screening tool evaluates alignment with the Rockies' proposed offensive strategy rather than overall player quality or future performance. Defense, baserunning, and other player attributes are not considered.",
      style="color:#6C757D; font-size:14px; font-style:italic;"
    ),
    
    
    layout_sidebar(
      fillable=FALSE,
      
      sidebar=sidebar(
        width=280,
        
        selectizeInput(
          "screen_player",
          "Select Player",
          choices=c(
            "Select a player"="",
            setNames(
              as.character(Screen$PlayerId),
              Screen$Name
            )[order(Screen$Name)]
          ),
          selected=""
        ),
        
        hr(),
        
        h5("Evaluation Criteria"),
        
        p("Offensive Production: OPS must meet or exceed the MLB benchmark."),
        
        p("Plate Discipline: At least 2 of 4 metrics meet the MLB benchmarks."),
        
        p("Power: At least 2 of 3 metrics meet the MLB benchmarks."),
        
        p("Players with below-benchmark OPS require further review."),
        
        hr(),
        
        textOutput("screen_sample")
      ),
      
      uiOutput("screen_priority"),
      
      layout_columns(
        min_height="150px",
        fill=FALSE,
        
        value_box(
          title="Offensive Production",
          value=textOutput("production_score"),
          p(textOutput("production_diff")),
          theme="primary"
        ),
        
        value_box(
          title="Plate Discipline",
          value=textOutput("discipline_score"),
          theme="primary"
        ),
        
        value_box(
          title="Power Production",
          value=textOutput("power_score"),
          theme="primary"
        ),
        
        col_widths=c(4,4,4)
      ),
      
      card(
        min_height="170px",
        fill=FALSE,
        card_header("Traditional Batting Statistics"),
        reactableOutput("screen_basic")
      ),
      
      card(
        min_height="330px",
        fill=FALSE,
        card_header("Offensive Production Evaluation"),
        reactableOutput("screen_production"),
        
        p(
          "OPS determines the offensive production classification. Other metrics are provided for reference.",
          style="color:#6C757D; font-size:13px; font-style:italic;"
        )
      ),
      
      layout_columns(
        fill=FALSE,
        card(
          min_height="280px",
          fill=FALSE,
          card_header("Plate Discipline Evaluation"),
          reactableOutput("screen_discipline")
        ),
        
        card(
          min_height="280px",
          fill=FALSE,
          card_header("Power Evaluation"),
          reactableOutput("screen_power")
        ),
        
        col_widths=c(6,6)
      )
    )
    ),
  nav_panel(
    "Research Explorer",
    h2("Research Explorer"),
    
    p("Explore the statistical evidence behind the
    Rockies' proposed offensive strategy."),
    
    # Model Comparison
    card(
      fill=FALSE,
      card_header("Model Comparison"),
      
      layout_columns(
        fill=FALSE,
        
        selectInput(
          "research_outcome",
          "Select Outcome",
          choices=c("OPS Gap","Road Quality")
        ),
        
        selectInput(
          "research_metric",
          "Evaluation Metric",
          choices=c("RMSE","R2")
        ),
        
        col_widths=c(6,6)
      ),
      
      plotlyOutput(
        "research_model_plot",
        height="400px"
      ),
      
      reactableOutput("research_model_table"),
      
      p(
        "Models were evaluated using expanding-window
      cross-validation. Lower RMSE and higher R-squared
      indicate better predictive performance.",
        style="color:#6C757D; font-size:13px;"
      )
    ),
    
    # GAP Variable Importance
    card(
      fill=FALSE,
      card_header("OPS GAP: Cross-Team Variable Importance"),
      
      plotlyOutput(
        "research_gap_plot",
        height="450px"
      ),
      
      p(
        "All six XGBoost models use the hyperparameters
      selected for the Rockies. This comparison is
      exploratory and does not establish causal effects.",
        style="color:#6C757D; font-size:13px;"
      )
    ),
    
    # Road Quality Analysis
    card(
      fill=FALSE,
      card_header("Road Quality: Variable Importance"),
      
      selectInput(
        "research_road_team",
        "Select Team",
        choices=c("COL","LAD","SDP","SFG","ARI","TEX")
      ),
      
      plotlyOutput(
        "research_road_plot",
        height="400px"
      ),
      
      p(
        "Coefficients are obtained from team-specific
      penalized regression models with standardized
      predictors.",
        style="color:#6C757D; font-size:13px;"
      )
    ),
    
    # Advanced Metrics Analysis
    card(
      fill=FALSE,
      card_header("Advanced Metrics Analysis"),
      
      selectInput(
        "research_advanced_outcome",
        "Select Outcome",
        choices=c("HR Rate","BB Rate")
      ),
      
      plotlyOutput(
        "research_advanced_plot",
        height="450px"
      ),
      
      p(
        "These models examine associations between advanced
      batting characteristics and HR or BB rates among
      Rockies hitters.",
        style="color:#6C757D; font-size:13px;"
      )
    )
  )
)
server=function(input,output,session){
  
  # Filter Data by Season
  team_data=reactive({
    
    all_hitters |>
      filter(
        Season>=input$team_years[1],
        Season<=input$team_years[2]
      )
    
  })
  
  # Team-Level Summary
  team_summary=reactive({
    
    team_data() |>
      group_by(Team) |>
      summarise(
        Player_Seasons=n(),
        Total_PA=sum(PA),
        BB_rate=sum(BB)/sum(PA),
        K_rate=sum(SO)/sum(PA),
        BB_K=sum(BB)/sum(SO),
        HR_rate=sum(HR)/sum(PA),
        ISO=weighted.mean(ISO,AB),
        Road_Quality=weighted.mean(Away_OPS_vs_MLB,PA),
        .groups="drop"
      )
    
  })
  
  # Team Comparison Plot
  output$team_comparison=renderPlotly({
    
    p=team_summary() |>
      mutate(
        Value=.data[[input$team_metric]],
        Highlight=if_else(Team=="COL","COL","Other")
      ) |>
      ggplot(aes(
        x=reorder(Team,Value),
        y=Value,
        fill=Highlight
      ))+
      geom_col(width=0.7)+
      geom_hline(yintercept=0,color="grey50")+
      coord_flip()+
      scale_fill_manual(
        values=c(
          "COL"="#33006F",
          "Other"="#B8B8B8"
        )
      )+
      labs(
        x=NULL,
        y=input$team_metric
      )+
      theme_minimal(base_size=13)+
      theme(
        legend.position="none",
        panel.grid.major.y=element_blank(),
        panel.grid.minor=element_blank()
      )
    
    ggplotly(p)
    
  })
  
  # Yearly Team Summary
  yearly_summary=reactive({
    
    team_data() |>
      group_by(Team,Season) |>
      summarise(
        BB_rate=sum(BB)/sum(PA),
        K_rate=sum(SO)/sum(PA),
        BB_K=sum(BB)/sum(SO),
        HR_rate=sum(HR)/sum(PA),
        ISO=weighted.mean(ISO,AB),
        Road_Quality=weighted.mean(Away_OPS_vs_MLB,PA),
        .groups="drop"
      )
    
  })
  
  # Yearly Trend Plot
  output$team_trend=renderPlotly({
    
    p=yearly_summary() |>
      ggplot(aes(
        x=Season,
        y=.data[[input$team_metric]],
        color=Team,
        group=Team
      ))+
      geom_line(linewidth=0.9)+
      geom_point(size=1.5)+
      scale_color_manual(
        values=c(
          "COL"="#33006F",
          "LAD"="#005A9C",
          "SDP"="#FFC425",
          "SFG"="#FD5A1E",
          "ARI"="#A71930",
          "TEX"="#C4CED4"
        )
      )+
      labs(
        x="Season",
        y=input$team_metric,
        color="Team"
      )+
      theme_minimal(base_size=13)+
      theme(
        legend.position="bottom",
        panel.grid.minor=element_blank()
      )
    
    ggplotly(p)
    
  })
  
  # Interactive Team Statistics Table
  output$team_table=renderReactable({
    
    reactable(
      team_summary(),
      sortable=TRUE,
      searchable=TRUE,
      striped=TRUE,
      highlight=TRUE,
      pagination=FALSE,
      
      columns=list(
        Player_Seasons=colDef(name="Player Seasons"),
        Total_PA=colDef(name="Total PA"),
        BB_rate=colDef(
          name="BB%",
          format=colFormat(percent=TRUE,digits=2)
        ),
        K_rate=colDef(
          name="K%",
          format=colFormat(percent=TRUE,digits=2)
        ),
        BB_K=colDef(
          name="BB/K",
          format=colFormat(digits=3)
        ),
        HR_rate=colDef(
          name="HR%",
          format=colFormat(percent=TRUE,digits=2)
        ),
        ISO=colDef(
          format=colFormat(digits=3)
        ),
        Road_Quality=colDef(
          name="Road Quality",
          format=colFormat(digits=3)
        )
      ),
      
      rowStyle=function(index){
        if(team_summary()$Team[index]=="COL"){
          list(
            background="#E8DFF5",
            fontWeight="bold"
          )
        }
      }
    )
    
  })
  
  # Classify Hitters by Annual Benchmarks
  composition_data=reactive({
    
    all_hitters |>
      filter(
        Season>=input$composition_years[1],
        Season<=input$composition_years[2]
      ) |>
      group_by(Season) |>
      mutate(
        BB_median=median(BB_rate),
        HR_median=median(HR_rate),
        BB_diff=BB_rate-BB_median,
        HR_diff=HR_rate-HR_median,
        
        Profile=case_when(
          BB_diff>=0 & HR_diff>=0~"High Power / High BB",
          BB_diff<0 & HR_diff>=0~"High Power / Low BB",
          BB_diff>=0 & HR_diff<0~"Low Power / High BB",
          TRUE~"Low Power / Low BB"
        )
      ) |>
      ungroup()
    
  })
  # Hitter Composition Scatter Plot
  output$composition_plot=renderPlotly({
    
    p=composition_data() |>
      filter(Team==input$composition_team) |>
      ggplot(aes(
        x=BB_diff,
        y=HR_diff,
        color=Profile,
        text=paste0(
          Name,
          "<br>Season: ",Season,
          "<br>BB%: ",round(BB_rate*100,2),
          "<br>HR%: ",round(HR_rate*100,2)
        )
      ))+
      geom_hline(
        yintercept=0,
        linetype="dashed"
      )+
      geom_vline(
        xintercept=0,
        linetype="dashed"
      )+
      geom_point(size=2.5,alpha=0.7)+
      scale_color_manual(
        values=c(
          "High Power / High BB"="#29966D",
          "High Power / Low BB"="#D99B32",
          "Low Power / High BB"="#6487BD",
          "Low Power / Low BB"="#D95F5F"
        )
      )+
      labs(
        title="Power vs. Walk Ability",
        x="BB Rate Relative to Annual Median",
        y="HR Rate Relative to Annual Median",
        color="Hitter Profile"
      )+
      theme_minimal(base_size=12)+
      theme(legend.position="bottom")
    
    ggplotly(p,tooltip="text") |>
      plotly::layout(
        legend=list(
          orientation="h",
          x=0.5,
          xanchor="center",
          y=-0.2,
          font=list(size=10)
        ),
        margin=list(b=120)
      )
    
  })
  # Hitter Profile Distribution
  output$composition_bar=renderPlotly({
    
    p=composition_data() |>
      count(Team,Profile) |>
      group_by(Team) |>
      mutate(Proportion=n/sum(n)) |>
      ungroup() |>
      ggplot(aes(
        x=Team,
        y=Proportion,
        fill=Profile
      ))+
      geom_col(width=0.7)+
      scale_y_continuous(
        labels=scales::label_percent()
      )+
      scale_fill_manual(
        values=c(
          "High Power / High BB"="#29966D",
          "High Power / Low BB"="#D99B32",
          "Low Power / High BB"="#6487BD",
          "Low Power / Low BB"="#D95F5F"
        )
      )+
      labs(
        title="Hitter Profile Distribution",
        x=NULL,
        y="Percentage of Player Seasons",
        fill="Hitter Profile"
      )+
      theme_minimal(base_size=12)+
      theme(legend.position="bottom")
    
    ggplotly(p) |>
      plotly::layout(
        legend=list(
          orientation="h",
          x=0.5,
          xanchor="center",
          y=-0.2,
          font=list(size=10)
        ),
        margin=list(b=120)
      )
    
  })
  
  # Update Player Choices by Season
  observeEvent(input$player_year,{
    
    player_choices=col_hitters |>
      filter(Season==as.numeric(input$player_year)) |>
      pull(Name) |>
      unique() |>
      sort()
    
    updateSelectInput(
      session,
      "player_name",
      choices=player_choices
    )
    
  })
  
  # Selected Player Data
  selected_player=reactive({
    
    req(input$player_year,input$player_name)
    
    col_hitters |>
      filter(
        Season==as.numeric(input$player_year),
        Name==input$player_name
      )
    
  })
  
  # Actual OPS Gap
  output$actual_gap=renderText({
    sprintf("%.3f",selected_player()$OPS_GAP)
  })
  
  # Estimated OPS Gap
  output$estimated_gap=renderText({
    sprintf("%.3f",selected_player()$Estimated_Gap)
  })
  
  # Actual Road Quality
  output$actual_road=renderText({
    sprintf("%.3f",selected_player()$Away_OPS_vs_MLB)
  })
  
  # Estimated Road Quality
  output$estimated_road=renderText({
    sprintf("%.3f",selected_player()$Estimated_Road)
  })
  
  # Classify Player Performance
  classify_profile=function(gap,road){
    
    case_when(
      gap>=-0.171 & road>0~"Strong Road / Smaller Gap",
      gap< -0.171 & road>0~"Strong Road / Larger Gap",
      gap>=-0.171 & road<=0~"Weak Road / Smaller Gap",
      gap< -0.171 & road<=0~"Weak Road / Larger Gap"
    )
    
  }
  
  # Display Player Performance Profile
  output$player_profile=renderText({
    
    player=selected_player()
    
    actual=classify_profile(
      player$OPS_GAP,
      player$Away_OPS_vs_MLB
    )
    
    estimated=classify_profile(
      player$Estimated_Gap,
      player$Estimated_Road
    )
    
    paste0(
      "Actual: ",actual,
      " | Estimated: ",estimated
    )
    
  })
  
  # Player Performance Quadrant
  output$player_quadrant=renderPlotly({
    
    player=selected_player()
    
    req(nrow(player)==1)
    
    player_points=tibble(
      Gap=c(
        player$OPS_GAP,
        player$Estimated_Gap
      ),
      Road=c(
        player$Away_OPS_vs_MLB,
        player$Estimated_Road
      ),
      Type=c("Actual","Estimated")
    )
    
    p=ggplot()+
      
      # Highlight Above-Average Road Performance
      annotate(
        "rect",
        xmin=-Inf,
        xmax=Inf,
        ymin=0,
        ymax=Inf,
        fill="#29966D",
        alpha=0.08
      )+
      
      # Highlight Below-Average Road Performance
      annotate(
        "rect",
        xmin=-Inf,
        xmax=Inf,
        ymin=-Inf,
        ymax=0,
        fill="#D95F5F",
        alpha=0.08
      )+
      
      # Historical Rockies Hitters
      geom_point(
        data=col_hitters,
        aes(
          x=OPS_GAP,
          y=Away_OPS_vs_MLB,
          text=paste0(
            Name,
            "<br>Season: ",Season,
            "<br>OPS Gap: ",round(OPS_GAP,3),
            "<br>Road Quality: ",
            round(Away_OPS_vs_MLB,3)
          )
        ),
        color="grey70",
        alpha=0.4,
        size=2
      )+
      
      # Quadrant Thresholds
      geom_vline(
        xintercept=-0.171,
        linetype="dashed"
      )+
      
      geom_hline(
        yintercept=0,
        linetype="dashed"
      )+
      
      # Connect Actual and Estimated Values
      geom_line(
        data=player_points,
        aes(x=Gap,y=Road,group=1),
        color="#33006F",
        linetype="dotted",
        linewidth=1
      )+
      
      # Selected Player
      geom_point(
        data=player_points,
        aes(
          x=Gap,
          y=Road,
          color=Type,
          shape=Type,
          text=paste0(
            player$Name,
            "<br>",Type,
            "<br>OPS Gap: ",round(Gap,3),
            "<br>Road Quality: ",round(Road,3)
          )
        ),
        size=5
      )+
      
      scale_color_manual(
        values=c(
          "Actual"="#33006F",
          "Estimated"="#E69F00"
        )
      )+
      
      scale_shape_manual(
        values=c(
          "Actual"=16,
          "Estimated"=18
        )
      )+
      
      labs(
        title=player$Name,
        subtitle=paste("Season:",player$Season),
        x="OPS Gap (Away - Home)",
        y="Road Quality (Relative to MLB)",
        color=NULL,
        shape=NULL
      )+
      
      theme_minimal(base_size=13)+
      theme(
        legend.position="bottom",
        panel.grid.minor=element_blank()
      )
    
    ggplotly(p,tooltip="text") |>
      plotly::layout(
        legend=list(
          orientation="h",
          x=0.5,
          xanchor="center",
          y=-0.2
        ),
        margin=list(b=100)
      )
    
  })
  
  # Player Batting Statistics
  output$player_stats=renderReactable({
    
    stats=selected_player() |>
      select(
        Name,Season,Age,PA,
        BA,OBP,SLG,OPS,
        HR,BB,SO,
        BB_rate,K_rate,HR_rate,ISO,
        Home_OPS,Away_OPS
      )
    
    reactable(
      stats,
      pagination=FALSE,
      sortable=FALSE,
      striped=TRUE,
      highlight=TRUE,
      compact=TRUE,
      
      defaultColDef=colDef(
        align="center",
        minWidth=75,
        format=colFormat(digits=3)
      ),
      
      columns=list(
        Name=colDef(minWidth=160),
        
        Season=colDef(format=colFormat(digits=0)),
        Age=colDef(format=colFormat(digits=0)),
        PA=colDef(format=colFormat(digits=0)),
        HR=colDef(format=colFormat(digits=0)),
        BB=colDef(format=colFormat(digits=0)),
        SO=colDef(format=colFormat(digits=0)),
        BB_rate=colDef(
          name="BB%",
          format=colFormat(percent=TRUE,digits=1)
        ),
        K_rate=colDef(
          name="K%",
          format=colFormat(percent=TRUE,digits=1)
        ),
        HR_rate=colDef(
          name="HR%",
          format=colFormat(percent=TRUE,digits=1)
        ),
        Home_OPS=colDef(name="Home OPS"),
        Away_OPS=colDef(name="Away OPS")
      )
    )
    
  })
  
  # Retrieve Selected Player
  selected_screen_player=reactive({
    
    req(input$screen_player)
    
    Screen |>
      filter(PlayerId==input$screen_player)
    
  })
  
  
  # Evaluate Selected Player
  screen_evaluation=reactive({
    
    selected_screen_player() |>
      mutate(
        BB_pass=BB_rate>=MLB_benchmark$BB_rate,
        BB_K_pass=BB_K>=MLB_benchmark$BB_K,
        Chase_pass=`O-Swing%`<=MLB_benchmark$`O-Swing%`,
        Contact_pass=`Contact%`>=MLB_benchmark$`Contact%`,
        
        HR_pass=HR_rate>=MLB_benchmark$HR_rate,
        ISO_pass=ISO>=MLB_benchmark$ISO,
        Hard_pass=`Hard%`>=MLB_benchmark$`Hard%`,
        
        Discipline_Score=BB_pass+BB_K_pass+
          Chase_pass+Contact_pass,
        
        Power_Score=HR_pass+ISO_pass+Hard_pass,
        
        Plate_Discipline=if_else(
          Discipline_Score>=2,"High","Low"
        ),
        
        Power=if_else(
          Power_Score>=2,"High","Low"
        ),
        
        OPS_diff=OPS-MLB_benchmark$OPS,
        
        Offensive_Production=if_else(
          OPS_diff>=0,"High","Low"
        ),
        
        Priority=case_when(
          is.na(Offensive_Production) |
            is.na(Plate_Discipline) |
            is.na(Power) ~ "Insufficient Data",
          
          Offensive_Production=="Low" ~ "Further Review",
          
          Plate_Discipline=="High" &
            Power=="High" ~ "Balanced Target",
          
          Plate_Discipline=="High" &
            Power=="Low" ~ "Discipline-Oriented Target",
          
          Plate_Discipline=="Low" &
            Power=="High" ~ "Power-Oriented Target",
          
          TRUE ~ "Alternative Option"
        )
      )
    
  })
  
  # Display Acquisition Profile
  output$screen_priority=renderUI({
    
    player=screen_evaluation()
    
    priority_color=switch(
      player$Priority,
      "Balanced Target"="#29966D",
      "Discipline-Oriented Target"="#6487BD",
      "Power-Oriented Target"="#D99B32",
      "Alternative Option"="#8B7BB8",
      "Further Review"="#D95F5F",
      "#808080"
    )
    
    card(
      min_height="200px",
      fill=FALSE,
      div(
        style="text-align:center; padding:20px;",
        
        h5(player$Name),
        
        p("Acquisition Profile"),
        
        h1(
          player$Priority,
          style=paste0(
            "color:",priority_color,
            ";font-weight:bold;"
          )
        ),
        
        h6(
          paste0(
            player$Offensive_Production,
            " Offensive Production / ",
            player$Plate_Discipline,
            " Plate Discipline / ",
            player$Power,
            " Power"
          )
        )
      )
    )
    
  })
  
  # Display Plate Discipline Score
  output$discipline_score=renderText({
    
    player=screen_evaluation()
    
    paste0(
      player$Discipline_Score,
      " / 4 — ",
      player$Plate_Discipline
    )
    
  })
  
  # Display Power Score
  output$power_score=renderText({
    
    player=screen_evaluation()
    
    paste0(
      player$Power_Score,
      " / 3 — ",
      player$Power
    )
    
  })
  
  # Sample Size Warning
  output$screen_sample=renderText({
    
    player=selected_screen_player()
    
    if(player$PA<500){
      paste0(
        "Small Sample Size: ",
        player$PA,
        " PA. Interpret with caution."
      )
    }else{
      paste0("Total Plate Appearances: ",player$PA)
    }
    
  })
  
  # Traditional Batting Statistics
  output$screen_basic=renderReactable({
    
    stats=selected_screen_player() |>
      select(
        PA,AB,H,`2B`,`3B`,HR,BB,SO,
        BA,OBP,SLG,OPS
      )
    
    reactable(
      stats,
      pagination=FALSE,
      sortable=FALSE,
      striped=TRUE,
      
      defaultColDef=colDef(
        align="center",
        minWidth=65,
        format=colFormat(digits=0)
      ),
      
      columns=list(
        BA=colDef(format=colFormat(digits=3)),
        OBP=colDef(format=colFormat(digits=3)),
        SLG=colDef(format=colFormat(digits=3)),
        OPS=colDef(format=colFormat(digits=3))
      )
    )
    
  })
  
  # Create Benchmark Comparison Table
  benchmark_table=function(data){
    
    reactable(
      data,
      pagination=FALSE,
      sortable=FALSE,
      striped=TRUE,
      
      defaultColDef=colDef(
        align="center"
      ),
      
      columns=list(
        Metric=colDef(minWidth=100),
        Player=colDef(minWidth=90),
        Benchmark=colDef(minWidth=100),
        
        Result=colDef(
          style=function(value){
            
            if(value=="Meets Benchmark"){
              list(
                color="#29966D",
                fontWeight="bold"
              )
            }else if(value=="Below Standard"){
              list(
                color="#D95F5F",
                fontWeight="bold"
              )
            }else{
              list(color="gray")
            }
            
          },
          minWidth=145
        )
      )
    )
    
  }
  
  # Format Evaluation Results
  benchmark_result=function(pass){
    
    case_when(
      is.na(pass) ~ "Unavailable",
      pass ~ "Above Benchmark",
      TRUE ~ "Below Benchmark"
    )
    
  }
  
  # Plate Discipline Evaluation
  output$screen_discipline=renderReactable({
    
    player=screen_evaluation()
    bench=MLB_benchmark
    
    stats=tibble(
      Metric=c("BB%","BB/K","O-Swing%","Contact%"),
      
      Player=c(
        sprintf("%.2f%%",player$BB_rate*100),
        sprintf("%.3f",player$BB_K),
        sprintf("%.2f%%",player$`O-Swing%`*100),
        sprintf("%.2f%%",player$`Contact%`*100)
      ),
      
      Benchmark=c(
        sprintf("%.2f%%",bench$BB_rate*100),
        sprintf("%.3f",bench$BB_K),
        sprintf("%.2f%%",bench$`O-Swing%`*100),
        sprintf("%.2f%%",bench$`Contact%`*100)
      ),
      
      Result=benchmark_result(
        c(
          player$BB_pass,
          player$BB_K_pass,
          player$Chase_pass,
          player$Contact_pass
        )
      )
    )
    
    benchmark_table(stats)
    
  })
  
  # Power Production Evaluation
  output$screen_power=renderReactable({
    
    player=screen_evaluation()
    bench=MLB_benchmark
    
    stats=tibble(
      Metric=c("HR%","ISO","Hard%"),
      
      Player=c(
        sprintf("%.2f%%",player$HR_rate*100),
        sprintf("%.3f",player$ISO),
        sprintf("%.2f%%",player$`Hard%`*100)
      ),
      
      Benchmark=c(
        sprintf("%.2f%%",bench$HR_rate*100),
        sprintf("%.3f",bench$ISO),
        sprintf("%.2f%%",bench$`Hard%`*100)
      ),
      
      Result=benchmark_result(
        c(
          player$HR_pass,
          player$ISO_pass,
          player$Hard_pass
        )
      )
    )
    
    benchmark_table(stats)
    
  })
  
  # Display Offensive Production
  output$production_score=renderText({
    
    player=screen_evaluation()
    
    sprintf("%.3f OPS",player$OPS)
    
  })
  
  # Display OPS Difference
  output$production_diff=renderText({
    
    player=screen_evaluation()
    
    sprintf("%+.3f vs. MLB Benchmark",player$OPS_diff)
    
  })
  
  # Offensive Production Evaluation
  output$screen_production=renderReactable({
    
    player=screen_evaluation()
    bench=MLB_benchmark
    
    stats=tibble(
      Metric=c("BA","OBP","SLG","OPS"),
      
      Player=sprintf(
        "%.3f",
        c(player$BA,player$OBP,player$SLG,player$OPS)
      ),
      
      Benchmark=sprintf(
        "%.3f",
        c(bench$BA,bench$OBP,bench$SLG,bench$OPS)
      ),
      
      Result=benchmark_result(
        c(
          player$BA>=bench$BA,
          player$OBP>=bench$OBP,
          player$SLG>=bench$SLG,
          player$OPS>=bench$OPS
        )
      )
    )
    
    benchmark_table(stats)
    
  })
  # Filter Model Comparison Results
  research_model_data=reactive({
    
    model_comparison |>
      filter(Outcome==input$research_outcome) |>
      mutate(
        Selected=case_when(
          Outcome=="OPS Gap" &
            Model=="XGBoost" &
            Recipe=="Basic" ~ "Yes",
          
          Outcome=="Road Quality" &
            Model=="Penalized Regression" &
            Recipe=="Feature" ~ "Yes",
          
          TRUE ~ "No"
        )
      )
    
  })
  
  # Model Comparison Plot
  output$research_model_plot=renderPlotly({
    
    req(input$research_metric)
    
    metric=input$research_metric
    
    data=research_model_data() |>
      mutate(
        Model_Recipe=paste(Model,Recipe,sep=" — "),
        Value=.data[[metric]],
        Plot_Order=if(metric=="RMSE") -Value else Value
      )
    
    p=ggplot(
      data,
      aes(
        x=reorder(Model_Recipe,Plot_Order),
        y=Value,
        fill=Selected,
        text=paste0(
          "Model: ",Model,
          "<br>Recipe: ",Recipe,
          "<br>RMSE: ",round(RMSE,5),
          "<br>R²: ",round(R2,4),
          "<br>Selected Model: ",Selected
        )
      )
    )+
      geom_col(width=0.7)+
      coord_flip()+
      scale_fill_manual(
        values=c(
          "Yes"="#33006F",
          "No"="#C4CED4"
        )
      )+
      labs(
        x=NULL,
        y=if(metric=="R2") "R-squared" else "RMSE",
        fill="Selected Model"
      )+
      theme_minimal()
    
    ggplotly(p,tooltip="text")
    
  })
  # Model Comparison Table
  output$research_model_table=renderReactable({
    
    data=research_model_data() |>
      select(Model,Recipe,RMSE,R2,Selected)
    
    reactable(
      data,
      pagination=FALSE,
      striped=TRUE,
      highlight=TRUE,
      
      defaultColDef=colDef(
        align="center"
      ),
      
      columns=list(
        Model=colDef(minWidth=180),
        RMSE=colDef(format=colFormat(digits=5)),
        R2=colDef(
          name="R-squared",
          format=colFormat(digits=4)
        ),
        Selected=colDef(
          name="Selected Model",
          style=function(value){
            if(value=="Yes"){
              list(
                color="#33006F",
                fontWeight="bold"
              )
            }
          }
        )
      )
    )
    })
  
  # Cross-Team GAP Importance Heatmap
  output$research_gap_plot=renderPlotly({
    
    data=gap_importance |>
      mutate(
        Team=factor(
          Team,
          levels=c("COL","LAD","SDP","SFG","ARI","TEX")
        ),
        
        Feature=factor(
          Feature,
          levels=rev(
            c("HR","3B","PA","BB","2B","SO","1B","Age")
          )
        )
      )
    
    p=ggplot(
      data,
      aes(
        x=Team,
        y=Feature,
        fill=Importance,
        text=paste0(
          "Team: ",Team,
          "<br>Predictor: ",Feature,
          "<br>Importance: ",
          round(Importance,2),"%"
        )
      )
    )+
      geom_tile(color="white")+
      geom_text(
        aes(
          label=sprintf("%.1f",Importance),
          color=Importance>=25
        ),
        size=4
      )+
      scale_color_manual(
        values=c("TRUE"="white","FALSE"="black"),
        guide="none"
      )+
      scale_fill_gradient(
        low="#F2EDF8",
        high="#33006F",
        name="Gain (%)"
      )+
      labs(x=NULL,y=NULL)+
      theme_minimal()+
      theme(
        panel.grid=element_blank(),
        axis.text=element_text(size=12)
      )
    
    ggplotly(p,tooltip="text")
    
  })
  
  # Road Quality Variable Importance
  output$research_road_plot=renderPlotly({
    
    data=road_importance |>
      filter(Team==input$research_road_team) |>
      filter(Importance>0) |>
      slice_max(
        order_by=Importance,
        n=5,
        with_ties=FALSE
      )
    
    p=ggplot(
      data,
      aes(
        x=reorder(term,Importance),
        y=estimate,
        fill=Direction,
        text=paste0(
          "Predictor: ",term,
          "<br>Coefficient: ",round(estimate,5),
          "<br>Direction: ",Direction
        )
      )
    )+
      geom_col(width=0.7)+
      geom_hline(yintercept=0,color="gray40")+
      coord_flip()+
      scale_fill_manual(
        values=c(
          "Positive"="#33006F",
          "Negative"="#D95F5F",
          "Zero"="#C4CED4"
        )
      )+
      labs(
        title=paste(
          input$research_road_team,
          "— Top Road Quality Predictors"
        ),
        x=NULL,
        y="Standardized-Predictor Coefficient",
        fill="Direction"
      )+
      theme_minimal()
    
    ggplotly(p,tooltip="text")
    
  })
  
  # Advanced Metrics Coefficient Plot
  output$research_advanced_plot=renderPlotly({
    
    data=advanced_importance |>
      filter(
        Outcome==input$research_advanced_outcome
      )
    
    p=ggplot(
      data,
      aes(
        x=reorder(term,Importance),
        y=estimate,
        fill=Direction,
        text=paste0(
          "Predictor: ",term,
          "<br>Coefficient: ",round(estimate,5),
          "<br>Direction: ",Direction
        )
      )
    )+
      geom_col(width=0.7)+
      geom_hline(yintercept=0,color="gray40")+
      coord_flip()+
      scale_fill_manual(
        values=c(
          "Positive"="#33006F",
          "Negative"="#D95F5F",
          "Zero"="#C4CED4"
        )
      )+
      labs(
        title=paste(
          input$research_advanced_outcome,
          "— Advanced Batting Characteristics"
        ),
        x=NULL,
        y="Standardized-Predictor Coefficient",
        fill="Direction"
      )+
      theme_minimal()
    
    ggplotly(p,tooltip="text")
    
  })
  
  }

shinyApp(ui=ui,server=server)
