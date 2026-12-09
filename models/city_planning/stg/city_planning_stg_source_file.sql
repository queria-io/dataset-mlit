SELECT
    url AS source_url,
    page_url,
    sha256,
    bytes,
    media_type,
    retrieved_at::TIMESTAMPTZ AS retrieved_at,
    etag,
    last_modified,
    prefecture_code,
    prefecture_name AS prefecture
FROM {{ ref('city_planning_raw_source_file') }}
