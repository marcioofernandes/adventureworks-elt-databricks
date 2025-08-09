{% macro surrogate_key(columns) %}
  {%- set cols = columns if columns is iterable else [columns] -%}

  md5(
    concat(
      {%- for col in cols -%}
        coalesce(cast({{ col }} as string), ''){{ ", " if not loop.last else "" }}
      {%- endfor -%}
    )
  )
{% endmacro %}
