{# predict の SQL が、fit したときの scikit-learn の predict_proba と同じ分類・確率を出すか。
   モデルの JSON の check に入れた町丁目で比べる。行が返ると失敗 #}

with expected as (
    select c.key_code, c.type, c.probability
    from read_json('reference/general/{{ var("general_model") }}.json', maximum_object_size = 104857600) m, unnest(m.check) as u(c)
)

select e.*, s.class as actual_class, s.probability as actual_probability
from expected e
left join {{ ref('general_small_areas') }} s using (key_code)
where s.class is distinct from e.type
   or abs(s.probability - e.probability) > 1e-4
