{{ config(alias='documents') }}

{# 掲載中のリンクと、取得した PDF を合わせる。掲載が終わった PDF は、取得したときの年版と題名で残す #}

select
    f.url,
    coalesce(l.page_url, f.page_url) as page_url,
    coalesce(l.white_paper, f.white_paper) as white_paper,
    coalesce(l.edition, f.edition) as edition,
    if(l.url is null, f.label, l.label) as label,
    coalesce(l.title, f.title) as title,
    f.sha256,
    f.asset_sha256,
    f.bytes,
    f.page_count,
    f.retrieved_at,
    l.url is not null as is_listed
from {{ ref('stg_white_paper_files') }} as f
left join {{ ref('stg_white_paper_links') }} as l on f.url = l.url
order by edition desc, white_paper, f.url
