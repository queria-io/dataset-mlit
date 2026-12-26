"""国土交通省のデータパイプライン。

1. kasho:       道路交通センサス 箇所別基本表の取得（47都道府県）
2. jikantai:    道路交通センサス 時間帯別交通量表の取得（47都道府県）
3. tiles:       区間形状の GeoJSON タイルの取得
4. price_index: 不動産価格指数（住宅・商業用不動産）の取得と Parquet 化
5. transaction_volume: 不動産取引件数・面積の取得と Parquet 化
6. deflator:    建設工事費デフレーター（月次・年度次）の取得と Parquet 化
7. labor:       公共工事設計労務単価の取得と Parquet 化
8. negative_info: ネガティブ情報等検索サイトの行政処分等の取得と Parquet 化
9. bids:       地方整備局の入札結果データの取得（原本は data/assets）と Parquet 化
10. white_paper: 国土交通白書（令和3年版から）の PDF の取得とページごとの本文の Parquet 化
11. white_papers・councils: 白書と会議の資料の一覧・PDF の原本・文字起こしの取り込み（どちらも時間で打ち切り、残りは次の回）
12. plans:      行政事業レビューが挙げる国土交通省の計画・通知等の PDF の取得とページごとの本文の Parquet 化
13. city_planning: 都市計画決定 GIS データ（都道府県ごとの GeoJSON の zip）の取得と展開
14. dbt:        dbt ビルド

月次の定期実行（GitHub Actions の schedule）では、行政処分・入札結果・会議の資料・白書だけを
取り直し、dbt もその 4 つのスキーマだけを作り直す。ほかのテーブルは fdl checkout した
前のバージョンのまま残る。会議の資料と白書だけの取り込みの続きは documents で毎日行う。
手動実行では、workflow の mode（SYNC_MODE）でも選べる。

    python main.py            # すべて
    python main.py monthly    # 行政処分・入札結果・会議の資料・白書だけ
    python main.py documents  # 会議の資料・白書だけ
"""

import logging
import os
import sys

from dbt.cli.main import dbtRunner

from pipelines.bids import build_bids_parquet, download_bids
from pipelines.city_planning import download_city_planning, extract_city_planning
from pipelines.councils import download_councils
from pipelines.construction_deflator import (
    build_construction_deflator_parquet,
    download_construction_deflator,
)
from pipelines.labor_unit_price import (
    build_labor_unit_price_parquet,
    download_labor_unit_price,
)
from pipelines.negative_info import build_negative_info_parquet, download_negative_info
from pipelines.plans import build_plans_parquet, download_plans
from pipelines.price_index import build_price_index_parquet, download_price_index
from pipelines.traffic_census import (
    download_jikantai,
    download_kasho,
    download_tiles,
)
from pipelines.transaction_volume import (
    build_transaction_volume_parquet,
    download_transaction_volume,
)
from pipelines.white_paper import build_white_paper_parquet, download_white_paper
from pipelines.white_papers import download_white_papers

logger = logging.getLogger("pipelines")


# 月次で作り直すスキーマ
DOCUMENTS_SELECT = ["path:models/councils", "path:models/white_papers"]
MONTHLY_SELECT = ["path:models/disposition", "path:models/bid", *DOCUMENTS_SELECT]


def dbt_build(select: list[str] | None = None):
    dbt = dbtRunner()

    result = dbt.invoke(["deps"])
    if not result.success:
        raise SystemExit("dbt deps failed")

    result = dbt.invoke(["build", *(["--select", *select] if select else [])])
    if not result.success:
        raise SystemExit("dbt build failed")


def main():
    # dbt を import した時点で、依存先の snowplow_tracker が basicConfig() を呼んでルートロガーに
    # ハンドラを付ける（ルートは WARNING のまま）。後から呼ぶ basicConfig は効かないので、force で付け直す。
    # 付け直さないと INFO が捨てられ、CI のログに進み具合が出ない
    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s [%(levelname)s] %(name)s: %(message)s",
        force=True,
    )

    if "documents" in (*sys.argv[1:], os.environ.get("SYNC_MODE")):
        download_councils(max_minutes=120)
        download_white_papers()
        dbt_build(DOCUMENTS_SELECT)
        return

    monthly = sys.argv[1:] == ["monthly"] or os.environ.get("GITHUB_EVENT_NAME") == "schedule"
    if monthly:
        download_negative_info()
        build_negative_info_parquet()
        download_bids()
        build_bids_parquet()
        download_councils()
        download_white_papers()
        dbt_build(MONTHLY_SELECT)
        return

    download_kasho()
    download_jikantai()
    download_tiles()
    download_price_index()
    build_price_index_parquet()
    download_transaction_volume()
    build_transaction_volume_parquet()
    download_construction_deflator()
    build_construction_deflator_parquet()
    download_labor_unit_price()
    build_labor_unit_price_parquet()
    download_negative_info()
    build_negative_info_parquet()
    download_bids()
    build_bids_parquet()
    download_white_paper()
    build_white_paper_parquet()
    # ほかの取得に 3 時間ほどかかり、Sync の制限時間に収まらないので短く打ち切る。残りは documents と定期実行で取る
    download_white_papers(max_minutes=10)
    download_councils(max_minutes=10)
    download_plans()
    build_plans_parquet()
    download_city_planning()
    extract_city_planning()
    dbt_build()


if __name__ == "__main__":
    main()
