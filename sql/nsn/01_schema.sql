-- ============================================================
--  PRN NEGERI SEMBILAN Database Schema
--  Covers: SE-15 (2023) and SE-16 (2026)
-- ============================================================

CREATE DATABASE IF NOT EXISTS prn_nsn
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE prn_nsn;

CREATE TABLE IF NOT EXISTS election_results (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    election_date   DATE,
    election        VARCHAR(20),
    state           VARCHAR(50),
    seat            VARCHAR(50),
    ballot_order    TINYINT,
    candidate_uid   VARCHAR(10),
    name_on_ballot  VARCHAR(150),
    candidate_name  VARCHAR(150),
    sex             CHAR(1),
    ethnicity       VARCHAR(30),
    age             TINYINT,
    party_on_ballot VARCHAR(30),
    party_uid       VARCHAR(20),
    party           VARCHAR(30),
    coalition_uid   VARCHAR(20),
    coalition       VARCHAR(20),
    votes           INT,
    votes_perc      DECIMAL(8,4),
    rank_pos        TINYINT,
    result          VARCHAR(30),
    INDEX idx_election  (election),
    INDEX idx_seat      (seat),
    INDEX idx_coalition (coalition),
    INDEX idx_result    (result)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS voter_roll_2023 (
    id                  INT AUTO_INCREMENT PRIMARY KEY,
    uid                 VARCHAR(20),
    birth_year          SMALLINT,
    sex                 VARCHAR(10),
    ethnicity           VARCHAR(30),
    ethnicity_modelled  TINYINT(1),
    state               VARCHAR(50),
    parlimen            VARCHAR(50),
    dun                 VARCHAR(50),
    dm_vr               VARCHAR(80),
    dm                  VARCHAR(80),
    pm                  VARCHAR(150),
    saluran             TINYINT,
    INDEX idx_dun       (dun),
    INDEX idx_ethnicity (ethnicity),
    INDEX idx_sex       (sex),
    INDEX idx_birth     (birth_year)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS voter_roll_2026 (
    id                  INT AUTO_INCREMENT PRIMARY KEY,
    uid                 VARCHAR(20),
    birth_year          SMALLINT,
    sex                 VARCHAR(10),
    ethnicity           VARCHAR(30),
    ethnicity_modelled  TINYINT(1),
    state               VARCHAR(50),
    parlimen            VARCHAR(50),
    dun                 VARCHAR(50),
    dm_vr               VARCHAR(80),
    dm                  VARCHAR(80),
    pm                  VARCHAR(150),
    saluran             TINYINT,
    INDEX idx_dun       (dun),
    INDEX idx_ethnicity (ethnicity),
    INDEX idx_sex       (sex),
    INDEX idx_birth     (birth_year)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
