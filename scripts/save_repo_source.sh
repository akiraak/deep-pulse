#!/usr/bin/env bash
# 公開リポジトリのファイルを、コミットを固定して原文のまま sources/ に保存する（プロジェクト記事の資料用）
#
#   scripts/save_repo_source.sh <リポジトリのディレクトリ> <コミット> <パス> <保存先>
#   例: scripts/save_repo_source.sh ~/ai-income-lab 792615b docs/plans/daily-dev-loop.md \
#         output/<記事>/sources/002_ai-income-lab_daily-dev-loop.md
#
# 先頭に YAML フロントマター（url ＝ GitHub のコミット固定の URL・title・repo・path・commit）を付ける。
# ⚠ GitHub で公開（PUBLIC）と確かめられたリポジトリだけ保存する。private・確かめられないものは保存せずに止まる
#   （private のリポジトリの中身は deep-pulse に入れない。CLAUDE.md の「プロジェクト記事」）。
set -euo pipefail

if [ $# -ne 4 ]; then
  echo "使い方: $0 <リポジトリのディレクトリ> <コミット> <パス> <保存先>" >&2
  exit 1
fi
repo_dir=$1; commit=$2; file=$3; out=$4

url=$(git -C "$repo_dir" remote get-url origin)
slug=$(printf '%s' "$url" | sed -nE 's#^(git@github\.com:|https://github\.com/)([^/]+/[^/]+)$#\2#p' | sed 's/\.git$//')
if [ -z "$slug" ]; then
  echo "⚠ GitHub のリポジトリではない（$url）。保存しない" >&2
  exit 2
fi
vis=$(gh repo view "$slug" --json visibility -q .visibility 2>/dev/null || true)
if [ "$vis" != "PUBLIC" ]; then
  echo "⚠ $slug は公開ではない（${vis:-確かめられない}）。private のリポジトリの中身は保存しない" >&2
  exit 3
fi

full=$(git -C "$repo_dir" rev-parse --verify "$commit^{commit}")
content=$(git -C "$repo_dir" show "$full:$file")
repo=$(basename "$slug")

mkdir -p "$(dirname "$out")"
{
  echo "---"
  echo "url: https://github.com/$slug/blob/$full/$file"
  echo "title: $repo の $file"
  echo "repo: $repo"
  echo "path: $file"
  echo "commit: ${full:0:7}"
  echo "---"
  echo
  printf '%s\n' "$content"
} > "$out"
echo "保存: $out（$slug@${full:0:7}:$file）"
