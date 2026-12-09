SELECT *
FROM {{ ref('stg_source_file') }}
ORDER BY bureau, source_url, first_seen_at
