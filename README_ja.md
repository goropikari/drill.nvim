# drill.nvim

[English README](./README.md)

[![Ask DeepWiki](https://deepwiki.com/badge.svg)](https://deepwiki.com/goropikari/drill.nvim)

`drill.nvim` は、Vim / Neovim の移動と編集を実際に手を動かしながら練習するための学習プラグインです。問題は JSON で定義され、固定のコマンド列ではなく最終的なバッファ状態で判定されます。

## Features

- 問題一覧表示
- 専用 scratch buffer 上での学習セッション
- 入力ごとの自動判定
- `/` / `?` 検索入力を含むキーストローク計測
- S / A / F ランク計算
- 進捗のローカル保存
- 統計表示
- JSON ベースの問題追加
- 同梱 88 問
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

## Commands

- `:DrillStart`
  問題一覧を開きます。`snacks.nvim` が使える場合は picker を使い、なければ `vim.ui.select` にフォールバックします。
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
- `:DrillLang {auto|ja|en}`
  問題文の表示言語を切り替えます。

## Session UI

学習セッションでは専用タブに編集用 scratch buffer が開き、右側に情報ペイン、判定後は下側に結果ペインが表示されます。floating window は使いません。

- 問題タイトル
- 説明と目標
- 現在モード
- 現在タイプ数
- 残りタイプ数
- 最近の入力履歴
- `:DrillGiveUp` / `:DrillReset` / `:DrillNext` の導線

## Data Format

問題は `data/problems/*.json` に配置します。移動問題と編集問題の両方に対応しています。移動問題には通常のカーソル移動に加えて、`find`、`search`、`sentence`、`visual` 系の課題も含められます。編集問題では挿入、削除、変更、text object、大小文字変換、yank / put まで扱えます。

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

同梱問題では短縮形式として、`before` / `after` に `[CURSOR]` を埋め込む書き方や `mode: "normal → normal"` のような記法も使えます。

## Progress Storage

進捗と設定は以下に保存されます。

- `stdpath("data")/drill/progress.json`
- `stdpath("state")/drill/settings.json`

`settings.json` には表示言語設定も保存されます。`language = "auto"` の場合は `LC_ALL`, `LC_MESSAGES`, `LANG` から自動判定します。

## Development

headless での読み込み確認:

```sh
nvim --headless -u NONE +"set rtp+=." +"lua require('drill').setup()" +q
```
