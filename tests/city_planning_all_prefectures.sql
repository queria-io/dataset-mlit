-- GeoJSON の zip は都道府県ごとの 47 ファイル。1 本でも落ちるとその県が丸ごと欠けるので数を検査する
SELECT count(DISTINCT prefecture_code) AS prefecture_count
FROM {{ ref('city_planning_features') }}
HAVING count(DISTINCT prefecture_code) <> 47
