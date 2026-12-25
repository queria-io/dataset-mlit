{{ config(alias='pages') }}

{# 同じ中身の PDF が複数の URL にあっても 1 回だけ持つ #}

with files as (
    select distinct on (sha256) sha256, pages
    from {{ ref('stg_council_files') }}
    where asset_sha256 is not null
    order by sha256, url
),

pages as (select sha256, unnest(pages, recursive := true) from files)

select
    sha256,
    page,
    page_label,
    text,
    transcription,
    cid_repaired_chars
from pages
order by sha256, page
