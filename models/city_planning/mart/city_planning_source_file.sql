{{ config(alias='source_file') }}

SELECT * FROM {{ ref('city_planning_stg_source_file') }}
ORDER BY prefecture_code, retrieved_at
