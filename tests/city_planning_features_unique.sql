-- 主キー（zip・zip の中のファイル・ファイルの中の順番）が 8 つのテーブルを通して一意
SELECT source_sha256, source_file_name, feature_index, count(*) AS n
FROM (
{%- for t in ['areas', 'use_districts', 'districts', 'roads', 'facilities', 'land_readjustment_projects', 'district_plans', 'location_optimization_areas'] %}
    {% if not loop.first %}UNION ALL {% endif %}SELECT source_sha256, source_file_name, feature_index FROM {{ ref('city_planning_' ~ t) }}
{%- endfor %}
)
GROUP BY ALL
HAVING count(*) > 1
