# 自分のプロジェクトの記事を書けるようにする＋最初の記事（AI 開発の運用の仕組み）

関連: `TODO.md` の「project-manager と管理しているプロジェクトの記事を書く」
経緯: project-manager の `docs/plans/write-articles.md`（deep-pulse を使い回すと決めた理由）

## ユーザー指示

> project-manager と管理しているプロジェクトの記事を書く（2026-11-29、TODO.md より）

> 記事の内容は2026年2月からAIを使った開発を翻訳的に初めて、現在どのような仕組みで運用しているか。流れを入れつつ現在の仕組みの紹介です

（「翻訳的に」は「本格的に」のタイポ。2026-11-29 に利用者が確認）

> 1. タイポ
> 2. 名前は出してよい。privateという記載はする。中のファイルは絶対にdeep-pulseのリポジトリに入れない
> 3. あとで考える
> 4. 前は必要ない

## 決まったこと（2026-11-29、利用者）

- プロジェクトの名前・機械の名前（Sx360・titan・m1）は記事に出してよい。非公開リポジトリには「private」と書き添える
- **非公開リポジトリの中のファイルは、絶対に deep-pulse のリポジトリに入れない**（`sources/` にも写さない）
- 題と章立ては後で決める（下の構成は叩き台）
- 2026 年 2 月より前（2025-11〜12 の単発の道具の時期）は記事に入れない

## 目的

- 最初の記事: 「2026 年 2 月に AI（Claude Code）を使った開発を本格的に始めてから、今どんな仕組みで運用しているか」を書く。2 月からの流れを入れながら、今の仕組みを紹介する
- そのために、deep-pulse の記事の作り方を「資料が Web ページ」だけでなく「資料が自分のリポジトリ」でも回るようにする

## いま分かっていること（2026-11-29 に調べた）

### 流れの骨格（`~/` 直下のリポジトリの最初のコミット日から）

| 時期 | 何が起きたか | 根拠 |
|---|---|---|
| **2026-02** | **`CLAUDE.md` を置いて Claude Code に任せる開発が始まる**。twitclate（02-06）が最初。g3plus-ops（本番サーバの保守、297 コミット）・git-art（リポジトリから記事を書く）・ai-financial-analyst | 2026-02 以降のリポジトリはほぼ全部 `CLAUDE.md` あり |
| 2026-03〜06 | 大きなプロジェクトが増える（ai-twitch-cast 805 コミット・kitchen-living 465・cooking-basket 369）。deep-pulse（03-10） | |
| 2026-04〜06 | 「複数の Claude Code を把握する」道具が出てくる: vibeboard（04-28、タスク・プランの管理画面）→ claude-code-manager（05-12、セッションの監視） | |
| 2026-07〜09 | 学習（ESL 系 4 つ）・秘書・実売買（ai-income-lab 428）など用途が広がる。プロジェクトが 40 を超える | |
| **2026-10** | **pc-manager（10-01、機械そのものを Claude Code で管理）と project-manager（10-04、全プロジェクトを一か所で把握）**。vibeboard・claude-code-manager の役目を project-manager が取り込む | project-manager の `CLAUDE.md` |
| 2026-10〜11 | ai-income-lab（公開）の**開発ループ**: 10-25 に手で 1 周目 → 11-04 から毎晩 timer で自動 → 11-14 からサンドボックス | ai-income-lab の `docs/plans/daily-dev-loop.md`・`docs/specs/experiments/dev-loop.md` |
| 2026-11 | 機械が 3 台に（Sx360・titan・m1）。機械の切り替えと同期。「作業の依頼」の機能を作ったが使わないので削った（11-15） | project-manager の `docs/plans/archive/remove-jobs.md` |

### 今の仕組みの部品（記事で紹介する候補）

- **各プロジェクトの決まりごと**: `CLAUDE.md`（Claude への指示）・`TODO.md` / `DONE.md`・`docs/plans`（プランを書いて承認してから実装）・`docs/specs`
- **project-manager**: ダッシュボード（入力待ちのセッション・要対応・期日）・全プロジェクトの一覧・横断のタスク・Terminal のタブ（tmux + xterm.js）・機械の切り替えと同期・開いているセッションへのタスク送信・`projects.yaml`（active / dev / archive）
- **pc-manager**: PC 本体（Windows・WSL2・macOS）を Claude Code で管理
- **ai-income-lab（公開）の開発ループ（自己改善の仕組み）**: 下の「調査: 開発ループ」
- **やめたもの・削ったもの**: vibeboard の撤去、作業の依頼（`claude -p`）の機能、note の自動投稿（reCAPTCHA で撤退）

### 調査: ai-income-lab の開発ループ（2026-11-29 に調べた）

利用者の言う「ai-income に入っている自己改善」。リポジトリの中では「開発ループ（devloop）」と呼んでいる（「自己改善」という語は無い）。
毎晩 Claude が「アイデアを出す → 作る → 検証する → 選ぶ」を 1 周回し、売買の「採る」モデル・トレーダーを探す。

- 調べた版: `origin/main` の `792615b`（2026-11-29 01:24 の晩のコミット）。Sx360 の作業ツリーは 11-13 で止まっているので、`git fetch` して `git show origin/main:<path>` で読んだ
- 発端（2026-10-24 の利用者の指示の要旨）: 既存の仕組みに囚われずに改善のアイデアを出す（出す時点で「意味がない」と判定しない）→ アイデアから動くものを作って検証する → 毎日回して最良のものを見つける。アイデアを出すときに既存の記録を参考にする度合いは % で設定する

**1 晩の流れ**（titan で毎日 01:00、systemd の timer が `run-devloop.sh` を起こす）

| ステージ | 中身 |
|---|---|
| 0 ゲート | `DEVLOOP_HALT`（止める印）・ロック・未コミットの変更・`git pull` を確かめ、だめなら止めて日誌に理由 |
| 1 アイデア出し | `claude -p` で 1 晩 5 本。2 本は既存の記録を読んで出し、3 本は読まずに出す（参考の度合い r = 30%）。枠の外の案を 2 本以上求める。案には当たる確率の予想を付ける |
| レジストリ | 結果を見る前に `config/ideas/<id>.toml` に固定する（後から都合よく変えないため） |
| 2 作る | `claude -p` で実装（11-13 までは手動）。Bash は渡さず、テストはランナーが流す |
| 3 回す | 既存の検証キュー `cli.queue`。1 晩 12 検証まで・leak の対照つき |
| 4 選ぶ | 決めてある物差し 6 つで上位 3 本を並べる。新顔だけ次の晩にトレーダーの形で机上検証 |
| 5 サンドボックス | 共有コードを書き換えないと作れない案を、1 晩 1 本、`git worktree` の別の作業場（リポジトリの外）で作って回す。`main`・本番の DB には書かない（11-14 から） |
| 日誌・報告 | `dev-loop/log/<日付>.md` を書いてコミット・push、報告メール |

**守っている線**
- 回したものは全部、検証の数 `n_trials` に数える（たくさん試して偶然当たったものを選ばないため）
- 本番に入れるかは利用者が決める。ループは候補の棚に並べるところまで
- 本番の毎日の予測・執行器・`prod` ブランチには触らない

**経過と結果**
- 足していったもの: 「似た過去の案」の表示（重複を見つける）・「未知への挑戦」の契約（利用者「予想して分かるものはみんなやってそう」）・サンドボックス・報告メール・費用の上限の引き上げ
- 用語を一般的な言い方に直した（2026-11-13 利用者の指示。砂場 → サンドボックス、人の手 → 共有コード変更、運転手 → ランナー など）
- 日誌は 20 晩ぶん（10-25〜11-29）。検証は 1,005 → 1,229 件。**「採る」は 0 件**。上位 3 本も「評価期間の切れ目に依る」の診断つき
- ループ自身の分析: 日足の情報から信号を拾えないのは「読み手（モデル＋較正）の限界で、シミュレーターと判定のせいではない」
- 費用: 11-29 の晩は 24 分・$16.43（定価換算。titan は定額プランなので請求ではなく利用枠）

**記事での扱い**
- 「AI が毎晩自分でアイデアを出して試す仕組み」として、今の仕組みの章（叩き台の 03〜05 のどれか、または独立した章）の題材にする
- 実売買のプロジェクトなので、**仕組みと「採る 0 件」までを書く**（⚠ 2026-11-29 に `gh repo view` で確かめたところ、ai-income-lab は **公開リポジトリ**だった。最初の調査で private と書いたのは誤り）。口座の数字・本番の設定・トレーダーの中身には触れない

**資料（公開リポジトリなので、GitHub のコミット固定の URL を `fetch_source.py` で `sources/` に保存してよい。版は `792615b`）**
- ai-income-lab（公開） `docs/plans/daily-dev-loop.md`（設計・統合の相手）
- ai-income-lab（公開） `docs/specs/experiments/dev-loop.md`（§0〜§15 の記録）
- ai-income-lab（公開） `docs/specs/experiments/dev-loop/log/2026-11-29.md`（直近の晩の日誌）
- ai-income-lab（公開） `experiments/feature-discovery/config/devloop.toml`（設定・費用の上限）
- ai-income-lab（公開） `CLAUDE.md`（開発ループの節・用語の指示）
- ai-income-lab（公開） `run-devloop.sh`

## 対応方針

### Step 1: deep-pulse の記事の作り方を広げる（CLAUDE.md とスクリプト）

1. **記事の種類を分ける**: 「ニュース記事」（今まで通り）と「プロジェクト記事」（資料が自分のリポジトリ）。CLAUDE.md の Article Generation Rules に「プロジェクト記事」の手順を足す。手順の大枠（プラン → 執筆 → ファクトチェック → note → ビルド → コミット）は同じにする
2. **資料の扱い（公開・非公開で分ける）**:
   - **非公開リポジトリ**: ファイルを写さない。プランの「資料一覧」に `リポジトリ名（private）・パス・コミット` だけを書く。執筆とファクトチェックのときは、元のリポジトリから `git -C ~/<repo> show <commit>:<path>` で直接読む（コミットを固定するので、後で中身が変わっても同じものを確かめられる）
   - **公開リポジトリ**（deep-pulse・git-art・local-ai-server など）: 今まで通り `sources/` に保存してよい。GitHub のコミット固定の URL を `fetch_source.py` で取る
   - 公開か非公開かは `gh repo view <owner>/<repo> --json visibility` で確かめ、資料一覧に書く
3. **年表のデータ**: `scripts/repo_timeline.sh` を新しく作る。各リポジトリの「名前・最初と最後のコミット日・コミット数・`CLAUDE.md` の有無・公開/非公開」だけを表にして `sources/` に残す（ファイルの中身もコミットメッセージも含めない）。記事の年表・グラフの数字はここから取る
4. **参考ソースの書き方**: 公開リポジトリは GitHub のリンク。非公開リポジトリはリンクなしで「project-manager の `CLAUDE.md`（private）」と書く
5. **本文の書き方の決まり**:
   - 非公開リポジトリの名前を出すときは、初出に「（private）」を添える
   - 非公開リポジトリの中身は、自分の言葉で説明する。ファイルの丸ごと・長い抜き出し（設定ファイル・コード・`CLAUDE.md` の段落）は載せない
   - 出さないもの: ホスト名の解決先・IP・ドメイン・家のネットワーク・認証情報・ポートや URL の細部、daily-note の中身（機密）、実売買の口座の数字、個人の情報（auto-phone・academic-pathways）
6. **コミット前の確かめ**（CLAUDE.md の手順に足す）:
   - `git diff --cached --name-only` で、入るファイルが `output/<記事>/` の Markdown と公開リポジトリの資料だけであること
   - `sources/` に非公開リポジトリから写したファイルが無いこと
   - 記事と `sources/` を「出さないもの」で `grep` して 0 件であること
7. **版で残す（git-art の `v{N}.md`）は取り入れない**: deep-pulse は記事を git で管理しているので、版はコミットの履歴で足りる
8. **サイト上で分けるか**: 今回はやらない。プロジェクト記事が増えたら、フロントマターの `category` で一覧を分ける別タスクにする

### Step 2: 最初の記事を書く

題と章立ては**後で決める**（利用者）。違う視点の 5 案 → [project-articles-outlines.md](project-articles-outlines.md)。第 2 弾（D を主題・A の時系列で語る・奇抜な案あり）→ [project-articles-outlines-v2.md](project-articles-outlines-v2.md)。**2026-11-29 利用者: 第 2 弾の案 1「自動運転レベル」を採用**。第 3 弾（自動運転 ＋ 増え続ける機械で「複雑すぎる」）→ [project-articles-outlines-v3.md](project-articles-outlines-v3.md)。第 4 弾（主題を「AI が作った複雑なものは人の手で管理できない」に変えた 3 案）→ [project-articles-outlines-v4.md](project-articles-outlines-v4.md)。**利用者: 第 4 弾の案 1 を採用**し、プロジェクト数を足した版 → [project-articles-outlines-v5.md](project-articles-outlines-v5.md)。v5 の作り直し → [project-articles-outlines-v6.md](project-articles-outlines-v6.md)（いまの作業）。最初の叩き台:

| 章 | 内容 |
|---|---|
| 扉 | リード・全体像（今の仕組みの部品の表と Mermaid の関係図）・プロジェクト数の推移のグラフ |
| 01 `CLAUDE.md` から始まった | 2026-02 に始めたこと。プロジェクトごとの決まりごと（CLAUDE.md・TODO/DONE・プランを書いてから実装） |
| 02 増えすぎて分からなくなる | プロジェクトとセッションが増えた結果。vibeboard・claude-code-manager を作った理由 |
| 03 今の仕組み: project-manager | ダッシュボード・一覧・横断タスク・Terminal のタブ・`projects.yaml` |
| 04 今の仕組み: 機械をまたぐ | 3 台の機械・切り替えと同期・pc-manager |
| 05 作って、削ったもの | 作業の依頼の機能・vibeboard の撤去・note の自動投稿。「使わないものは削る」判断 |
| 06 まとめと次 | 今の仕組みの良いところ・困っているところ・これから |

- 資料: project-manager・pc-manager・claude-code-manager・vibeboard の `CLAUDE.md`・`docs/specs`・`docs/plans`・`DONE.md`、ai-income-lab の開発ループの資料（上の「調査: 開発ループ」）、各リポジトリの履歴
- 他のプロジェクトのファイルは読むだけ（書き換えない。`.env` は読まない）
- note 用の紹介文・`npm run build:site`・コミットは CLAUDE.md の手順どおり。**push は公開になるので、利用者の確認を取ってから**

## 影響範囲

- `CLAUDE.md`（Article Generation Rules にプロジェクト記事の手順を足す）
- `scripts/repo_timeline.sh`（新規）
- `output/2026-11-29_<題>/`（新規の記事。非公開リポジトリのファイルは入れない）
- サーバ・ビルドのコード（`src/`・`scripts/build_static.ts`）は変えない

## テスト方針

- `repo_timeline.sh`: 出力の数字が `git log` と合うこと。中身・コミットメッセージが含まれないこと。公開/非公開の判定が GitHub と合うこと
- 記事: `npm run build:site` で扉と全章の HTML が出ること。Step 1 の 6「コミット前の確かめ」がすべて通ること

## 決めてほしいこと（利用者）

1. 題と章立て（後で決める。Step 1 が終わったら叩き台をもとに相談する）
