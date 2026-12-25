-- 表の値が、国土交通省の公表値と一致することを検証する。結果が0行ならテスト成功。
--
-- 1行が1つの公表値。source_url はその値が載っている公表資料、expected は資料の値、
-- actual は表から同じ条件で読んだ値。値が違う行と、表に行が無い (actual が NULL) 行を返す。
-- 公表値を足すときは、資料で値を確かめてから行を足す。
WITH labor AS (
    SELECT * FROM {{ ref('design_labor_unit_prices_by_prefecture') }}
    WHERE applied_from = DATE '2026-03-01'
),

published (label, source_url, expected, actual) AS (
    VALUES
    (
        '令和8年3月から適用する公共工事設計労務単価 東京都 普通作業員',
        'https://www.mlit.go.jp/report/press/content/001981942.pdf',
        27000,
        (SELECT unit_price FROM labor WHERE prefecture_code = '13' AND occupation = '普通作業員')
    ),
    (
        '令和8年3月から適用する公共工事設計労務単価 東京都 とび工',
        'https://www.mlit.go.jp/report/press/content/001981942.pdf',
        33100,
        (SELECT unit_price FROM labor WHERE prefecture_code = '13' AND occupation = 'とび工')
    ),
    (
        '令和8年3月から適用する公共工事設計労務単価 大阪府 普通作業員',
        'https://www.mlit.go.jp/report/press/content/001981942.pdf',
        23800,
        (SELECT unit_price FROM labor WHERE prefecture_code = '27' AND occupation = '普通作業員')
    ),
    (
        '令和8年3月から適用する公共工事設計労務単価 大阪府 とび工',
        'https://www.mlit.go.jp/report/press/content/001981942.pdf',
        29600,
        (SELECT unit_price FROM labor WHERE prefecture_code = '27' AND occupation = 'とび工')
    )
)

SELECT label, source_url, expected, actual
FROM published
WHERE actual IS DISTINCT FROM expected
