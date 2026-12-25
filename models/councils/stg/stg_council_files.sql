select
    url,
    page_url,
    council_url,
    council,
    meeting,
    meeting_date,
    label,
    title,
    provider,
    sha256,
    asset_sha256,
    bytes,
    page_count,
    cast(retrieved_at as timestamptz) as retrieved_at,
    pages
from {{ ref('raw_council_files') }}
