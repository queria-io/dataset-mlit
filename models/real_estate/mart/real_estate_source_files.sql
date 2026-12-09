SELECT * FROM {{ ref('real_estate_stg_source_file') }}
ORDER BY source_url, retrieved_at
