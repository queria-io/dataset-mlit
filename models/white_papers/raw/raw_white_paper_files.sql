{# 取得した PDF とページごとの文字起こし (mlit._source.white_paper_files) を、取得したままの形で読む #}

select * from {{ source('white_paper_source', 'white_paper_files') }}
