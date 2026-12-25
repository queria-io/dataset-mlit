select
    url,
    page_url,
    council as white_paper,
    cast(meeting as integer) as edition,
    label,
    title,
    sha256,
    asset_sha256,
    bytes,
    page_count,
    cast(retrieved_at as timestamptz) as retrieved_at,
    pages
from {{ ref('raw_white_paper_files') }}
