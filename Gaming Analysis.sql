SELECT *
FROM gaming_players
LIMIT 10;

SELECT COUNT(*)
FROM gaming_players;

-- 1. Player Distribution by Game Genre
SELECT
    "GameGenre",
    COUNT(*) AS total_players,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS player_percentage
FROM gaming_players
GROUP BY "GameGenre"
ORDER BY total_players DESC;

-- 2. Average Gaming Behaviour by Genre
SELECT
    "GameGenre",
    ROUND(AVG("PlayTimeHours")::numeric, 2) AS avg_playtime,
    ROUND(AVG("SessionsPerWeek"), 2) AS avg_sessions,
    ROUND(AVG("AvgSessionDurationMinutes"), 2) AS avg_session_duration
FROM gaming_players
GROUP BY "GameGenre"
ORDER BY avg_playtime DESC;

-- 3. Player Engagement Distribution
SELECT
    "EngagementLevel",
    COUNT(*) AS total_players,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS engagement_percentage
FROM gaming_players
GROUP BY "EngagementLevel"
ORDER BY total_players DESC;

-- 4. Gaming Behaviour Across Engagement Levels
SELECT
    "EngagementLevel",
    COUNT(*) AS total_players,
    ROUND(AVG("PlayTimeHours")::numeric, 2) AS avg_playtime,
    ROUND(AVG("SessionsPerWeek"), 2) AS avg_sessions,
    ROUND(AVG("AvgSessionDurationMinutes"), 2) AS avg_session_duration,
    ROUND(AVG("AchievementsUnlocked"), 2) AS avg_achievements
FROM gaming_players
GROUP BY "EngagementLevel"
ORDER BY avg_playtime DESC;

-- 5. Purchase Participation by Game Genre
SELECT
    "GameGenre",
    COUNT(*) AS total_players,
    SUM("InGamePurchases") AS purchasing_players,
    ROUND(
        100.0 * AVG("InGamePurchases"::NUMERIC),
        2
    ) AS purchase_percentage
FROM gaming_players
GROUP BY "GameGenre"
ORDER BY purchase_percentage DESC;

-- 6. Purchase Behaviour Across Engagement Levels
SELECT
    "EngagementLevel",
    COUNT(*) AS total_players,
    SUM("InGamePurchases") AS purchasing_players,
    ROUND(
        100.0 * AVG("InGamePurchases"::NUMERIC),
        2
    ) AS purchase_percentage
FROM gaming_players
GROUP BY "EngagementLevel"
ORDER BY purchase_percentage DESC;

-- 7. Player Segmentation Based on Gaming Hours
SELECT
    CASE
        WHEN "PlayTimeHours" >= 20 THEN 'Heavy Players'
        WHEN "PlayTimeHours" >= 10 THEN 'Regular Players'
        ELSE 'Casual Players'
    END AS player_segment,
    COUNT(*) AS total_players,
    ROUND(AVG("SessionsPerWeek"), 2) AS avg_sessions,
    ROUND(AVG("PlayerLevel"), 2) AS avg_player_level
FROM gaming_players
GROUP BY player_segment
ORDER BY total_players DESC;

-- 8. Engagement Distribution by Game Difficulty
SELECT
    "GameDifficulty",
    "EngagementLevel",
    COUNT(*) AS total_players
FROM gaming_players
GROUP BY
    "GameDifficulty",
    "EngagementLevel"
ORDER BY
    "GameDifficulty",
    total_players DESC;

-- 9. High Playtime but Low Engagement Players
SELECT
    "PlayerID",
    "GameGenre",
    "PlayTimeHours",
    "SessionsPerWeek",
    "AvgSessionDurationMinutes",
    "EngagementLevel"
FROM gaming_players
WHERE
    "PlayTimeHours" >= 15
    AND "EngagementLevel" = 'Low'
ORDER BY "PlayTimeHours" DESC;

-- 10. Complete Player Intelligence Summary
SELECT
    "EngagementLevel",
    COUNT(*) AS total_players,
    ROUND(AVG("Age"), 2) AS avg_age,
    ROUND(AVG("PlayTimeHours")::numeric, 2) AS avg_playtime,
    ROUND(AVG("SessionsPerWeek"), 2) AS avg_sessions,
    ROUND(AVG("AvgSessionDurationMinutes"), 2) AS avg_session_duration,
    ROUND(AVG("PlayerLevel"), 2) AS avg_player_level,
    ROUND(AVG("AchievementsUnlocked"), 2) AS avg_achievements,
    ROUND(100.0 * AVG("InGamePurchases"::numeric), 2) AS purchase_percentage
FROM gaming_players
GROUP BY "EngagementLevel"
ORDER BY avg_playtime DESC;