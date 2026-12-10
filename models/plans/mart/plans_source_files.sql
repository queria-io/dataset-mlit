select * from {{ ref('stg_plans_source_file') }}
order by source_url, sha256
