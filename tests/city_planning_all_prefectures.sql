-- GeoJSON の zip は都道府県ごとの 47 ファイル。1 本でも落ちるとその県が丸ごと欠けるので数を検査する。
-- 用途地域は全都道府県にある
SELECT count(DISTINCT prefecture_code) AS prefecture_count
FROM {{ ref('city_planning_use_districts') }}
HAVING count(DISTINCT prefecture_code) <> 47
