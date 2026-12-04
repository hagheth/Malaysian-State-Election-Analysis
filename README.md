# Malaysian State Election Analysis — PRN Comparison

A data analysis project comparing state election results (PRN) across **Melaka**, **Negeri Sembilan**, and **Johor**, covering election results, vote swing, and voter demographics by DUN seat.

---

## States Covered

| State | Elections Compared | DUN Seats |
|-------|-------------------|-----------|
| Melaka | SE-15 (2021) vs SE-16 (2026) | 28 |
| Negeri Sembilan | SE-15 (2023) vs SE-16 (2026) | 36 |
| Johor | SE-15 (2022) vs SE-16 (2026) | 56 |

---

## Power BI Reports

Each state has its own `.pbix` report with 6 pages:

### Page 1 · Results Overview
- Seat count cards by coalition (BN / PH / PN)
- Coalition slicer (2026 Winner filter)
- Clustered bar chart: Seats won by coalition (previous vs 2026)
- Table: All DUN results with winner, majority %, and majority change

### Page 2 · Vote Swing Analysis
- Diverging bar chart: Coalition vote swing (BN / PH / PN) per DUN
- Table: Seats that changed hands (flipped seats)
- DUN slicer for seat-level filtering

### Page 3 · Electorate Demographics
- Cards: Total registered voters (previous election vs 2026)
- Bar chart: New young voters (18–21) by DUN — Top 10
- Stacked bar: Registered voters by ethnicity per DUN — Top 10

### Page 4 · Electoral Segmentation (Map)
- Shape Map of every DUN, coloured by winning coalition, built from the TopoJSON files in `map/`
- Year buttons to switch the map between the previous election and 2026
- "Show flipped seats only" checkbox to keep only seats that changed hands
- Card: number of flipped seats
- Title updates with the selected year
- Tooltips: winner name, party and majority %
- Right-click a seat to drill through to the detail pages

### Page 5 · DUN Detail (Drillthrough)
- Drillthrough from any seat in the table or on the map
- Coalition logos (2021/2022/2023 vs 2026)
- Winner name, party, majority %, vote swing bar chart

### Page 6 · Candidate Results (Drillthrough)
- Drillthrough from any seat on the map; follows the year selected there
- Card: election (SE-15 or SE-16)
- Pie chart: vote share of each candidate
- Table: candidate name, party, coalition and votes, with a total row

---

## Project Structure

```
├── Melaka_State_Election.pbix
├── N9_State_Election.pbix
├── Johor_State_Election.pbix
├── peninsular_2018_dun.geojson   ← DUN boundaries for Peninsular Malaysia (2018)
├── map/                          ← TopoJSON per state, for the Power BI Shape Map
│   ├── mlk_dun.json
│   ├── nsn_dun.json
│   └── jhr_dun.json
├── logo/
│   ├── BN.png
│   ├── PH.png
│   ├── PN.png
│   └── BEBAS.png
├── csv/
│   ├── mlk/
│   │   ├── v_seat_results.csv
│   │   ├── v_swing.csv
│   │   └── v_voter_demog.csv
│   ├── nsn/
│   │   ├── v_seat_results.csv
│   │   ├── v_swing.csv
│   │   └── v_voter_demog.csv
│   └── jhr/
│       ├── v_seat_results.csv
│       ├── v_swing.csv
│       └── v_voter_demog.csv
└── sql/
    ├── mlk/   ← Melaka SQL schema, views, ETL
    ├── nsn/   ← Negeri Sembilan SQL schema, views, ETL
    └── jhr/   ← Johor SQL schema, views, ETL
```

> **Note:** Raw voter roll CSVs (100MB+) are excluded from this repo due to GitHub file size limits. Contact the author for access.

---

## Database

Three MySQL databases, one per state:

| Database | Tables |
|----------|--------|
| `prn_melaka` | election_results, voter_roll_2021, voter_roll_2026 |
| `prn_nsn` | election_results, voter_roll_2023, voter_roll_2026 |
| `prn_jhr` | election_results, voter_roll_2022, voter_roll_2026 |

Each database has 4 views:

| View | Contents |
|------|----------|
| `v_seat_results` | One row per seat per election: winner, majority, coalition vote % |
| `v_swing` | One row per DUN comparing the previous election with 2026 |
| `v_voter_demog` | Registered voters by DUN, ethnicity, sex and age group |
| `v_candidates` | One row per candidate for SE-15 and SE-16: party, coalition, votes, vote % |

### Loading the data

The load scripts read the MySQL password from the `MYSQL_PASSWORD` environment variable. Set it in PowerShell before running a script:

```powershell
$env:MYSQL_PASSWORD = "your-password"
python sql/mlk/03_load_data.py
```

Then run the state's `02_views.sql` in MySQL Workbench to create the views.

### Power BI model additions

- `map_winner`: built in Power Query from `v_swing`, with one row per seat per year. It drives the map and the year buttons.
- `Flip Toggle`: a one-row DAX table behind the "Show flipped seats only" checkbox.

---

## Opening the Reports (No MySQL Required)

All three `.pbix` files read from the exported CSV files in the `csv/` folder — **no MySQL installation needed**. Simply open the `.pbix` file in Power BI Desktop and it will load data from the CSVs directly.

If you move the files to a different folder, update the file path in Power BI: **Transform data → Applied Steps → Source → edit path**.

---

## Recent Updates

- Added the Electoral Segmentation map page (Shape Map with year buttons and a flipped-seats checkbox)
- Added `map/` TopoJSON files, converted from `peninsular_2018_dun.geojson`
- Added the `v_candidates` view and a Candidate Results drillthrough page (vote-share pie, candidate table)
- Load scripts now read the MySQL password from the `MYSQL_PASSWORD` environment variable
- Fixed `.gitignore` (it was saved as UTF-16, which git cannot read) and excluded `dataset/`
- All Power BI reports switched from MySQL to CSV data source (shareable without MySQL)
- Added Negeri Sembilan and Johor analysis (SQL, ETL, Power BI)
- Exported views to `csv/nsn/` and `csv/jhr/` for offline sharing
- Added BEBAS coalition logo (300×200 PNG)
- `v_swing` includes winner name, party, coalition logos, majority %
- `v_voter_demog` age groups: 18-21 · 22-30 · 31-40 · 41-50 · 51-60 · 61+
- DUN Detail drillthrough page added to all reports
- Large raw voter roll CSVs excluded from git tracking

---

## Tools Used
- MySQL 8 · Power BI Desktop · Python 3 · Git · GitHub
