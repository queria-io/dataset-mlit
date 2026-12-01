SELECT source_sha256, source_file_name, feature_index, count(*) AS n
FROM {{ ref('city_planning_features') }}
GROUP BY ALL
HAVING count(*) > 1
