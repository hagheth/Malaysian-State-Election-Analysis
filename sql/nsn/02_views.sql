USE prn_nsn;

DROP VIEW IF EXISTS v_seat_results;

CREATE VIEW v_seat_results AS
SELECT
    base.election, base.election_date, base.seat,
    base.winner_name, base.winner_party, base.winner_coalition,
    base.winner_votes, base.total_votes,
    base.winner_votes - runner.runner_votes AS majority,
    ROUND((base.winner_votes - runner.runner_votes) / NULLIF(base.total_votes,0) * 100, 1) AS majority_pct,
    base.pct_BN, base.pct_PH, base.pct_PN, base.pct_BEBAS, base.num_candidates
FROM (
    SELECT
        r.election, r.election_date, r.seat,
        MAX(CASE WHEN r.result='won' THEN r.candidate_name END) AS winner_name,
        MAX(CASE WHEN r.result='won' THEN r.party END)          AS winner_party,
        MAX(CASE WHEN r.result='won' THEN r.coalition END)      AS winner_coalition,
        MAX(CASE WHEN r.result='won' THEN r.votes END)          AS winner_votes,
        SUM(r.votes) AS total_votes,
        ROUND(SUM(CASE WHEN r.coalition='BN'    THEN r.votes ELSE 0 END)/NULLIF(SUM(r.votes),0)*100,2) AS pct_BN,
        ROUND(SUM(CASE WHEN r.coalition='PH'    THEN r.votes ELSE 0 END)/NULLIF(SUM(r.votes),0)*100,2) AS pct_PH,
        ROUND(SUM(CASE WHEN r.coalition='PN'    THEN r.votes ELSE 0 END)/NULLIF(SUM(r.votes),0)*100,2) AS pct_PN,
        ROUND(SUM(CASE WHEN r.coalition='ALONE' THEN r.votes ELSE 0 END)/NULLIF(SUM(r.votes),0)*100,2) AS pct_BEBAS,
        COUNT(*) AS num_candidates
    FROM election_results r
    WHERE r.state = 'Negeri Sembilan'
    GROUP BY r.election, r.election_date, r.seat
) base
JOIN (
    SELECT election, seat, MAX(votes) AS runner_votes
    FROM election_results
    WHERE state = 'Negeri Sembilan' AND result NOT IN ('won','won_uncontested')
    GROUP BY election, seat
) runner ON runner.election = base.election AND runner.seat = base.seat;

CREATE OR REPLACE VIEW v_swing AS
SELECT
    s15.seat,
    s15.winner_name    AS winner_name_2023,
    s16.winner_name    AS winner_name_2026,
    s15.winner_party   AS winner_party_2023,
    s16.winner_party   AS winner_party_2026,
    s15.winner_coalition AS winner_2023,
    s16.winner_coalition AS winner_2026,
    CASE s15.winner_coalition
        WHEN 'BN'    THEN 'https://raw.githubusercontent.com/hagheth/Melaka-State-Electorial-Analysis-2021-vs-2026-/main/logo/BN.png'
        WHEN 'PH'    THEN 'https://raw.githubusercontent.com/hagheth/Melaka-State-Electorial-Analysis-2021-vs-2026-/main/logo/PH.png'
        WHEN 'PN'    THEN 'https://raw.githubusercontent.com/hagheth/Melaka-State-Electorial-Analysis-2021-vs-2026-/main/logo/PN.png'
        WHEN 'ALONE' THEN 'https://raw.githubusercontent.com/hagheth/Melaka-State-Electorial-Analysis-2021-vs-2026-/main/logo/BEBAS.png'
    END AS coalition_logo_2023,
    CASE s16.winner_coalition
        WHEN 'BN'    THEN 'https://raw.githubusercontent.com/hagheth/Melaka-State-Electorial-Analysis-2021-vs-2026-/main/logo/BN.png'
        WHEN 'PH'    THEN 'https://raw.githubusercontent.com/hagheth/Melaka-State-Electorial-Analysis-2021-vs-2026-/main/logo/PH.png'
        WHEN 'PN'    THEN 'https://raw.githubusercontent.com/hagheth/Melaka-State-Electorial-Analysis-2021-vs-2026-/main/logo/PN.png'
        WHEN 'ALONE' THEN 'https://raw.githubusercontent.com/hagheth/Melaka-State-Electorial-Analysis-2021-vs-2026-/main/logo/BEBAS.png'
    END AS coalition_logo_2026,
    CASE WHEN s15.winner_coalition != s16.winner_coalition THEN 1 ELSE 0 END AS flipped,
    s15.majority AS majority_2023, s16.majority AS majority_2026,
    s16.majority - s15.majority AS majority_change,
    ROUND(s15.majority / NULLIF(s15.total_votes,0) * 100, 1) AS majority_pct_2023,
    ROUND(s16.majority / NULLIF(s16.total_votes,0) * 100, 1) AS majority_pct_2026,
    ROUND((s16.majority/NULLIF(s16.total_votes,0)*100) - (s15.majority/NULLIF(s15.total_votes,0)*100), 1) AS majority_pct_change,
    s15.total_votes AS total_votes_2023, s16.total_votes AS total_votes_2026,
    s16.total_votes - s15.total_votes AS voter_growth,
    s15.pct_BN AS bn_2023, s16.pct_BN AS bn_2026, s16.pct_BN - s15.pct_BN AS bn_swing,
    s15.pct_PH AS ph_2023, s16.pct_PH AS ph_2026, s16.pct_PH - s15.pct_PH AS ph_swing,
    s15.pct_PN AS pn_2023, s16.pct_PN AS pn_2026, s16.pct_PN - s15.pct_PN AS pn_swing
FROM v_seat_results s15
JOIN v_seat_results s16 ON s15.seat = s16.seat
WHERE s15.election = 'SE-15' AND s16.election = 'SE-16';

CREATE OR REPLACE VIEW v_voter_demog AS
SELECT
    '2023' AS election_year, dun, ethnicity, sex,
    CASE ethnicity
        WHEN 'Malay' THEN 1 WHEN 'Chinese' THEN 2 WHEN 'Indian' THEN 3
        WHEN 'Orang Asli' THEN 4 WHEN 'Bumi Sarawak' THEN 5 WHEN 'Bumi Sabah' THEN 6 ELSE 7
    END AS ethnicity_order,
    CASE
        WHEN (2023 - birth_year) BETWEEN 18 AND 21 THEN '18-21'
        WHEN (2023 - birth_year) BETWEEN 22 AND 30 THEN '22-30'
        WHEN (2023 - birth_year) BETWEEN 31 AND 40 THEN '31-40'
        WHEN (2023 - birth_year) BETWEEN 41 AND 50 THEN '41-50'
        WHEN (2023 - birth_year) BETWEEN 51 AND 60 THEN '51-60'
        ELSE '61+'
    END AS age_group,
    COUNT(*) AS voters
FROM voter_roll_2023
GROUP BY election_year, dun, ethnicity, ethnicity_order, sex, age_group

UNION ALL

SELECT
    '2026' AS election_year, dun, ethnicity, sex,
    CASE ethnicity
        WHEN 'Malay' THEN 1 WHEN 'Chinese' THEN 2 WHEN 'Indian' THEN 3
        WHEN 'Orang Asli' THEN 4 WHEN 'Bumi Sarawak' THEN 5 WHEN 'Bumi Sabah' THEN 6 ELSE 7
    END AS ethnicity_order,
    CASE
        WHEN (2026 - birth_year) BETWEEN 18 AND 21 THEN '18-21'
        WHEN (2026 - birth_year) BETWEEN 22 AND 30 THEN '22-30'
        WHEN (2026 - birth_year) BETWEEN 31 AND 40 THEN '31-40'
        WHEN (2026 - birth_year) BETWEEN 41 AND 50 THEN '41-50'
        WHEN (2026 - birth_year) BETWEEN 51 AND 60 THEN '51-60'
        ELSE '61+'
    END AS age_group,
    COUNT(*) AS voters
FROM voter_roll_2026
GROUP BY election_year, dun, ethnicity, ethnicity_order, sex, age_group;

-- One row per candidate per election (SE-15 and SE-16), for the
-- vote-share pie charts on the DUN Detail drillthrough page.
CREATE OR REPLACE VIEW v_candidates AS
SELECT
    election,
    YEAR(election_date) AS year,
    seat,
    candidate_name AS candidate,
    CONCAT(COALESCE(NULLIF(name_on_ballot, ''), candidate_name), ' (', party, ')') AS candidate_label,
    party,
    coalition,
    votes,
    ROUND(votes_perc, 2) AS votes_pct,
    result
FROM election_results
WHERE state = 'Negeri Sembilan'
  AND election IN ('SE-15', 'SE-16')
ORDER BY year, seat, votes DESC;
