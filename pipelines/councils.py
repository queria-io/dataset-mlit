"""国土交通省のサイトの会議のページから、資料の PDF の一覧・原本・文字起こしを取り込む。

取り込みは shared/council_materials.py。会議のページにあるものだけを対象にし、
「過去の開催状況」などの別のページに移った回はたどらない。

出力: mlit._source.council_links（1 行 = 会議のページの PDF へのリンク）、
      mlit._source.council_files（1 行 = 取得した PDF。ページごとの文字起こしを持つ）

出典: 国土交通省ウェブサイト https://www.mlit.go.jp/policy/shingikai/index.html
"""

import os
import re

from shared.council_materials import Site, ingest_files, ingest_links

SITE = Site(
    catalog="mlit",
    index_url="https://www.mlit.go.jp/policy/shingikai/index.html",
    is_council=lambda url: re.search(r"/policy/shingikai/s\d+_", url) is not None,
    user_agent="queria-dataset-mlit (+https://queria.io/)",
    # 開催回のページは会議ごとのフォルダに分かれていない。「sogo12_sg_000132.html」の形のものだけをたどる
    follows=lambda _, link: "/policy/shingikai/" in link.url and "_sg_" in link.url,
    name=lambda title: re.sub(r"^審議会・委員会等:| - 国土交通省$", "", title).strip(),
)
# 一覧の取得と PDF の取得を、それぞれこの長さで打ち切り、残りを次の回に回す
MAX_MINUTES = int(os.environ.get("COUNCILS_MAX_MINUTES", "60"))


def download_councils(max_minutes: int = MAX_MINUTES) -> None:
    links = ingest_links(SITE, max_minutes=max_minutes, skip_unchanged=True)
    ingest_files(SITE, links, max_minutes=max_minutes)
