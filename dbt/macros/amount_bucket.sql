{% macro amount_bucket(amount_column) %}
    CASE
        WHEN {{ amount_column }} < 50 THEN 'SMALL'
        WHEN {{ amount_column }} >= 50 AND {{ amount_column }} < 200 THEN 'MEDIUM'
        WHEN {{ amount_column }} >= 200 AND {{ amount_column }} < 500 THEN 'LARGE'
        ELSE 'XLARGE'
    END
{% endmacro %}
