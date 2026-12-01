{{ config(alias='location_optimization') }}

-- 1 行が立地適正化計画の 1 つの区域（立地適正化計画区域・居住誘導区域・都市機能誘導区域）、または 1 つの居住調整地域
SELECT
    f.layer,
    f.layer_name,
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
WHERE f.category = 'location_optimization'
ORDER BY f.layer, f.city_code, f.source_file_name, f.feature_index
