# drill.nvim

[English README](./README.md)

[![Ask DeepWiki](https://deepwiki.com/badge.svg)](https://deepwiki.com/goropikari/drill.nvim)

`drill.nvim` は、Vim / Neovim の移動と編集を実際に手を動かしながら練習するための学習プラグインです。問題は JSON で定義され、固定のコマンド列ではなく最終的なバッファ状態で判定されます。

## Features

- 移動・編集・Ex コマンド問題に対応
- JSON 定義の同梱 106 問
- `snacks.nvim` があれば picker を利用
- 専用タブ + scratch buffer + サイド HUD の学習 UI
- 入力ごとの自動判定
- count、`/` / `?` 検索、Ex 問題の `:` コマンドライン編集を含むキーストローク計測
- S / A / F ランク計算と問題ごとのベスト記録
- 進捗のローカル保存と統計表示
- 問題文の英語 / 日本語切り替え

## Installation

```lua
{
  "goropikari/drill.nvim",
  config = function()
    require("drill").setup({
      language = "auto", -- "auto" | "ja" | "en"
    })
  end,
}
```

`snacks.nvim` が入っていれば問題選択に `snacks.picker` を使い、なければ `vim.ui.select` にフォールバックします。

## Commands

- `:DrillStart`
  問題一覧を開きます。
- `:DrillStart {problem_id}`
  指定した問題を開始します。
- `:DrillProblems`
  問題一覧を開きます。
- `:DrillProblems {difficulty}`
  指定した難易度の問題だけを表示します。
- `:DrillStats`
  統計画面を開きます。
- `:DrillReset`
  現在の問題をリセットします。
- `:DrillGiveUp`
  現在の問題を諦めます。
- `:DrillNext`
  次の問題を開始します。
  最後の問題では先頭へ戻らず、その場で停止します。
- `:DrillClearProgress`
  確認後、保存済みの進捗をすべて削除します。
- `:DrillLang {auto|ja|en}`
  問題文の表示言語を切り替えます。

互換用エイリアスとして `:VimDrillStart`, `:VimDrillProblems`, `:VimDrillStats`, `:VimDrillReset`, `:VimDrillGiveUp`, `:VimDrillNext`, `:VimDrillLang` も使えます。

## Session UI

学習セッションでは専用タブに編集用 scratch buffer が開き、右側に情報ペイン、判定後は下側に結果ペインが表示されます。floating window は使いません。

- 問題タイトル
- 説明と目標状態プレビュー
- 現在モード
- 現在タイプ数
- 残りタイプ数
- 最近の入力履歴
- `:DrillProblems` / `:DrillGiveUp` / `:DrillReset` / `:DrillNext` の導線
- 問題 ID・タイトル・キー数・現在モードを表示する statusline

## Data Format

問題は `data/problems/*.json` に配置します。`drill.nvim` はこのディレクトリ内の JSON 配列をすべて読み込み、`move` / `edit` / `ex` の順と id 順で整列します。

- `move`
  バッファ内容は変えず、カーソル位置とモードの一致を判定
- `edit`
  `initialContent` から `targetContent` への編集を判定
- `ex`
  `:s` や `:sort` のようなコマンドライン操作を判定

移動問題には通常のカーソル移動に加えて、`find`、`search`、`sentence`、`visual` 系の課題も含められます。編集問題では挿入、削除、変更、text object、大小文字変換、yank / put まで扱えます。

```json
{
  "id": "move_001",
  "type": "move",
  "title": "単語先頭へ移動",
  "description": "map の m に 2 タイプ以内で移動せよ",
  "solution": "w",
  "explanation": "次の単語先頭へ移動するので w を使う",
  "mode": "normal",
  "targetMode": "normal",
  "content": ["const users = data.results.map((user) => {"],
  "initialCursor": { "row": 0, "col": 25 },
  "targetCursor": { "row": 0, "col": 27 },
  "maxKeystrokes": 2,
  "optimalKeystrokes": 1,
  "tags": ["movement", "word"],
  "difficulty": 1
}
```

`edit` と `ex` では `initialContent` / `targetContent` を使い、`move` では `content` を使います。

同梱問題では短縮形式として次の記法も使えます。

- `[CURSOR]` を埋め込んだ `before` / `after`
- `mode: "normal → normal"` のような開始モード / 到達モードの一括記述
- `move_`, `edit_`, `ex_` の id 接頭辞からの `type` 自動判定

```json
{
  "id": "ex_004",
  "type": "ex",
  "title": "行を昇順に並べ替え",
  "solution": ":sort<CR>",
  "mode": "normal → normal",
  "before": "[CURSOR]pear\napple\norange",
  "after": "[CURSOR]apple\norange\npear",
  "explanation": "行を昇順に並べ替えるには :sort を使う。",
  "maxKeystrokes": 8,
  "optimalKeystrokes": 6,
  "tags": ["ex", "sort"],
  "difficulty": 2
}
```

## Progress Storage

進捗と設定は以下に保存されます。

- `stdpath("data")/drill/progress.json`
- `stdpath("state")/drill/settings.json`

`progress.json` には試行回数、クリア回数、最新ランク、ベストランク、ベストキー数、最後に開いた問題が保存されます。`settings.json` には表示言語と UI 設定が保存されます。

`language = "auto"` の場合は `LC_ALL`, `LC_MESSAGES`, `LANG` から自動判定します。

## Development

headless での読み込み確認:

```sh
nvim --headless -u NONE +"set rtp+=." +"lua require('drill').setup()" +q
```
