"""Clean the raw ESPN player stats exports into tidy CSV files.

ESPN's table glues each player's team onto the end of their name
(e.g. "Stephen CurryGS", "Jordan BellWSH/GS" for a traded player).
This script splits that into separate player and team columns, renames
the columns to readable snake_case, and marks values ESPN left blank.

Usage:  python3 clean_data.py
Reads:  data/raw/regular_season_espn.csv, data/raw/postseason_espn.csv
Writes: data/regular_season_2020_21.csv, data/postseason_2020_21.csv
"""
import csv
import re
from pathlib import Path

ROOT = Path(__file__).parent

# ESPN team abbreviations, 2020-21 season.
TEAMS = {
    "ATL", "BKN", "BOS", "CHA", "CHI", "CLE", "DAL", "DEN", "DET", "GS",
    "HOU", "IND", "LAC", "LAL", "MEM", "MIA", "MIL", "MIN", "NO", "NY",
    "OKC", "ORL", "PHI", "PHX", "POR", "SA", "SAC", "TOR", "UTAH", "WSH",
}

# Team codes are matched longest-first so "UTAH" wins over a shorter code.
_codes = "|".join(sorted(TEAMS, key=len, reverse=True))
NAME_TEAM = re.compile(rf"^(?P<player>.+?)(?P<team>(?:{_codes})(?:/(?:{_codes}))*)$")

COLUMNS = {
    "RK": "espn_rank", "POS": "position", "GP": "games", "MIN": "minutes",
    "PTS": "points", "FGM": "fg_made", "FGA": "fg_attempted", "FG%": "fg_pct",
    "3PM": "three_made", "3PA": "three_attempted", "3P%": "three_pct",
    "FTM": "ft_made", "FTA": "ft_attempted", "FT%": "ft_pct",
    "REB": "rebounds", "AST": "assists", "STL": "steals", "BLK": "blocks",
    "TO": "turnovers", "DD2": "double_doubles", "TD3": "triple_doubles", "PER": "per",
}
OUT_HEADER = ["player", "team"] + list(COLUMNS.values())


def split_name(raw: str) -> tuple[str, str]:
    m = NAME_TEAM.match(raw.strip())
    if not m:
        raise ValueError(f"Could not find a team code at the end of {raw!r}")
    return m["player"].strip(), m["team"]


def clean(src: Path, dst: Path, per_available: bool) -> int:
    with src.open(newline="", encoding="utf-8") as f:
        rows = list(csv.DictReader(f))
    with dst.open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(OUT_HEADER)
        for r in rows:
            player, team = split_name(r["NAME"])
            values = [r[k].strip() for k in COLUMNS]
            if not per_available:
                values[-1] = ""  # ESPN shows 0 for every player: PER was not published
            w.writerow([player, team] + values)
    return len(rows)


if __name__ == "__main__":
    out = ROOT / "data"
    n1 = clean(out / "raw" / "regular_season_espn.csv", out / "regular_season_2020_21.csv", per_available=True)
    n2 = clean(out / "raw" / "postseason_espn.csv", out / "postseason_2020_21.csv", per_available=False)
    print(f"Cleaned {n1} regular-season rows and {n2} postseason rows.")
