-- 法人番号は 13 桁の数字。括弧や空白を拾っていれば崩れる。
SELECT field_code, record_number, legal_entity_number
FROM {{ ref('administrative_actions') }}
WHERE legal_entity_number IS NOT NULL AND NOT regexp_full_match(legal_entity_number, '\d{13}')
