# drill.nvim

Neovim 上で実際に操作しながら Vim / Neovim の移動・編集を練習する学習プラグインです。問題は JSON で定義され、判定はコマンド列ではなく最終状態で行います。

## Features

- 問題一覧表示
- scratch buffer 上での学習セッション
- 入力ごとの自動判定
- `/` / `?` 検索入力も含むキーストローク計測
- S / A / F ランク計算
- 進捗のローカル保存
- 統計表示
- JSON ベースの問題追加
- 同梱 84 問

## Installation

```lua
{
  "goropikari/drill.nvim",
  config = function()
    require("drill").setup()
  end,
}
```

## Commands

- `:DrillStart` 問題一覧を開く
  `snacks.nvim` が使える場合は picker を使い、なければ `vim.ui.select` にフォールバックします。
- `:DrillStart {problem_id}` 指定問題を開始
- `:DrillProblems` 問題一覧を開く
- `:DrillProblems {difficulty}` 指定した難易度の問題のみを一覧表示
- `:DrillStats` 統計画面を開く
- `:DrillReset` 現在の問題をリセット
- `:DrillGiveUp` 現在の問題を諦める
- `:DrillNext` 次の問題を開始
  最後の問題では先頭へ戻らず、その場で停止します。

## Session UI

学習セッションでは専用タブで編集用 scratch buffer が開き、右側に情報ペイン、判定後は下側に結果ペインが開きます。floating window は使いません。

- 問題タイトル
- 説明と目標
- 現在モード
- 現在タイプ数
- 残りタイプ数
- 入力履歴
- `:DrillGiveUp` / `:DrillReset` / `:DrillNext` の導線

## Data Format

問題は `data/problems/*.json` に配置します。移動問題と編集問題の両方に対応しています。移動問題には通常のカーソル移動に加えて、`find`、`search`、`visual` 系の課題も含められます。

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

短縮形式として、現在の同梱問題データでは `before` / `after` に `[CURSOR]` を埋め込む書き方と `mode: "normal → normal"` のような記法も使えます。

## Progress Storage

進捗は以下に保存されます。

- `stdpath("data")/drill/progress.json`
- `stdpath("state")/drill/settings.json`

## Development

headless での読み込み確認:

```sh
nvim --headless -u NONE +"set rtp+=." +"lua require('drill').setup()" +q
```
