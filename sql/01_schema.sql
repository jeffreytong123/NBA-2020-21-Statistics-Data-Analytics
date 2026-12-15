-- NBA 2020-21 player statistics: schema
-- One row per player per season type. All stats are per-game averages
-- unless the column name says otherwise. Percentages are 0-100.

SET client_min_messages = warning;
DROP VIEW  IF EXISTS player_totals;
DROP TABLE IF EXISTS player_stats;

CREATE TABLE player_stats (
    season_type     TEXT     NOT NULL CHECK (season_type IN ('Regular season', 'Playoffs')),
    player          TEXT     NOT NULL,
    team            TEXT     NOT NULL,  -- ESPN code; "CHI/ORL" means traded mid-season
    position        TEXT     NOT NULL,
    espn_rank       SMALLINT NOT NULL,  -- ESPN's ranking by points per game
    games           SMALLINT NOT NULL CHECK (games > 0),
    minutes         NUMERIC(4,1) NOT NULL,
    points          NUMERIC(4,1) NOT NULL,
    fg_made         NUMERIC(4,1) NOT NULL,
    fg_attempted    NUMERIC(4,1) NOT NULL,
    fg_pct          NUMERIC(4,1) NOT NULL,
    three_made      NUMERIC(4,1) NOT NULL,
    three_attempted NUMERIC(4,1) NOT NULL,
    three_pct       NUMERIC(4,1) NOT NULL,
    ft_made         NUMERIC(4,1) NOT NULL,
    ft_attempted    NUMERIC(4,1) NOT NULL,
    ft_pct          NUMERIC(4,1) NOT NULL,
    rebounds        NUMERIC(4,1) NOT NULL,
    assists         NUMERIC(4,1) NOT NULL,
    steals          NUMERIC(4,1) NOT NULL,
    blocks          NUMERIC(4,1) NOT NULL,
    turnovers       NUMERIC(4,1) NOT NULL,
    double_doubles  SMALLINT NOT NULL,  -- season count, not per game
    triple_doubles  SMALLINT NOT NULL,  -- season count, not per game
    per             NUMERIC(5,2),       -- Player Efficiency Rating; ESPN did not publish it for the playoffs
    PRIMARY KEY (season_type, player, team)
);

-- Season totals estimated as per-game average x games played.
-- ESPN rounds averages to one decimal, so totals can be off by a few points.
CREATE VIEW player_totals AS
SELECT season_type, player, team, position, games,
       round(points     * games) AS total_points,
       round(rebounds   * games) AS total_rebounds,
       round(assists    * games) AS total_assists,
       round(three_made * games) AS total_threes,
       round(minutes    * games) AS total_minutes
FROM player_stats;
