#!/bin/bash
#
# 公式の CloudSecure WP Security を wordpress.org からダウンロードし、
# patches/ のパッチを当てて、アップロード用の zip を dist/ に作ります。
#
# 使い方:
#   ./build.sh            # TESTED_VERSION に書かれたバージョンで作る
#   ./build.sh 1.4.20     # バージョンを指定して作る（パッチが当たるか試す）
#
set -euo pipefail

SLUG="cloudsecure-wp-security"
ROOT="$(cd "$(dirname "$0")" && pwd)"
VERSION="${1:-$(tr -d '[:space:]' < "$ROOT/TESTED_VERSION")}"
URL="https://downloads.wordpress.org/plugin/${SLUG}.${VERSION}.zip"
WORK="$ROOT/build/$VERSION"
OUT="$ROOT/dist/${SLUG}-${VERSION}-multi-ip.zip"

for cmd in curl unzip zip patch; do
	if ! command -v "$cmd" > /dev/null 2>&1; then
		echo "エラー: $cmd コマンドが見つかりません。" >&2
		exit 1
	fi
done

echo "==> ${SLUG} ${VERSION} をダウンロード"
rm -rf "$WORK"
mkdir -p "$WORK" "$ROOT/dist"
if ! curl -fsSL -o "$WORK/original.zip" "$URL"; then
	echo "エラー: ダウンロードできませんでした: $URL" >&2
	echo "バージョン番号が正しいか確認してください。" >&2
	exit 1
fi

unzip -q "$WORK/original.zip" -d "$WORK"
PLUGIN_DIR="$WORK/$SLUG"

echo "==> パッチが当たるか確認"
for p in "$ROOT"/patches/*.patch; do
	if ! patch -d "$PLUGIN_DIR" -p1 --fuzz=0 --dry-run --silent < "$p" > /dev/null; then
		echo "エラー: $(basename "$p") が ${VERSION} に当たりません。" >&2
		echo "公式側で該当ファイルが変更された可能性があります。パッチの更新が必要です。" >&2
		exit 1
	fi
done

echo "==> パッチを適用"
for p in "$ROOT"/patches/*.patch; do
	echo "    $(basename "$p")"
	patch -d "$PLUGIN_DIR" -p1 --fuzz=0 --silent --no-backup-if-mismatch < "$p"
done

# 変更したファイルのPHP構文チェック（php が無ければ省略）
if command -v php > /dev/null 2>&1; then
	echo "==> PHP構文チェック"
	for f in $(grep -h '^+++ ' "$ROOT"/patches/*.patch | awk '{print $2}' | cut -d/ -f2- | sort -u); do
		php -l "$PLUGIN_DIR/$f" > /dev/null
	done
fi

echo "==> zip を作成"
rm -f "$OUT"
(cd "$WORK" && zip -qr "$OUT" "$SLUG")

echo "完了: $OUT"
