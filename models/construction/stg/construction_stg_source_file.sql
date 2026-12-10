SELECT
    url AS source_url,
    page_url,
    sha256,
    bytes,
    media_type,
    retrieved_at::TIMESTAMPTZ AS retrieved_at,
    etag,
    last_modified
FROM {{ ref('construction_raw_source_file') }}
