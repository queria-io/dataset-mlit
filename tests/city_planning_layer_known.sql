-- 配布元が新しい種類のファイルを足すと、どのテーブルにも入らない。
-- stg_city_planning_features の種類の表に、名前と入れるテーブル（都市計画法の区分）を足す
SELECT layer, count(*) AS n
FROM {{ ref('stg_city_planning_features') }}
WHERE category IS NULL
GROUP BY layer
