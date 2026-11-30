#!/usr/bin/env bash
# リポジトリの年表を Markdown の表で出す（プロジェクト記事の資料用。CLAUDE.md の「プロジェクト記事」）
#
#   scripts/repo_timeline.sh [ディレクトリ ...]   # 省略時は ~/ 直下の git リポジトリ全部
#   scripts/repo_timeline.sh > output/<記事>/sources/001_repo_timeline.md
#
# 出すのは「名前・最初と最後のコミット日・コミット数・CLAUDE.md の有無・公開/非公開」だけ。
# ⚠ ファイルの中身・コミットメッセージ・リモートの URL は出さない（private のリポジトリの中身を deep-pulse に入れないため）。
# ⚠ 読むだけ（fetch しない）。数字は手元のクローンの時点。上流の追跡ブランチ（@{u}）があればそちらの方が新しいときはそちらで数える。
# 公開/非公開は gh repo view で調べる（GitHub に無い・gh が使えないときは「—」）。
set -uo pipefail

dirs=("$@")
if [ ${#dirs[@]} -eq 0 ]; then
  for d in "$HOME"/*/; do dirs+=("${d%/}"); done
fi

echo "---"
echo "title: リポジトリの年表（$(date +%F) 時点・scripts/repo_timeline.sh）"
echo "---"
echo
echo "| 最初のコミット | 最後のコミット | コミット数 | CLAUDE.md | 公開 | リポジトリ |"
echo "|---|---|---:|---|---|---|"

rows=()
for d in "${dirs[@]}"; do
  [ -d "$d/.git" ] || continue
  name=$(basename "$d")
  ref=HEAD
  if up=$(git -C "$d" rev-parse --verify -q '@{u}' 2>/dev/null); then
    # 上流の方が新しい（手元が遅れている）ときは上流で数える
    if git -C "$d" merge-base --is-ancestor HEAD "$up" 2>/dev/null; then ref="$up"; fi
  fi
  first=$(git -C "$d" log --reverse --format=%ad --date=short "$ref" 2>/dev/null | head -1)
  [ -n "$first" ] || continue
  last=$(git -C "$d" log -1 --format=%ad --date=short "$ref" 2>/dev/null)
  count=$(git -C "$d" rev-list --count "$ref" 2>/dev/null)
  if git -C "$d" cat-file -e "$ref:CLAUDE.md" 2>/dev/null; then claude="あり"; else claude="—"; fi
  vis="—"
  url=$(git -C "$d" remote get-url origin 2>/dev/null || true)
  slug=$(printf '%s' "$url" | sed -nE 's#^(git@github\.com:|https://github\.com/)([^/]+/[^/]+)$#\2#p' | sed 's/\.git$//')
  if [ -n "$slug" ] && command -v gh >/dev/null 2>&1; then
    case "$(gh repo view "$slug" --json visibility -q .visibility 2>/dev/null)" in
      PUBLIC) vis="公開" ;;
      PRIVATE) vis="private" ;;
      INTERNAL) vis="internal" ;;
    esac
  fi
  rows+=("| $first | $last | $count | $claude | $vis | $name |")
done

printf '%s\n' "${rows[@]}" | sort
