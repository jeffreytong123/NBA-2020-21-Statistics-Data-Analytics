-- Load the cleaned CSV files (made by clean_data.py) into player_stats.
-- Run with psql from the repository root, so the relative paths resolve.

CREATE TEMP TABLE staging (
    player TEXT, team TEXT, espn_rank SMALLINT, position TEXT, games SMALLINT,
    minutes NUMERIC, points NUMERIC, fg_made NUMERIC, fg_attempted NUMERIC, fg_pct NUMERIC,
    three_made NUMERIC, three_attempted NUMERIC, three_pct NUMERIC,
    ft_made NUMERIC, ft_attempted NUMERIC, ft_pct NUMERIC,
    rebounds NUMERIC, assists NUMERIC, steals NUMERIC, blocks NUMERIC, turnovers NUMERIC,
    double_doubles SMALLINT, triple_doubles SMALLINT, per NUMERIC
);

\copy staging FROM 'data/regular_season_2020_21.csv' WITH (FORMAT csv, HEADER true)
INSERT INTO player_stats SELECT 'Regular season', player, team, position, espn_rank, games, minutes, points,
       fg_made, fg_attempted, fg_pct, three_made, three_attempted, three_pct, ft_made, ft_attempted, ft_pct,
       rebounds, assists, steals, blocks, turnovers, double_doubles, triple_doubles, per
FROM staging;

TRUNCATE staging;
\copy staging FROM 'data/postseason_2020_21.csv' WITH (FORMAT csv, HEADER true)
INSERT INTO player_stats SELECT 'Playoffs', player, team, position, espn_rank, games, minutes, points,
       fg_made, fg_attempted, fg_pct, three_made, three_attempted, three_pct, ft_made, ft_attempted, ft_pct,
       rebounds, assists, steals, blocks, turnovers, double_doubles, triple_doubles, per
FROM staging;

SELECT season_type, count(*) AS players FROM player_stats GROUP BY season_type ORDER BY season_type DESC;
