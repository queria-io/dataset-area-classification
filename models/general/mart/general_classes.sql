{{ config(alias='classes') }}

{# 地域分類の一覧。1 行が分類 1 つ。名前と、全国平均より多い・少ない指標と、当てはまる町丁目の数。
   分類の番号はモデル (model) の中でだけ意味を持つ。モデルを作り直すと番号の並びが変わることがある #}

with model as (
    select * from read_json('reference/general/{{ var("general_model") }}.json', maximum_object_size = 104857600)
),

class as (
    select t.*
    from model, unnest(model.types) as u(t)
),

counted as (
    select s.class, count(*) as small_areas, sum(a.population) as population
    from {{ ref('general_small_area') }} s
    join {{ ref('stg_area_profile_small_area') }} a using (key_code)
    group by s.class
)

select
    (select name from model) as model,
    t.id as class,
    t."group" as class_group,
    coalesce(t.name::varchar, t.label) as name,
    t.label,
    list_transform(t.high, lambda h: h.label) as high_features,
    list_transform(t.low, lambda h: h.label) as low_features,
    t.high,
    t.low,
    coalesce(c.small_areas, 0) as small_areas,
    coalesce(c.population, 0) as population
from class t
left join counted c on c.class = t.id
order by t.id
