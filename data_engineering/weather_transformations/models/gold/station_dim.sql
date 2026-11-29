{{
    config(
        materialized='incremental',
        incremental_strategy='merge',
        unique_key='station_id',
        file_format='delta',
        schema='gold'
    )
}}

WITH station_data AS (

    SELECT
        station_id,
        station_name,
        state,
        latitude,
        longitude,
        elevation_m,

        ROW_NUMBER() OVER (
            PARTITION BY station_id
            ORDER BY
                observation_date DESC,
                _silver_processed_at DESC
        ) AS row_num

    FROM {{ ref('weather_cleaned') }}

    WHERE station_id IS NOT NULL

)

SELECT
    station_id,
    station_name,
    state,
    latitude,
    longitude,
    elevation_m

FROM station_data

WHERE row_num = 1