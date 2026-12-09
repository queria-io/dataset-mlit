SELECT * EXCLUDE (edition) FROM {{ ref('white_paper_stg_source_file') }}
ORDER BY source_url, retrieved_at
