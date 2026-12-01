{{ config(alias='raw_source_file') }}

-- 取得した都道府県ごとの GeoJSON の zip の一覧（取得の記録）
SELECT * FROM read_parquet('data/parquet/city_planning_source_file.parquet')
