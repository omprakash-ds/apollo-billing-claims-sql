WITH ranked_updates AS (
    SELECT
        claim_id,
        new_status,
        update_ts,
        ROW_NUMBER() OVER (
            PARTITION BY claim_id
            ORDER BY update_ts ASC, update_id ASC
        ) AS rn_asc,
        ROW_NUMBER() OVER (
            PARTITION BY claim_id
            ORDER BY update_ts DESC, update_id DESC
        ) AS rn_desc
    FROM claim_updates
)
SELECT
    claim_id,
    MAX(CASE WHEN rn_asc = 1 THEN new_status END) AS first_status,
    MAX(CASE WHEN rn_asc = 1 THEN update_ts END) AS first_status_ts,
    MAX(CASE WHEN rn_desc = 1 THEN new_status END) AS latest_status,
    MAX(CASE WHEN rn_desc = 1 THEN update_ts END) AS latest_status_ts
FROM ranked_updates
GROUP BY claim_id
ORDER BY claim_id ASC
LIMIT 20;
