{{ config(materialized='ephemeral') }}

-- feature の属性を列にする。属性の名前は種類ごとに違う（データ定義書）ので、名称・種類・コードの列にまとめる
WITH features AS (
    SELECT
        regexp_extract(source_file_name, '^\d{5}_([a-z]+)\.geojson$', 1) AS layer,
        json_extract(feature, '$.properties') AS p,
        json_extract(feature, '$.geometry') AS geometry,
        source_sha256,
        source_file_name,
        feature_index
    FROM {{ ref('raw_city_planning_features') }}
)
SELECT
    layer,
    -- 用途地域・特別用途地区は YoutoName が種類の名称、ほかは *Type
    nullif(trim(coalesce(p->>'TokeiName', p->>'DistName', p->>'ParkName', p->>'FaciName', p->>'AreaName')), '') AS name,
    CASE WHEN layer IN ('youto', 'tkbt') THEN nullif(trim(p->>'YoutoName'), '')
        ELSE nullif(trim(coalesce(p->>'TokeiType', p->>'AreaType', p->>'DouroType', p->>'DistType', p->>'ParkType', p->>'FaciType')), '')
    END AS type_name,
    CASE WHEN layer IN ('youto', 'tkbt') THEN nullif(TRY_CAST(p->>'YoutoCode' AS INTEGER), 0)
        ELSE TRY_CAST(coalesce(p->>'TokeiCode', p->>'AreaCode', p->>'DouroCode', p->>'DistCode', p->>'ParkCode', p->>'FaciCode') AS INTEGER)
    END AS type_code,
    TRY_CAST(p->>'FAR' AS DOUBLE) AS floor_area_ratio,
    TRY_CAST(p->>'BCR' AS DOUBLE) AS building_coverage_ratio,
    p->>'Pref' AS prefecture_name,
    p->>'Citycode' AS city_code,
    p->>'Cityname' AS city_name,
    nullif(trim(p->>'INDate'), '') AS initial_date,
    nullif(trim(p->>'FNDate'), '') AS final_notice_date,
    nullif(trim(p->>'ValidType'), '') AS initial_date_type,
    nullif(trim(p->>'Custodian'), '') AS decided_by,
    nullif(trim(p->>'INNumber'), '') AS initial_notice_number,
    nullif(trim(p->>'FNNumber'), '') AS final_notice_number,
    CASE WHEN json_type(geometry) = 'OBJECT' THEN ST_GeomFromGeoJSON(geometry) END AS geometry,
    source_sha256,
    source_file_name,
    feature_index
FROM features
