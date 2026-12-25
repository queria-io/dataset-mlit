"""白書の掲載ページから、年版ごとの PDF の一覧・原本・文字起こしを取り込む。

取り込みは shared/white_papers.py。

出力: mlit._source.white_paper_links（1 行 = 掲載ページの PDF へのリンク）、
      mlit._source.white_paper_files（1 行 = 取得した PDF。ページごとの文字起こしを持つ）
"""

import os

from shared.white_papers import WhitePaper, ingest_white_papers

PAPERS = [
    WhitePaper(
        "国土交通白書",
        "https://www.mlit.go.jp/statistics/file000004.html",
        edition_url="https://www.mlit.go.jp/hakusyo/mlit/r{previous}/hakusho/r{reiwa}/pdfindex.html",
    ),
    WhitePaper("土地白書", "https://www.mlit.go.jp/statistics/file000006.html"),
    WhitePaper("交通政策白書", "https://www.mlit.go.jp/sogoseisaku/transport_policy/sosei_transport_policy_fr1_000009.html"),
    WhitePaper("観光白書", "https://www.mlit.go.jp/statistics/file000008.html"),
    WhitePaper("レポート海難審判", "https://www.mlit.go.jp/jmat/kankoubutsu/report.htm"),
]
# これを超えたら次の PDF に進まず、残りを次の回に回す
MAX_MINUTES = int(os.environ.get("WHITE_PAPERS_MAX_MINUTES", "60"))


def download_white_papers(max_minutes: int = MAX_MINUTES) -> None:
    ingest_white_papers("mlit", PAPERS, user_agent="queria-dataset-mlit (+https://queria.io/)", max_minutes=max_minutes)
