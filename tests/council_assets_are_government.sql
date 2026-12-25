-- 原本を持つのは府省が作った資料だけ
SELECT url
FROM {{ ref('council_materials') }}
WHERE asset_sha256 IS NOT NULL AND provider <> 'government'
