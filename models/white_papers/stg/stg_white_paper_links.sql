{# 取り込みの列は会議の資料と共通で、council に白書の名前、meeting に年版が入っている #}

select distinct on (url)
    url,
    page_url,
    council as white_paper,
    cast(meeting as integer) as edition,
    label,
    title
from {{ ref('raw_white_paper_links') }}
order by url, edition desc, council
