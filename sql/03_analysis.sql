-- NBA 2020-21: analysis queries
-- The season had 72 games. A player "qualifies" for regular-season leaderboards
-- by playing at least 70% of them: 51 games. Playoff leaderboards use every
-- player in ESPN's playoff table.
--
-- True shooting % (TS%) measures scoring efficiency counting twos, threes and
-- free throws together: points / (2 x (FGA + 0.44 x FTA)).
\pset footer off

\echo '== Q1. Season overview'
SELECT season_type,
       count(*)                     AS players,
       round(avg(games), 1)         AS avg_games,
       round(avg(minutes), 1)       AS avg_minutes,
       round(avg(points), 1)        AS avg_points
FROM player_stats
GROUP BY season_type
ORDER BY season_type DESC;

\echo '== Q2. Regular-season scoring leaders (qualified: 51+ games)'
SELECT player, team, s.games, s.points AS ppg, t.total_points,
       round(100 * s.points / (2 * (s.fg_attempted + 0.44 * s.ft_attempted)), 1) AS ts_pct
FROM player_stats s
JOIN player_totals t USING (season_type, player, team)
WHERE season_type = 'Regular season' AND s.games >= 51
ORDER BY ppg DESC
LIMIT 10;

\echo '== Q3. Most efficient high-volume scorers: best TS% among 20+ ppg (qualified)'
SELECT player, team, points AS ppg, fg_pct, three_pct, ft_pct,
       round(100 * points / (2 * (fg_attempted + 0.44 * ft_attempted)), 1) AS ts_pct
FROM player_stats
WHERE season_type = 'Regular season' AND games >= 51 AND points >= 20
ORDER BY ts_pct DESC
LIMIT 10;

\echo '== Q4. Best three-point shooters: most made per game, with accuracy (qualified)'
SELECT player, team, s.three_made AS threes_per_game, three_attempted AS attempts_per_game,
       three_pct, t.total_threes
FROM player_stats s
JOIN player_totals t USING (season_type, player, team)
WHERE season_type = 'Regular season' AND s.games >= 51
ORDER BY s.three_made DESC, s.three_pct DESC
LIMIT 10;

\echo '== Q5. All-around players: most triple-doubles and double-doubles'
SELECT player, team, games, triple_doubles, double_doubles, points AS ppg, rebounds AS rpg, assists AS apg
FROM player_stats
WHERE season_type = 'Regular season'
ORDER BY triple_doubles DESC, double_doubles DESC
LIMIT 10;

\echo '== Q6. Leading scorer on every team (players who stayed with one team, 40+ games)'
WITH ranked AS (
    SELECT team, player, position, games, points,
           rank() OVER (PARTITION BY team ORDER BY points DESC) AS rnk
    FROM player_stats
    WHERE season_type = 'Regular season' AND team NOT LIKE '%/%' AND games >= 40
)
SELECT team, player, position, games, points AS ppg
FROM ranked
WHERE rnk = 1
ORDER BY ppg DESC;

\echo '== Q7. What each position does: averages for rotation players (20+ minutes, 40+ games)'
SELECT position,
       count(*)                     AS players,
       round(avg(points), 1)        AS ppg,
       round(avg(rebounds), 1)      AS rpg,
       round(avg(assists), 1)       AS apg,
       round(avg(blocks), 2)        AS bpg,
       round(avg(three_attempted), 1) AS threes_attempted,
       round(avg(fg_pct), 1)        AS fg_pct
FROM player_stats
WHERE season_type = 'Regular season' AND minutes >= 20 AND games >= 40
  AND position IN ('PG', 'SG', 'SF', 'PF', 'C')
GROUP BY position
ORDER BY array_position(ARRAY['PG','SG','SF','PF','C'], position);

\echo '== Q8. Playoff scoring leaders (estimated totals)'
SELECT player, team, s.games, s.points AS ppg, t.total_points,
       round(100 * s.points / (2 * (s.fg_attempted + 0.44 * s.ft_attempted)), 1) AS ts_pct
FROM player_stats s
JOIN player_totals t USING (season_type, player, team)
WHERE season_type = 'Playoffs'
ORDER BY t.total_points DESC
LIMIT 10;

\echo '== Q9. Who stepped up in the playoffs? Change in points per game (5+ playoff games)'
WITH both_seasons AS (
    SELECT r.player, p.team,
           r.points AS regular_ppg, p.points AS playoff_ppg,
           round(100 * r.points / (2 * (r.fg_attempted + 0.44 * r.ft_attempted)), 1) AS regular_ts,
           round(100 * p.points / (2 * (p.fg_attempted + 0.44 * p.ft_attempted)), 1) AS playoff_ts
    FROM player_stats r
    JOIN player_stats p ON p.player = r.player AND p.season_type = 'Playoffs'
    WHERE r.season_type = 'Regular season' AND p.games >= 5
)
(SELECT 'Rose' AS direction, player, team, regular_ppg, playoff_ppg, playoff_ppg - regular_ppg AS change,
        regular_ts, playoff_ts
 FROM both_seasons ORDER BY change DESC LIMIT 5)
UNION ALL
(SELECT 'Fell', player, team, regular_ppg, playoff_ppg, playoff_ppg - regular_ppg,
        regular_ts, playoff_ts
 FROM both_seasons ORDER BY playoff_ppg - regular_ppg ASC LIMIT 5);

\echo '== Q10. Look up one player (change the name to look up someone else)'
\set name '''Giannis Antetokounmpo'''
SELECT season_type, team, position, games, minutes, points, rebounds, assists,
       fg_pct, three_pct, ft_pct, per
FROM player_stats
WHERE player = :name
ORDER BY season_type DESC;
