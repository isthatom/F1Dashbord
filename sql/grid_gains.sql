-- Compare grid gains for classified finishers with a positive starting slot.
-- Rank by mean gain within season, requiring five eligible results.
WITH eligible AS (
    SELECT season, round, driver_id, grid - position AS gain
    FROM race_results
    WHERE finished = 1 AND grid > 0 AND position > 0
), summary AS (
    SELECT season, driver_id, COUNT(*) AS starts,
           AVG(gain) AS mean_gain,
           SUM(CASE WHEN gain > 0 THEN 1 ELSE 0 END) AS improved
    FROM eligible
    GROUP BY season, driver_id
    HAVING COUNT(*) >= 5
), ranked AS (
    SELECT *, DENSE_RANK() OVER (
        PARTITION BY season ORDER BY mean_gain DESC
    ) AS season_rank
    FROM summary
)
SELECT season, season_rank, driver_id, starts, ROUND(mean_gain, 2) AS avg_places_gained,
       ROUND(100.0 * improved / starts, 1) AS improved_pct
FROM ranked
WHERE season_rank <= 3
ORDER BY season DESC, season_rank, driver_id;
