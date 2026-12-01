{{ config(alias='use_districts') }}

-- 1 行が 1 つの用途地域の区域
SELECT
    f.type_name,
    f.type_code,
    f.floor_area_ratio,
    f.building_coverage_ratio,
    f.prefecture_code,
    f.prefecture_name,
    f.city_code,
    f.city_name,
    f.initial_date,
    f.final_notice_date,
    f.initial_date_type,
    f.decided_by,
    f.initial_notice_number,
    f.final_notice_number,
    f.geometry,
    s.url AS source_url,
    f.source_sha256,
    f.source_file_name,
    f.feature_index
FROM {{ ref('stg_city_planning_features') }} AS f
LEFT JOIN {{ ref('city_planning_stg_source_file') }} AS s ON s.sha256 = f.source_sha256
WHERE f.category = 'use_districts'
ORDER BY f.city_code, f.source_file_name, f.feature_index
