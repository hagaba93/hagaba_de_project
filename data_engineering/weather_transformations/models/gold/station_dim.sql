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

),

state_regions AS (

    SELECT
        TRIM(ST) AS state_code,
        TRIM(State) AS state_name,
        TRIM(region) AS region

    FROM {{ ref('us_states_regions') }}

)

SELECT
    s.station_id,
    s.station_name,
    s.state,
    r.state_name,
    r.region,
    s.latitude,
    s.longitude,
    s.elevation_m

FROM station_data AS s

LEFT JOIN state_regions AS r
    ON UPPER(TRIM(s.state)) =
       UPPER(r.state_code) 
       WHERE s.row_num = 1


