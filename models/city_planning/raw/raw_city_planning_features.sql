{{ config(materialized='ephemeral') }}

-- zip から展開した GeoJSON の feature。ファイルは data/city_planning/geojson/<zip の sha256>/<市区町村コード>_<種類>.geojson
SELECT
    regexp_extract(filename, '([0-9a-f]{64})/[^/]+$', 1) AS source_sha256,
    regexp_extract(filename, '[^/]+$') AS source_file_name,
    unnest(features) AS feature,
    generate_subscripts(features, 1) AS feature_index
FROM read_json(
    'data/city_planning/geojson/*/*.geojson',
    columns = {'features': 'JSON[]'},
    filename = true,
    maximum_object_size = 268435456
)
