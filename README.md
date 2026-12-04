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

Each state has its own `.pbix` report with 4 main pages and 2 drillthrough pages. The screenshots below are from the Melaka report.

### Page 1 · Results Overview
![Results Overview](screenshots/01_results_overview.png)
- Cards: seats won in 2026 by BN, PH and PN
- Slicer: filter by 2026 winning coalition
- Clustered bar chart: seats won by coalition, SE-15 vs SE-16
- Table: every DUN with the previous and 2026 winner (colour-coded by coalition), winner name and 2026 majority %

### Page 2 · Vote Swing Analysis
![Vote Swing Analysis](screenshots/02_vote_swing.png)
- Diverging bar chart: change in BN, PH and PN vote share per DUN, SE-15 → SE-16
- Slicers: 2026 winning coalition and DUN

### Page 3 · Electorate Demographics
![Electorate Demographics](screenshots/03_voter_demographics.png)
- Cards: registered voters in the previous election and in 2026
- Slicers: election year, DUN, age group and ethnicity
- Stacked bar chart: registered voters by ethnicity for the 10 largest DUNs

### Page 4 · Electoral Segmentation (Map)
![Electoral Segmentation](screenshots/04_electoral_segmentation.png)
- Shape Map of every DUN, coloured by winning coalition, built from the TopoJSON files in `map/`
- Year buttons switch the map between the previous election and 2026; the title follows the year
- "Show flipped seats only" checkbox keeps only the seats that changed hands
- Card: number of seats that flipped in 2026
- Tooltips show the winner name, party and majority %

### Drillthrough · Flip Detail
Right-click a seat and choose **Drill through → Flip Detail** to compare the seat's two elections side by side: winner name, party, coalition logo, majority % and majority count for the previous election and for 2026.

### Drillthrough · Dun Detail
Right-click a seat on the map and choose **Drill through → Dun Detail** to see every candidate in that seat. It follows the year selected on the map: an election card (SE-15 or SE-16), a pie chart of vote share by coalition, and a table of candidates with coalition, party and votes, plus a total.

---

## Project Structure

```
├── Melaka_State_Election.pbix
├── N9_State_Election.pbix
├── Johor_State_Election.pbix
├── peninsular_2018_dun.geojson   ← DUN boundaries for Peninsular Malaysia (2018)
├── screenshots/                  ← report page screenshots used in this README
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
- Added the `v_candidates` view and the Dun Detail drillthrough page (vote-share pie, candidate table)
- Renamed the original DUN Detail drillthrough page to Flip Detail
- Added page screenshots to this README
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
