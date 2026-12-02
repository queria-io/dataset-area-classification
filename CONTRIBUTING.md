# ビルドと更新

データセットの概要は [README.md](README.md) にあります。ここにはこのリポジトリでデータセットをビルド・更新する手順を書きます。

## ビルド

```bash
uv sync
git clone https://github.com/queria-io/dataset-shared.git shared   # 初回のみ
scripts/build.sh   # dbt で作って fdl commit
```

GitHub Actions の Sync が毎月 5 日（area_profile の翌日）に作り直します。

## モデルを作り直す

README.md の「作り方」の fit を実行し、`reference/general/` に新しい名前の JSON を足して `dbt_project.yml` の `general_model` を変えます。前のモデルの JSON は消さずに残します。
