{{
    config(
        materialized='incremental',
        incremental_strategy='merge',
        unique_key=['station_id', 'observation_date'],
        file_format='delta',
        schema='gold'
    )
}}

WITH weather_data AS (

    SELECT
        station_id,
        observation_date,
        temperature_f,
        max_temperature_f,
        min_temperature_f,
        wind_speed_knots,

        ROW_NUMBER() OVER (
            PARTITION BY station_id, observation_date
            ORDER BY _silver_processed_at DESC
        ) AS row_num

    FROM {{ ref('weather_cleaned') }}

    WHERE station_id IS NOT NULL
        AND observation_date IS NOT NULL

)

SELECT
    station_id,
    observation_date,
    temperature_f,
    max_temperature_f,
    min_temperature_f,
    wind_speed_knots

FROM weather_data

WHERE row_num = 1