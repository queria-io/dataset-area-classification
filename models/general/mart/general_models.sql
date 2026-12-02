{{ config(alias='models') }}

{# 地域分類のモデル。1 行がモデル 1 つ。モデルの JSON (fit の結果) はこのデータセットのアセットとして入れ、
   sha256 で取得できる (main.py が data/assets に写す)。同じ JSON と general_features の指標から、
   SQL か Python で同じ predict を再現できる #}

with model as (
    select * from read_json('reference/general/{{ var("general_model") }}.json', maximum_object_size = 104857600)
),

file as (
    select sha256(content) as sha256, octet_length(encode(content)) as bytes
    from read_text('reference/general/{{ var("general_model") }}.json')
)

select
    m.name as model,
    m.census_year,
    cast(m.fitted_at as timestamp) as fitted_at,
    m.method,
    m.small_areas,
    len(m.features) as features,
    len(m.components) as components,
    m.explained_variance_ratio,
    len(m.groups) as groups,
    len(m.types) as classes,
    m.evaluation.group_stability_ari,
    m.evaluation.residential_land_price_eta2,
    m.evaluation.median_probability,
    f.sha256,
    f.bytes,
    'application/json' as media_type
from model m, file f
