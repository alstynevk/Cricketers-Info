/* ============================================================================
   PROJECT: Global Cricket Talent & Data Quality Analytics
   DIALECT: Microsoft SQL Server (T-SQL)
   DATASET: players_data_with_all_info.csv (17,385 rows)
   ============================================================================ */

-- 1. CREATE ANALYTICAL VIEW WITH DATA CLEANING & ROLE STANDARDIZATION
CREATE OR ALTER VIEW dbo.vw_Players_Clean AS
SELECT
    id AS PlayerID,
    fullname AS PlayerName,
    CASE WHEN gender = 'm' THEN 'Male' ELSE 'Female' END AS Gender,
    continent_name AS Continent,
    country_name AS Country,

    -- Safe Date Parsing (handles '0000-00-00' and malformed years like '0992-12-03')
    TRY_CONVERT(DATE, dateofbirth, 105) AS CleanDOB,

    -- Flag Placeholder Jan 1 DOBs (2000–2004 spike)
    CASE
        WHEN dateofbirth IN ('01-01-2000','01-01-2001','01-01-2002','01-01-2003','01-01-2004')
             OR TRY_CONVERT(DATE, dateofbirth, 105) IS NULL
        THEN 1 ELSE 0
    END AS IsPlaceholderDOB,

    -- Standardize 8 granular positions into 4 core cricket roles
    CASE
        WHEN position IN ('Batsman', 'Middle Order Batter', 'Top Order Batter') THEN 'Batsman'
        WHEN position IN ('Allrounder', 'Bowling Allrounder', 'Batting Allrounder') THEN 'Allrounder'
        WHEN position = 'Bowler' THEN 'Bowler'
        WHEN position = 'Wicketkeeper' THEN 'Wicketkeeper'
        ELSE 'Other'
    END AS StandardizedRole,

    COALESCE(battingstyle, 'Unknown') AS BattingStyle,
    COALESCE(bowlingstyle, 'Unknown') AS BowlingStyle,

    -- Categorize Bowling into Pace vs. Spin
    CASE
        WHEN bowlingstyle IS NULL THEN 'Unknown'
        WHEN LOWER(bowlingstyle) LIKE '%fast%' OR LOWER(bowlingstyle) LIKE '%medium%' THEN 'Pace / Seam'
        ELSE 'Spin'
    END AS BowlingCategory,

    -- Profile Image Completeness Flag
    CASE WHEN image_path LIKE '%placeholder.png%' THEN 0 ELSE 1 END AS HasCustomPhoto,
    TRY_CONVERT(DATETIMEOFFSET, updated_at) AS UpdatedTimestamp
FROM dbo.raw_cricket_players;
GO

-- 2. DATA QUALITY & COMPLETENESS AUDIT BY CONTINENT
SELECT
    Continent,
    COUNT(*) AS TotalPlayers,
    CAST(100.0 * AVG(CAST(IsPlaceholderDOB AS FLOAT)) AS DECIMAL(5,1)) AS PlaceholderDOB_Pct,
    CAST(100.0 * SUM(CASE WHEN BattingStyle <> 'Unknown' THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,1)) AS BattingPopulated_Pct,
    CAST(100.0 * SUM(CASE WHEN BowlingStyle <> 'Unknown' THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,1)) AS BowlingPopulated_Pct,
    CAST(100.0 * AVG(CAST(HasCustomPhoto AS FLOAT)) AS DECIMAL(5,1)) AS CustomPhoto_Pct
FROM dbo.vw_Players_Clean
GROUP BY Continent
ORDER BY TotalPlayers DESC;

-- 3. TOP 10 COUNTRIES WITH RUNNING SHARE & COMPLETENESS (CTE + WINDOW FUNCTIONS)
WITH CountryStats AS (
    SELECT
        Country,
        Continent,
        COUNT(*) AS PlayerCount,
        SUM(CASE WHEN Gender = 'Female' THEN 1 ELSE 0 END) AS FemalePlayers,
        SUM(CASE WHEN BattingStyle <> 'Unknown' THEN 1 ELSE 0 END) AS KnownBatting
    FROM dbo.vw_Players_Clean
    GROUP BY Country, Continent
)
SELECT TOP 10
    DENSE_RANK() OVER (ORDER BY PlayerCount DESC) AS GlobalRank,
    Country,
    Continent,
    PlayerCount,
    CAST(100.0 * PlayerCount / SUM(PlayerCount) OVER () AS DECIMAL(5,2)) AS GlobalShare_Pct,
    CAST(100.0 * FemalePlayers / PlayerCount AS DECIMAL(5,1)) AS Female_Pct,
    CAST(100.0 * KnownBatting / PlayerCount AS DECIMAL(5,1)) AS BattingCompleteness_Pct
FROM CountryStats
ORDER BY PlayerCount DESC;

-- 4. CLEAN AGE DEMOGRAPHICS BY STANDARDIZED ROLE (EXCLUDING PLACEHOLDER DOBS)
SELECT
    StandardizedRole,
    COUNT(*) AS ValidAgePlayers,
    CAST(AVG(DATEDIFF(DAY, CleanDOB, '2026-12-03') / 365.25) AS DECIMAL(4,1)) AS AvgAgeYears,
    MIN(DATEDIFF(YEAR, CleanDOB, '2026-12-03')) AS MinAge,
    MAX(DATEDIFF(YEAR, CleanDOB, '2026-12-03')) AS MaxAge
FROM dbo.vw_Players_Clean
WHERE IsPlaceholderDOB = 0
  AND DATEDIFF(YEAR, CleanDOB, '2026-12-03') BETWEEN 15 AND 60
GROUP BY StandardizedRole
ORDER BY ValidAgePlayers DESC;

-- 5. TACTICAL SKILL MIX: BATTING HAND & BOWLING CATEGORY
SELECT
    BowlingCategory,
    COUNT(*) AS PlayerCount,
    CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5,2)) AS ShareOfKnown_Pct
FROM dbo.vw_Players_Clean
WHERE BowlingCategory <> 'Unknown'
GROUP BY BowlingCategory
ORDER BY PlayerCount DESC;