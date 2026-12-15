# NBA 2020-21 Player Statistics: SQL Analysis

An analysis of every player's per-game stats from the 2020-21 NBA season, regular season and playoffs, built in **PostgreSQL**. Raw stats are cleaned with a short Python script, loaded into a single well-typed table, then queried with CTEs, window functions, joins and views.

**Data source:** ESPN player stats for the [regular season](https://www.espn.com/nba/stats/player/_/season/2021/seasontype/2) (534 players) and [playoffs](https://www.espn.com/nba/stats/player/_/season/2021/seasontype/3) (57 players).

## Key findings

| | |
|---|---|
| **Top scorer** | Stephen Curry, 32.0 points per game, also the most efficient high-volume scorer (65.4% true shooting) |
| **Best shooter** | Curry again: 5.3 threes a game on 42.1%, about 334 in total, 50 more than anyone else |
| **Triple-double king** | Russell Westbrook, 38 triple-doubles, more than twice as many as anyone else (Nikola Jokic, 16) |
| **Playoff leader** | Giannis Antetokounmpo, about 634 playoff points (30.2 a game) on the way to the title |
| **Biggest playoff jump** | Ja Morant, from 19.1 to 30.2 points per game (+11.1) |

- **Volume and efficiency went together at the top.** 7 of the 10 leading scorers had a true shooting percentage above 60%, well above typical efficiency.
- **Positions are still distinct.** Centers average 8.7 rebounds and 1.2 blocks but only 1.5 three-point attempts a game; point guards lead in assists (5.4) and scoring (16.1).
- **Milwaukee's depth won it.** Three Bucks (Giannis, Khris Middleton, Jrue Holiday) are in the top 7 for total playoff points.
- **Brooklyn's stars moved in different directions.** Kevin Durant's scoring rose by 7.4 points per game in the playoffs while Kyrie Irving's and James Harden's both fell.

Full output of every query: [`results/analysis_output.txt`](results/analysis_output.txt).

## How it works

```
data/raw/               ESPN exports, exactly as copied
clean_data.py           splits "Stephen CurryGS" into player + team, renames columns
data/*.csv              cleaned data
sql/01_schema.sql       player_stats table + player_totals view
sql/02_load.sql         loads both CSVs into player_stats
sql/03_analysis.sql     10 analysis questions
results/                output of the analysis
reports/                Word report of the season leaders and the original Power BI file
reports/powerbi/        Power BI dashboard (project format, opens in Power BI Desktop)
```

### Data cleaning

- ESPN joins each player's team code onto the end of their name (`Stephen CurryGS`, and `Jordan BellWSH/GS` for traded players). `clean_data.py` matches the end of each name against the 30 team codes and splits it into its own column. All 591 rows split cleanly, including names that end in capitals such as `Brian Bowen II`.
- ESPN shows a Player Efficiency Rating of 0 for every playoff player because it doesn't publish PER for the playoffs. These values are stored as empty (NULL), not 0, so they can't distort an average.
- Columns get readable names (`3P%` becomes `three_pct`) and both seasons go into one table with a `season_type` column, so regular season and playoffs can be compared with a single join.

### Definitions

- **Qualified player:** played at least 51 of the 72 regular-season games (70%), the same rule ESPN uses for its leaderboards.
- **True shooting % (TS%):** points ÷ (2 × (field goal attempts + 0.44 × free throw attempts)). It measures scoring efficiency across twos, threes and free throws together.
- **Season totals** are estimated as per-game average × games played. ESPN rounds averages to one decimal, so a total can be off by a few points.

## Power BI dashboard

`reports/powerbi/NBA 2020-21 Dashboard.pbip` is a five-page dashboard:

| Page | What it shows |
|---|---|
| Regular season leaders | Summary cards and top 10 in points, rebounds, assists, steals, blocks and PER |
| Playoff leaders | The same for the playoffs, with total playoff points in place of PER |
| Shooting | FG%, 3P% and FT% leaders (with minimum attempts), true shooting %, and a scoring volume vs efficiency scatter |
| Regular season vs playoffs | Top playoff scorers next to their regular-season averages, the biggest playoff scoring increases, and a table of every player in both |
| All-around and positions | Double-doubles, triple-doubles, turnovers, and averages by position |

The cleaned data is embedded in the file, so it needs no setup. Open the `.pbip` file in Power BI Desktop and select **Refresh** once to load the data.

## Run it yourself

Requires Python 3 and PostgreSQL 13 or newer.

```bash
createdb nba
PGDATABASE=nba ./run_all.sh
```

To look up a different player, change the name in the last query of `sql/03_analysis.sql`.
