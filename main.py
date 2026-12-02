"""町丁目の地域分類を作る。

元は Queria の公開データセット（e_stat・area_profile）で、取得はしない。dbt だけを回す。
分類のモデル（reference/general/<名前>.json）は、data/assets/<sha256>.json に写してアセットにする。
"""

import hashlib
import logging
import shutil
from pathlib import Path

from dbt.cli.main import dbtRunner

# dbt を読み込むとルートロガーが先に設定されるので、force で上書きする
logging.basicConfig(level=logging.INFO, format="%(message)s", force=True)


def copy_model() -> None:
    """dbt_project.yml の general_model が指すモデルの JSON を、アセットのフォルダに写す。"""
    name = next(
        line.split(":", 1)[1].strip()
        for line in Path("dbt_project.yml").read_text().splitlines()
        if line.strip().startswith("general_model:")
    )
    model = Path("reference/general") / f"{name}.json"
    digest = hashlib.sha256(model.read_bytes()).hexdigest()
    assets = Path("data/assets")
    assets.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(model, assets / f"{digest}.json")


def main():
    copy_model()
    dbt = dbtRunner()
    for args in (["deps"], ["build"], ["docs", "generate"]):
        if not dbt.invoke(args).success:
            raise SystemExit(f"dbt {args[0]} failed")


if __name__ == "__main__":
    main()
