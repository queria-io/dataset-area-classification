# 地域分類

町丁目を、住んでいる人と住宅の構成から分類したデータセットです。令和2年国勢調査の小地域集計と人口密度・最寄り駅からの距離から、混合ガウスモデルで分けています。町丁目ごとに、最も当てはまる分類と 2 番目の分類、それぞれの確率を持ちます。

## 出典と利用条件

Queria の公開データセット e_stat・area_profile を読んで作ります。

| 原典 | 使うテーブル |
| --- | --- |
| [国勢調査](https://www.e-stat.go.jp/gis)（総務省統計局、令和2年） | `e_stat.census.population_by_age_and_small_area`・`e_stat.census.households_by_family_type_and_small_area`・`e_stat.census.households_by_size_and_small_area`・`e_stat.census.households_by_tenure_and_small_area`・`e_stat.census.households_by_building_type_and_small_area`・`e_stat.census.employed_persons_by_industry_and_small_area`・`e_stat.census.households_by_economic_type_and_small_area`、`area_profile.profile.indicators_by_small_area`（人口・面積） |
| [国土数値情報 駅別乗降客数データ](https://nlftp.mlit.go.jp/ksj/)（国土交通省） | `area_profile.profile.indicators_by_small_area`（最寄り駅からの距離） |

元データの利用規約に従います。

## テーブル

| テーブル | 内容 |
| --- | --- |
| `general.small_areas` | 町丁目ごとの分類。1 行が国勢調査の小地域 1 つ |
| `general.classes` | 分類の一覧。1 行が分類 1 つで、全国平均より多い指標・少ない指標を持つ |
| `general.models` | 分類のモデル。1 行がモデル 1 つで、中身の JSON はアセット |

## 使い方

つくば市の町丁目の分類と確率:

```sql
SELECT key_code, class_name, probability, second_class_name, second_probability
FROM area_classification.general.small_areas
WHERE key_code LIKE '08220%'
ORDER BY key_code;
```

分類ごとの町丁目の数と、多い指標:

```sql
SELECT class, name, small_areas, population, high_features
FROM area_classification.general.classes
ORDER BY class;
```

- 分類の番号はモデル（`model` 列）の中でだけ意味を持ちます。モデルを作り直すと番号と名前が変わることがあります
- 人口 50 人未満の町丁目と、国勢調査で秘匿・合算された町丁目は行がありません

## 作り方

手順は fit と predict に分かれます。

- fit（国勢調査が新しくなったときか、作り方を変えたときに手で実行）: `uv run --group fit python scripts/fit.py census2020-v1`。結果を `reference/general/<名前>.json` に書き、コミットする。`dbt_project.yml` の `general_model` をその名前にする。分類の名前（`types[].name`）は JSON を見て人が書き入れる
- predict（毎月の Sync）: dbt の SQL（`models/general/mart/general_small_areas.sql`）が JSON を読み、分類ごとの確率を出す。scikit-learn の `predict_proba` と同じ計算で、JSON の `check` の町丁目で一致を試験する（`tests/matches_fit.sql`）

モデルの作り方:

1. 入力（`models/general/mart/general_features.sql`）は、令和2年国勢調査の小地域集計の構成比（年齢 6 区分・世帯の類型・住宅の所有・住宅の建て方・就業者の産業）と、65 歳以上のいる世帯・自営業主・就業者のいない世帯の割合、人口密度、最寄り駅からの距離。構成比は clr 変換（区分の対数から平均を引く）、割合はロジット、密度と距離は対数にする。人口 50 人未満の町丁目と、秘匿・合算された町丁目は入れない
2. 標準化して主成分分析を行い、固有値が 1 以上の主成分を残す
3. 主成分の上で混合ガウスモデルを当てはめる。分類の数は ICL（BIC に所属のあいまいさの罰則を足した値。Biernacki ほか 2000）が最小になる数にする。大分類の中も同じ規則で分けるかどうかを決める
4. 分類ごとに確率を出す。分類の確率は、大分類の確率 × 大分類の中の分類の確率

評価は `general.models` にあります。データを半分に分けて作ったときの大分類の一致度（調整ランド指数）と、入力に使っていない住宅地の地価の差を分類で説明できる割合（相関比）を記録しています。

## ファイルの分け方

`general.small_areas` は行グループを 2,048 行にし、都道府県コード（`prefecture_code`）ごとのファイルに分けています。表は毎回まるごと作り直します。

## ライセンス

このリポジトリのコードのライセンスは [FSL-1.1-MIT](LICENSE.md) です。自分や自社のために使う・動かす・直すのは自由で、同じものを他社向けのサービスとして提供することを禁じます。各バージョンは公開から 2 年たつと MIT License になります。データには適用されません。データの利用条件は、出典の説明を確認してください。
