"""都市計画決定 GIS データ（全国）の取得。

国土交通省 都市局が整備する都市計画決定 GIS データの、都道府県ごとの GeoJSON の zip を取得し、
zip の中の GeoJSON を data/city_planning/geojson/<zip の sha256>/<ファイル名> に展開する。
ファイル名は <市区町村コード>_<種類>.geojson（例: 01100_youto.geojson）。
dbt の raw はこの GeoJSON を読む。

zip の中のフォルダ名は都道府県名・市区町村名で、文字コードが zip ごとにまちまちなので使わない。
ファイル名の部分は英数字だけなので、ファイル名だけを使う。

出典: 「都市計画決定GISデータ」（国土交通省）
https://www.mlit.go.jp/toshi/tosiko/toshi_tosiko_tk_000087.html
"""

import html
import logging
import re
import shutil
import zipfile
from pathlib import Path
from urllib.parse import urljoin

from pipelines.sources import REQUEST_TIMEOUT, USER_AGENT, SourceFiles
from shared.fetch import fetch

logger = logging.getLogger("pipelines")

# 利用条件のページ。同意のチェックを入れるとダウンロードのページに進む
TERMS_URL = "https://www.mlit.go.jp/toshi/tosiko/toshi_tosiko_tk_000087.html"
PAGE_URL = "https://www.mlit.go.jp/toshi/tosiko/toshi_tosiko_tk_000182.html"

DATA_DIR = Path("data/city_planning")
ZIP_DIR = DATA_DIR / "zip"
GEOJSON_DIR = DATA_DIR / "geojson"

PREFECTURES = [
    "北海道", "青森県", "岩手県", "宮城県", "秋田県", "山形県", "福島県", "茨城県", "栃木県", "群馬県",
    "埼玉県", "千葉県", "東京都", "神奈川県", "新潟県", "富山県", "石川県", "福井県", "山梨県", "長野県",
    "岐阜県", "静岡県", "愛知県", "三重県", "滋賀県", "京都府", "大阪府", "兵庫県", "奈良県", "和歌山県",
    "鳥取県", "島根県", "岡山県", "広島県", "山口県", "徳島県", "香川県", "愛媛県", "高知県", "福岡県",
    "佐賀県", "長崎県", "熊本県", "大分県", "宮崎県", "鹿児島県", "沖縄県",
]  # fmt: skip

# zip の中のパスの末尾のファイル名。種類の部分が英小文字でない名前は、展開せずに止める
GEOJSON_NAME = re.compile(r"(?:^|/)(\d{5}_[a-z]+\.geojson)$")


def geojson_urls(page: str) -> dict[str, str]:
    """ダウンロードのページの表から、都道府県名 → GeoJSON の zip の URL を引く。

    表の 1 行は都道府県名と、シェープファイル・CityGML・GeoJSON の 3 つのリンクの順に並ぶ。
    """
    urls = {}
    for row in re.findall(r"<tr.*?</tr>", page, re.S):
        text = html.unescape(re.sub(r"<[^>]+>", " ", row))
        names = [name for name in PREFECTURES if re.search(rf"(^|\s){name}(\s|$)", text)]
        links = re.findall(r'href="([^"]+\.zip)"', row)
        if len(names) == 1 and len(links) == 3:
            urls[names[0]] = urljoin(PAGE_URL, html.unescape(links[2]))
    missing = [name for name in PREFECTURES if name not in urls]
    if missing:
        raise RuntimeError(f"都市計画決定 GIS: GeoJSON のリンクが見つからない都道府県 {missing}")
    return urls


def download_city_planning() -> None:
    page = fetch(PAGE_URL, user_agent=USER_AGENT, timeout=REQUEST_TIMEOUT).decode("utf-8")
    sources = SourceFiles("city_planning", {"prefecture_code": "VARCHAR", "prefecture_name": "VARCHAR"}, interval=1.0)
    urls = geojson_urls(page)
    # 都道府県コードはページの表の並びではなく、都道府県名から決める
    for index, name in enumerate(PREFECTURES, start=1):
        code = f"{index:02d}"
        url = urls[name]
        sources.fetch(url, ZIP_DIR / f"{code}.zip", page_url=PAGE_URL, prefecture_code=code, prefecture_name=name)
    sources.write()


def extract_city_planning() -> None:
    """zip の GeoJSON を、zip の sha256 のフォルダに展開する。前の展開は消してから作り直す。"""
    shutil.rmtree(GEOJSON_DIR, ignore_errors=True)
    for row in SourceFiles("city_planning").previous.values():
        destination = GEOJSON_DIR / row["sha256"]
        destination.mkdir(parents=True)
        count = 0
        with zipfile.ZipFile(ZIP_DIR / f"{row['prefecture_code']}.zip") as archive:
            for info in archive.infolist():
                if info.is_dir() or not info.filename.lower().endswith(".geojson"):
                    continue
                match = GEOJSON_NAME.search(info.filename)
                if not match:
                    raise RuntimeError(f"{row['url']}: 名前が <市区町村コード>_<種類>.geojson でない GeoJSON {info.filename}")
                target = destination / match.group(1)
                if target.exists():
                    raise RuntimeError(f"{row['url']}: 同じ名前の GeoJSON が 2 つある {match.group(1)}")
                with archive.open(info) as source, target.open("wb") as sink:
                    shutil.copyfileobj(source, sink)
                count += 1
        if count == 0:
            raise RuntimeError(f"{row['url']}: GeoJSON が無い")
        logger.info("city planning %s: %d files", row["prefecture_name"], count)
