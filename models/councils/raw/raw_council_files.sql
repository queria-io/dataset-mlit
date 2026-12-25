{# 取得した PDF とページごとの文字起こし (mlit._source.council_files) を、取得したままの形で読む #}

select * from {{ source('source', 'council_files') }}
