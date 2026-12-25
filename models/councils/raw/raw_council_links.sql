{# 会議のページにある PDF へのリンク (mlit._source.council_links) を、取得したままの形で読む #}

select * from {{ source('source', 'council_links') }}
