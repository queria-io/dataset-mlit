{{ config(alias='areas') }}

-- 1 行が 1 つの都市計画区域・準都市計画区域、または区域区分の 1 つの区域（市街化区域・市街化調整区域）
SELECT
    f.layer,
    f.layer_name,
    f.name,
    f.type_name,
    f.type_code,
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
WHERE f.category = 'areas'
ORDER BY f.layer, f.city_code, f.source_file_name, f.feature_index
