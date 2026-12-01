# ⚽ Beyond the Scoreline

### What Drives Champions League Success?

An interactive **R Shiny data visualisation project** exploring how on-field performance, estimated squad market value, and individual player contributions relate to **UEFA Champions League progression** and **Ballon d'Or recognition**.

The project analyses Champions League seasons from **2021/22 to 2024/25** and combines club-level and player-level data into a guided interactive narrative.

---

## 📌 Project Overview

Success in the UEFA Champions League is influenced by more than just the final scoreline.

This project explores three complementary dimensions:

- **Performance** — How do attacking, passing and defensive characteristics vary with tournament progression?
- **Resources** — Is estimated squad market value associated with deeper Champions League progression?
- **Recognition** — Are stronger Champions League player contributions associated with higher Ballon d'Or rankings?

The application is designed as a guided story:

**Performance → Resources → Recognition → Takeaway**

The visualisation focuses on **associations rather than causal relationships**.

---

## 🔍 Research Questions

### 1. Performance
What combinations of attacking, ball-use and defensive characteristics distinguish clubs that progress further in the Champions League?

### 2. Resources
How does estimated squad market value relate to Champions League progression?

### 3. Recognition
How are player Champions League contributions, including goals, assists and goal contributions per 90 minutes, associated with Ballon d'Or rankings?

---

## 📊 Interactive Views

### 🟦 Performance

A heatmap compares progression stages using six club-performance characteristics:

- Goals per match
- Shots on target per match
- Pass accuracy
- Tackles per match
- Saves per match
- Clean-sheet rate

Metrics are standardised within each season to allow meaningful visual comparison across variables with different units.

Users can select a club and see its progression stage highlighted.

---

### 💰 Resources

An interactive scatter plot compares:

**Estimated Squad Market Value ↔ Champions League Progression**

Each point represents a club.

Features include:

- Logarithmic squad-value scale
- Interactive hover information
- Club selection by clicking directly on the chart
- Linked club context across the application

---

### 🏆 Recognition

This view compares:

**UCL Goal Contributions per 90 ↔ Ballon d'Or Ranking**

Each point represents an eligible Ballon d'Or nominee who participated in the corresponding Champions League season.

Users can:

- Filter players by position
- Inspect player statistics using hover interactions
- Highlight players associated with the selected club
- Compare recognition patterns between seasons

The ranking axis is reversed so that **Ballon d'Or rank 1 appears at the top**.

---

### 📌 Takeaway

The final page combines the three analytical perspectives.

For the selected season, the application dynamically reports:

- Strongest performance association with progression
- Squad market value association with progression
- UCL G+A/90 association with Ballon d'Or ranking
- Selected club progression
- Estimated squad value
- Goals per match
- Number of eligible Ballon d'Or nominees

For example, in **2024/25**:

- Performance association: **ρ ≈ 0.80**
- Resources association: **ρ ≈ 0.73**
- Recognition association: **ρ ≈ -0.11**

These results suggest that team performance and squad resources showed comparatively stronger relationships with progression in this season, while individual goal contributions alone had a much weaker relationship with Ballon d'Or ranking.

---

## 🧠 Analytical Approach

The project uses **Spearman rank correlation** to examine monotonic associations involving tournament progression and ranking variables.

The application also performs:

- Season-level filtering
- Club-level aggregation
- Player eligibility filtering
- Per-90 contribution analysis
- Within-season standardisation
- Dynamic ranking and association calculations
- Linked reactive selections across multiple views

Special consideration is given to the **2024/25 Champions League format change**, where the traditional group stage was replaced by the league phase.

---

## 🛠️ Technologies

- **R**
- **R Shiny**
- **ggplot2**
- **Plotly**
- **dplyr**
- **tidyr**
- **readr**

---

## 📂 Project Structure

```text
beyond-the-scoreline/
│
├── app.R
├── README.md
├── .gitignore
│
└── data/
    ├── team_season_final.csv
    └── player_season_final.csv
```

### `team_season_final.csv`

Contains club-season level data including:

- Champions League progression
- Performance statistics
- Estimated squad market value

### `player_season_final.csv`

Contains player-season level data including:

- Champions League goals
- Assists
- Goal contributions per 90
- Player position
- Club context
- Ballon d'Or ranking

---

## ▶️ Running the Application

### 1. Clone the repository

```bash
git clone https://github.com/arham-chowdary/beyond-the-scoreline.git
```

### 2. Open the project directory

```bash
cd beyond-the-scoreline
```

### 3. Install the required R packages

```r
install.packages(c(
  "shiny",
  "readr",
  "dplyr",
  "tidyr",
  "ggplot2",
  "plotly"
))
```

### 4. Run the application

Open `app.R` in RStudio and click:

**Run App**

Alternatively:

```r
shiny::runApp()
```

---

## 📚 Data Sources

The processed datasets were derived from publicly available football datasets and statistics.

### Transfermarkt-derived data

**dcaribou — Transfermarkt Datasets**

https://github.com/dcaribou/transfermarkt-datasets

Used for club, player and estimated market-value information.

### UEFA Champions League

**UEFA Champions League Statistics**

https://www.uefa.com/uefachampionsleague/

Used for Champions League performance context and statistics.

### Ballon d'Or

**SpoicyCurri — Ballon-d-ata**

https://github.com/SpoicyCurri/ballon-d-ata

Used for Ballon d'Or nominee and ranking information.

---

## 🎨 Visualisation Design

The interface was developed using the **Five Design Sheet methodology**.

Multiple design alternatives were explored before implementation, including:

- Heatmaps
- Scatter plots
- Box plots
- Lollipop charts
- Geographic maps
- Network graphs
- Timelines
- Sankey diagrams
- Bubble charts
- Radar charts
- Parallel coordinates
- Treemaps

The final design prioritised:

- Clear visual hierarchy
- Familiar visual encodings
- Linked interaction
- Details on demand
- Guided narrative structure
- Reduced visual clutter
- Accessibility for football fans and data-curious users

---

## ⚠️ Interpretation

The relationships presented in this project are **associative and should not be interpreted as causal**.

For example:

- Higher squad market value does not necessarily cause Champions League success.
- Goal contributions alone do not determine Ballon d'Or recognition.
- Tournament structure, opposition strength, player roles and many other factors may influence the observed relationships.

---

## 🎓 Academic Context

Developed as part of:

**FIT5147 — Data Exploration and Visualisation**  
Master of Data Science  
Monash University

The GitHub repository presents the technical implementation as a portfolio project.

---

## 👤 Author

**Arham Chowdary**  
Master of Data Science  
Monash University

GitHub: [@arham-chowdary](https://github.com/arham-chowdary)

---

## ⭐ Project Goal

The aim of *Beyond the Scoreline* is to demonstrate how interactive visualisation can transform multiple football datasets into a coherent analytical narrative — helping users explore not only **who succeeds in the Champions League, but what characteristics are associated with that success**.
