# drill.nvim

[日本語 README](./README_ja.md)

[![Ask DeepWiki](https://deepwiki.com/badge.svg)](https://deepwiki.com/goropikari/drill.nvim)

`drill.nvim` is a training plugin for Vim / Neovim motions and editing. You solve each exercise by operating on a real scratch buffer inside Neovim. Problems are defined in JSON, and success is judged by the final buffer state rather than a fixed command sequence.

## Features

- Browse bundled problems
- Practice in a dedicated scratch-buffer session
- Automatic evaluation after each input
- Keystroke counting including `/` and `?` searches
- S / A / F rank calculation
- Local progress persistence
- Stats view
- JSON-based problem authoring
- 88 bundled exercises
- English / Japanese problem text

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
  Open the problem list. If `snacks.nvim` is available, `drill.nvim` uses its picker and falls back to `vim.ui.select` otherwise.
- `:DrillStart {problem_id}`
  Start a specific problem.
- `:DrillProblems`
  Open the problem list.
- `:DrillProblems {difficulty}`
  Show only problems for the given difficulty.
- `:DrillStats`
  Open the stats view.
- `:DrillReset`
  Reset the current problem.
- `:DrillGiveUp`
  Give up on the current problem.
- `:DrillNext`
  Start the next problem.
  At the last problem, it stops instead of wrapping to the beginning.
- `:DrillLang {auto|ja|en}`
  Change the problem text language.

## Session UI

Each training session opens in its own tab with an editing scratch buffer, an information pane on the right, and a result pane below after evaluation. It does not use floating windows.

- Problem title
- Description and goal
- Current mode
- Current keystroke count
- Remaining keystrokes
- Recent input history
- Shortcuts for `:DrillGiveUp`, `:DrillReset`, and `:DrillNext`

## Data Format

Problems live under `data/problems/*.json`. Both movement and editing problems are supported. Movement problems can include not only regular cursor motions, but also `find`, `search`, `sentence`, and `visual` style exercises. Editing problems can cover inserts, deletes, changes, text objects, case changes, and yank / put workflows.

```json
{
  "id": "move_001",
  "type": "move",
  "title": "Move to the word start",
  "description": "Move to the m in map within 2 keystrokes",
  "solution": "w",
  "explanation": "Use w to move to the start of the next word",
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

The bundled problem set also supports a shorthand format using `before` / `after` with embedded `[CURSOR]` markers and mode strings such as `normal → normal`.

## Progress Storage

Progress and settings are stored in:

- `stdpath("data")/drill/progress.json`
- `stdpath("state")/drill/settings.json`

`settings.json` also stores the display language. When `language = "auto"`, `drill.nvim` resolves it from `LC_ALL`, `LC_MESSAGES`, or `LANG`.

## Development

Headless load check:

```sh
nvim --headless -u NONE +"set rtp+=." +"lua require('drill').setup()" +q
```
