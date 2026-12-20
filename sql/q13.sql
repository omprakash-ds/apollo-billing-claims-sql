WITH city_exceptions AS (
    SELECT
        p.city,
        bce.exception_type,
        COUNT(*) AS exception_count,
        ROUND(SUM(bce.exception_amount), 2) AS exception_value,
        DENSE_RANK() OVER (
            PARTITION BY p.city
            ORDER BY COUNT(*) DESC
        ) AS city_exception_rank
    FROM billing_claim_exceptions bce
    JOIN patients p ON bce.patient_id = p.patient_id
    WHERE bce.status = 'OPEN'
    GROUP BY
        p.city,
        bce.exception_type
)
SELECT
    city,
    exception_type,
    exception_count,
    exception_value,
    city_exception_rank
FROM city_exceptions
WHERE city_exception_rank <= 3
ORDER BY city ASC, city_exception_rank ASC, exception_count DESC, exception_type ASC;
