-- 配布元が新しい種類のファイルを足したら、mart の種類の名前の表に足す
SELECT layer, count(*) AS n
FROM {{ ref('city_planning_features') }}
WHERE layer_name IS NULL
GROUP BY layer
