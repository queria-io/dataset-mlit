{# 同じ PDF が複数の会議のページにあるときは、開催日の分かるものを優先して 1 行にする #}

select distinct on (url)
    url,
    page_url,
    council_url,
    council,
    meeting,
    meeting_date,
    label,
    title
from {{ ref('raw_council_links') }}
order by url, meeting_date nulls last, council_url
