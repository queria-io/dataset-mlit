{{ config(materialized='ephemeral') }}

-- feature の属性を列にする。属性の名前は種類ごとに違う（データ定義書）ので、名称・種類・コードの列にまとめる。
-- 種類（配布ファイル名の youto など）ごとに、名前と、どの mart に入れるか（都市計画法の区分）を付ける
WITH layers AS (
    SELECT * FROM (VALUES
        ('tokei', '都市計画区域', 'areas'),
        ('jyuntoshi', '準都市計画区域', 'areas'),
        ('senbiki', '区域区分', 'areas'),
        ('youto', '用途地域', 'use_districts'),
        ('tkbt', '特別用途地区', 'districts'),
        ('tokuteiyouto', '特定用途制限地域', 'districts'),
        ('tokureiyouseki', '特例容積率適用地区', 'districts'),
        ('kousoujyukyo', '高層住居誘導地区', 'districts'),
        ('koudoti', '高度地区', 'districts'),
        ('koudori', '高度利用地区', 'districts'),
        ('tokuteiyuudou', '特定用途誘導地区', 'districts'),
        ('toshisaisei', '都市再生特別地区', 'districts'),
        ('bouka', '防火地域・準防火地域', 'districts'),
        ('tokuteibou', '特定防災街区整備地区', 'districts'),
        ('fuuchichiku', '風致地区', 'districts'),
        ('rekifuu', '歴史的風土保存地区・歴史的風土特別保存地区', 'districts'),
        ('tokuryoku', '特別緑地保全地区', 'districts'),
        ('ryokukachiiki', '緑化地域', 'districts'),
        ('soubou', '航空機騒音障害防止地区・航空機騒音障害防止特別地区', 'districts'),
        ('douro', '都市計画道路', 'roads'),
        ('kouen', '公園', 'facilities'),
        ('fukkousaiseikyoten', '一団地の復興再生拠点市街地形成施設', 'facilities'),
        ('tochiku', '土地区画整理事業', 'land_readjustment'),
        ('chikukei', '地区計画', 'district_plans'),
        ('ritteki', '立地適正化計画', 'location_optimization'),
        ('kyojyuchosei', '居住調整地域', 'location_optimization')
    ) AS t(layer, layer_name, category)
),

features AS (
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
    l.layer_name,
    l.category,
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
    left(p->>'Citycode', 2) AS prefecture_code,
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
LEFT JOIN layers AS l USING (layer)
