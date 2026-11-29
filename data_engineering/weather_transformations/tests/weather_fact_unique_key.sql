SELECT
    station_id,
    observation_date,
    COUNT(*) AS record_count

FROM {{ ref('weather_fact') }}

GROUP BY
    station_id,
    observation_date

HAVING COUNT(*) > 1