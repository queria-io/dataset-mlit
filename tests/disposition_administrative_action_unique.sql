-- 1 件は 分野 × 分野内の番号 で 1 つ。一覧を 2 回読んでいれば重なる。
SELECT field_code, record_number, count(*) AS n
FROM {{ ref('administrative_actions') }}
GROUP BY ALL
HAVING count(*) > 1
