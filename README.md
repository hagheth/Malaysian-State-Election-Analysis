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

Each state has its own `.pbix` report with 4 pages:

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

### Page 4 · DUN Detail (Drillthrough)
- Drillthrough from any seat in the table
- Coalition logos (2021/2022/2023 vs 2026)
- Winner name, party, majority %, vote swing bar chart

---

## Project Structure

```
├── Melaka_State_Election.pbix
├── N9_State_Election.pbix
├── Johor_State_Election.pbix
├── peninsular_2018_dun.geojson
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

Each database has 3 views: `v_seat_results`, `v_swing`, `v_voter_demog`

---

## Opening the Reports (No MySQL Required)

All three `.pbix` files read from the exported CSV files in the `csv/` folder — **no MySQL installation needed**. Simply open the `.pbix` file in Power BI Desktop and it will load data from the CSVs directly.

If you move the files to a different folder, update the file path in Power BI: **Transform data → Applied Steps → Source → edit path**.

---

## Recent Updates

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
