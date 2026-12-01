{{ config(alias='features') }}

-- 1 行が 1 つの都市計画の区域・路線。種類（layer）と市区町村の順に並べる
WITH layers AS (
    SELECT * FROM (VALUES
        ('tokei', '都市計画区域'),
        ('jyuntoshi', '準都市計画区域'),
        ('senbiki', '区域区分'),
        ('youto', '用途地域'),
        ('tkbt', '特別用途地区'),
        ('tokuteiyouto', '特定用途制限地域'),
        ('tokureiyouseki', '特例容積率適用地区'),
        ('kousoujyukyo', '高層住居誘導地区'),
        ('koudoti', '高度地区'),
        ('koudori', '高度利用地区'),
        ('tokuteiyuudou', '特定用途誘導地区'),
        ('toshisaisei', '都市再生特別地区'),
        ('kyojyuchosei', '居住調整地域'),
        ('bouka', '防火地域・準防火地域'),
        ('tokuteibou', '特定防災街区整備地区'),
        ('fuuchichiku', '風致地区'),
        ('rekifuu', '歴史的風土保存地区・歴史的風土特別保存地区'),
        ('tokuryoku', '特別緑地保全地区'),
        ('ryokukachiiki', '緑化地域'),
        ('soubou', '航空機騒音障害防止地区・航空機騒音障害防止特別地区'),
        ('douro', '都市計画道路'),
        ('kouen', '公園'),
        ('tochiku', '土地区画整理事業'),
        ('chikukei', '地区計画'),
        ('fukkousaiseikyoten', '一団地の復興再生拠点市街地形成施設'),
        ('ritteki', '立地適正化計画')
    ) AS t(layer, layer_name)
)
SELECT
    f.layer,
    l.layer_name,
    f.name,
    f.type_name,
    f.type_code,
    f.floor_area_ratio,
    f.building_coverage_ratio,
    left(f.city_code, 2) AS prefecture_code,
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
LEFT JOIN layers AS l USING (layer)
LEFT JOIN {{ ref('city_planning_stg_source_file') }} AS s ON s.sha256 = f.source_sha256
ORDER BY f.layer, f.city_code, f.source_file_name, f.feature_index
