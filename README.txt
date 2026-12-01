FIT5147 DVP — Beyond the Scoreline

FILES
- app.R
- data/team_season_final.csv
- data/player_season_final.csv

REQUIRED R PACKAGES
shiny
readr
dplyr
tidyr
ggplot2
plotly

HOW TO RUN
1. Open the project folder in RStudio.
2. Ensure the working directory is the folder containing app.R.
3. Open app.R.
4. Click Run App, or run the complete script.

DATA
The application reads only from the two local CSV files in the data folder.
No API, database, or live scraping is required.

INTERACTIONS
- Select season using the global Season control.
- Select a club using the global Club control or click a point on the Resources plot.
- Use Player Position on the Recognition page.
- Hover over chart elements for details.
- Navigate using Performance, Resources, Recognition, and Takeaway tabs.

INTERPRETATION
Visualisations show associations in the submitted datasets and should not be interpreted as causal effects.
The 2024/25 Champions League league-phase format differs from the earlier seasons and should be compared cautiously.
