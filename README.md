# drill.nvim

[日本語 README](./README_ja.md)

[![Ask DeepWiki](https://deepwiki.com/badge.svg)](https://deepwiki.com/goropikari/drill.nvim)

`drill.nvim` is a training plugin for Vim / Neovim motions and editing. You solve each exercise by operating on a real scratch buffer inside Neovim. Problems are defined in JSON, and success is judged by the final buffer state rather than a fixed command sequence.

## Features

- Movement, editing, and Ex command practice
- 106 bundled exercises defined in JSON
- Problem picker with optional `snacks.nvim` integration
- Dedicated tab-based scratch session with side HUD
- Automatic evaluation after each input
- Keystroke counting including counts, `/` and `?` searches, and `:` command-line edits for Ex problems
- S / A / F rank calculation and per-problem best tracking
- Local progress persistence and stats view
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

If `snacks.nvim` is installed, `drill.nvim` uses `snacks.picker` for problem selection. Otherwise it falls back to `vim.ui.select`.

## Commands

- `:DrillStart`
  Open the problem list.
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
- `:DrillClearProgress`
  Clear all recorded progress after confirmation.
- `:DrillLang {auto|ja|en}`
  Change the problem text language.

Legacy aliases are also available: `:VimDrillStart`, `:VimDrillProblems`, `:VimDrillStats`, `:VimDrillReset`, `:VimDrillGiveUp`, `:VimDrillNext`, and `:VimDrillLang`.

## Session UI

Each training session opens in its own tab with an editing scratch buffer, an information pane on the right, and a result pane below after evaluation. It does not use floating windows.

- Problem title
- Description and target state preview
- Current mode
- Current keystroke count
- Remaining keystrokes
- Recent input history
- Shortcuts for `:DrillProblems`, `:DrillGiveUp`, `:DrillReset`, and `:DrillNext`
- Statusline showing problem id, title, keys, and current mode

## Data Format

Problems live under `data/problems/*.json`. `drill.nvim` loads every JSON array in that directory and sorts problems by type (`move`, `edit`, `ex`) and id.

- `move`
  Cursor / mode goals on unchanged buffer content
- `edit`
  Buffer-editing exercises with `initialContent` and `targetContent`
- `ex`
  Command-line exercises such as `:s` and `:sort`

Movement problems can include not only regular cursor motions, but also `find`, `search`, `sentence`, and `visual` style exercises. Editing problems can cover inserts, deletes, changes, text objects, case changes, and yank / put workflows.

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

For `edit` and `ex` problems, use `initialContent` and `targetContent`. `move` problems use `content`.

The bundled problem set also supports a shorthand format using:

- `before` / `after` with embedded `[CURSOR]` markers
- `mode: "initial → target"` strings such as `normal → normal`
- implicit `type` detection from id prefixes such as `move_`, `edit_`, and `ex_`

```json
{
  "id": "ex_004",
  "type": "ex",
  "title": "Sort lines ascending",
  "solution": ":sort<CR>",
  "mode": "normal → normal",
  "before": "[CURSOR]pear\napple\norange",
  "after": "[CURSOR]apple\norange\npear",
  "explanation": "Use :sort to reorder the selected lines in ascending order.",
  "maxKeystrokes": 8,
  "optimalKeystrokes": 6,
  "tags": ["ex", "sort"],
  "difficulty": 2
}
```

## Progress Storage

Progress and settings are stored in:

- `stdpath("data")/drill/progress.json`
- `stdpath("state")/drill/settings.json`

`progress.json` stores attempts, clears, last rank, best rank, best keystrokes, and the last played problem. `settings.json` stores the display language and UI preferences.

When `language = "auto"`, `drill.nvim` resolves it from `LC_ALL`, `LC_MESSAGES`, or `LANG`.

## Development

Headless load check:

```sh
nvim --headless -u NONE +"set rtp+=." +"lua require('drill').setup()" +q
```
