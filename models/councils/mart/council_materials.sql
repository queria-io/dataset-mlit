{{ config(alias='materials') }}

{# 掲載中のリンクと、取得した PDF を合わせる。掲載が終わった PDF は、取得したときの会議と題名で残す。
   取得していない PDF は、題名から府省以外の資料と分かるもの (other) と、まだ取得していないもの (NULL) #}

select
    coalesce(l.url, f.url) as url,
    coalesce(l.page_url, f.page_url) as page_url,
    coalesce(l.council_url, f.council_url) as council_url,
    coalesce(l.council, f.council) as council,
    if(l.url is null, f.meeting, l.meeting) as meeting,
    if(l.url is null, f.meeting_date, l.meeting_date) as meeting_date,
    if(l.url is null, f.label, l.label) as label,
    coalesce(l.title, f.title) as title,
    f.provider,
    f.sha256,
    f.asset_sha256,
    f.bytes,
    f.page_count,
    f.retrieved_at,
    l.url is not null as is_listed
from {{ ref('stg_council_links') }} as l
full join {{ ref('stg_council_files') }} as f on l.url = f.url
order by meeting_date desc nulls last, council, url
