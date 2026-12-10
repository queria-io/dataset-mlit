SELECT * FROM {{ ref('construction_stg_source_file') }}
ORDER BY source_url, retrieved_at
