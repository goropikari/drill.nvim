local M = {}

local strings = {
  en = {
    problem_picker_prompt = "drill.nvim problems",
    problem_picker_prompt_difficulty = "drill.nvim problems (Difficulty %d)",
    problem_select_prompt = "drill.nvim problem",
    problem_select_prompt_difficulty = "drill.nvim problem (Difficulty %d)",
    stats_title = "drill.nvim Stats",
    total_problems = "Total problems: %d",
    solved = "Solved: %d",
    attempts = "Attempts: %d",
    clears = "Clears: %d",
    best_rank_s = "Best rank S: %d",
    best_rank_a = "Best rank A: %d",
    per_problem = "Per problem:",
    problem = "Problem: %s",
    goal = "Goal:",
    mode = "Mode: %s",
    keys = "Keys: %d / %d",
    remaining = "Remaining: %d",
    history = "History:",
    commands = "Commands:",
    solution = "Solution:",
    explanation = "Explanation:",
    rank = "Rank: %s",
    keystrokes = "Keystrokes: %d",
    best = "Best: %s",
    optimal = "Optimal: %d",
    max = "Max: %d",
    success = "SUCCESS [%s]",
    gave_up = "GAVE UP [F]",
    failed = "FAILED [F]",
    unknown_problem_id = "drill.nvim: unknown problem id %s",
    no_active_session = "drill.nvim: no active session",
    reached_last_problem = "drill.nvim: reached the last problem",
    use_giveup = "drill.nvim: use :DrillGiveUp to abandon the session",
    cleared_with_rank = "drill.nvim: %s cleared with rank %s",
    failed_limit = "drill.nvim: %s failed after exceeding %d keys",
    clear_progress_prompt = "Clear all drill progress? (y/N) ",
    all_progress_cleared = "drill.nvim: all progress has been cleared",
    language_updated = "drill.nvim: language set to %s",
    invalid_language = "drill.nvim: language must be one of: auto, en, ja",
  },
  ja = {
    problem_picker_prompt = "drill.nvim 問題一覧",
    problem_picker_prompt_difficulty = "drill.nvim 問題一覧 (難易度 %d)",
    problem_select_prompt = "drill.nvim 問題",
    problem_select_prompt_difficulty = "drill.nvim 問題 (難易度 %d)",
    stats_title = "drill.nvim 統計",
    total_problems = "総問題数: %d",
    solved = "クリア済み: %d",
    attempts = "挑戦回数: %d",
    clears = "クリア回数: %d",
    best_rank_s = "S ランク: %d",
    best_rank_a = "A ランク: %d",
    per_problem = "問題ごとの状況:",
    problem = "問題: %s",
    goal = "目標:",
    mode = "モード: %s",
    keys = "タイプ数: %d / %d",
    remaining = "残りタイプ数: %d",
    history = "入力履歴:",
    commands = "コマンド:",
    solution = "解答:",
    explanation = "解説:",
    rank = "ランク: %s",
    keystrokes = "タイプ数: %d",
    best = "ベスト: %s",
    optimal = "最短: %d",
    max = "上限: %d",
    success = "成功 [%s]",
    gave_up = "ギブアップ [F]",
    failed = "失敗 [F]",
    unknown_problem_id = "drill.nvim: 不明な problem id %s",
    no_active_session = "drill.nvim: 進行中のセッションがありません",
    reached_last_problem = "drill.nvim: 最後の問題に到達しました",
    use_giveup = "drill.nvim: セッションを中断するには :DrillGiveUp を使ってください",
    cleared_with_rank = "drill.nvim: %s をランク %s でクリアしました",
    failed_limit = "drill.nvim: %s は %d キー超過で失敗しました",
    clear_progress_prompt = "すべての進捗を削除しますか? (y/N) ",
    all_progress_cleared = "drill.nvim: すべての進捗を削除しました",
    language_updated = "drill.nvim: 言語を %s に設定しました",
    invalid_language = "drill.nvim: language は auto, en, ja のいずれかにしてください",
  },
}

local problem_translations = {
  move_001 = { en = { title = "Move to the next word start", explanation = "Use w to move to the start of the next word." } },
  move_002 = { en = { title = "Go back to the previous word", explanation = "Use b to move back to the start of the previous word." } },
  move_003 = { en = { title = "Move to the end of the word", explanation = "Use e to move to the end of the word." } },
  move_004 = { en = { title = "Go to the start of the line", explanation = "Use 0 to move to the beginning of the line." } },
  move_005 = { en = { title = "Go to the first non-blank", explanation = "Use ^ to jump to the first non-blank character." } },
  move_006 = { en = { title = "Go to the end of the line", explanation = "Use $ to move to the end of the line." } },
  move_007 = { en = { title = "Move to the next line", explanation = "Use j to move down to the next line." } },
  move_008 = { en = { title = "Move to the previous line", explanation = "Use k to move up to the previous line." } },
  move_009 = { en = { title = "Find ( on the line", explanation = "Use f to jump directly to a character on the current line." } },
  move_010 = { en = { title = "Stop before /", explanation = "Use t to stop right before the target character." } },
  move_011 = { en = { title = "Move right one character", explanation = "Use l to move one character to the right." } },
  move_012 = { en = { title = "Move left one character", explanation = "Use h to move one character to the left." } },
  move_013 = { en = { title = "Search backward for /", explanation = "Use F to find a character to the left of the cursor." } },
  move_014 = { en = { title = "Stop after / on the left", explanation = "Use T to stop just after the target character on the left." } },
  move_015 = { en = { title = "Repeat the ( search", explanation = "Use ; to repeat the previous f search in the same direction." } },
  move_017 = { en = { title = "Move forward 4 words", explanation = "Use a count prefix to move across multiple words at once." } },
  move_019 = { en = { title = "Counted backward word motion", explanation = "A count prefix lets you repeat b multiple times at once." } },
  move_026 = { en = { title = "Move right 5 characters", explanation = "Use l with a count prefix to move several characters at once." } },
  move_028 = { en = { title = "Move down 4 lines", explanation = "Use j with a count prefix to move down multiple lines." } },
  move_030 = { en = { title = "Move up 4 lines", explanation = "Use k with a count prefix to move up multiple lines." } },
  move_031 = { en = { title = "Move to the end of the previous word", explanation = "ge moves back to the end of the previous word." } },
  move_032 = { en = { title = "Move to the end of the previous WORD", explanation = "gE moves back to the end of the previous WORD." } },
  move_033 = { en = { title = "Go to the first non-blank of the next line", explanation = "+ moves to the first non-blank character of the next line." } },
  move_034 = { en = { title = "Go to the first non-blank of the previous line", explanation = "- moves to the first non-blank character of the previous line." } },
  move_035 = { en = { title = "Repeat the : search", explanation = "Use ; to repeat the previous f search." } },
  move_036 = { en = { title = "Go back, then move one character", explanation = "After moving with f and ;, use , once to go back, then l to move to the next character." } },
  move_037 = { en = { title = "Move to the next sentence", explanation = ") moves to the start of the next sentence." } },
  move_038 = { en = { title = "Go back, then move inside", explanation = "After moving with f and ;, use , once to go back, then l to move onto the inner character." } },
  move_042 = { en = { title = "Move forward 5 words", explanation = "Use w with a count prefix to move across multiple words." } },
  move_045 = { en = { title = "Move to the end of the 4th word", explanation = "e also accepts a count prefix to advance multiple times." } },
  move_049 = { en = { title = "Move to the previous sentence", explanation = "( moves to the start of the previous sentence." } },
  move_050 = { en = { title = "Go to the top of the file", explanation = "Use gg to move to the first line of the file." } },
  move_051 = { en = { title = "Go to the end of the file", explanation = "Use G to move to the last line of the file." } },
  move_052 = { en = { title = "Jump to the matching bracket", explanation = "Use % to move between matching () [] {} brackets." } },
  move_053 = { en = { title = "Move to the next WORD start", explanation = "W moves by whitespace-separated WORDs." } },
  move_054 = { en = { title = "Move to the previous WORD start", explanation = "B moves backward by whitespace-separated WORDs." } },
  move_055 = { en = { title = "Move to the end of the WORD", explanation = "E moves to the end of a whitespace-separated WORD." } },
  move_056 = { en = { title = "Go to the last non-blank on the line", explanation = "g_ moves to the last non-blank character on the line." } },
  move_057 = { en = { title = "Jump to the next occurrence of the same word", explanation = "Use * to search forward for the word under the cursor." } },
  move_058 = { en = { title = "Jump to the previous occurrence of the same word", explanation = "Use # to search backward for the word under the cursor." } },
  move_059 = { en = { title = "Move to the next paragraph", explanation = "} moves to the next blank line, which marks a paragraph boundary." } },
  move_060 = { en = { title = "Move to the previous paragraph", explanation = "{ moves to the previous blank line, which marks a paragraph boundary." } },
  move_061 = { en = { title = "Select to the end of the line with Visual", explanation = "Use v$ to start characterwise Visual mode and extend to the end of the line." } },
  move_062 = { en = { title = "Extend to the next line with Visual Line", explanation = "Use Vj to start linewise Visual mode and extend to the next line." } },
  move_063 = { en = { title = "Search forward", explanation = "Use /beta<CR> to search forward and jump to the match." } },
  move_064 = { en = { title = "Search, then go to the next match", explanation = "Use /target<CR> to jump to the first match, then n to move to the next one." } },
  move_065 = { en = { title = "Search backward, then go to the previous match", explanation = "Use ?target<CR> to search upward, then n to move to the previous match in the same direction." } },
  edit_001 = { en = { title = "Delete one character", explanation = "Use x to delete the unwanted character under the cursor." } },
  edit_002 = { en = { title = "Delete a word", explanation = "Use dw to delete a word up to the next boundary." } },
  edit_003 = { en = { title = "Delete inner word", explanation = "Use diw to delete the word under the cursor with an inner text object." } },
  edit_004 = { en = { title = "Change the word to username", explanation = "ciw is a good fit for replacing the whole word." } },
  edit_005 = { en = { title = "Delete the line", explanation = "Use dd to delete the entire current line." } },
  edit_006 = { en = { title = "Delete to the end of the line", explanation = "Use D to delete from the cursor to the end of the line." } },
  edit_007 = { en = { title = "Change the rest of the line to new", explanation = "Use C to replace from the cursor to the end of the line." } },
  edit_008 = { en = { title = "Insert user at the front", explanation = "Use i to insert text before the cursor." } },
  edit_009 = { en = { title = "Append after the cursor", explanation = "Use a to append text after the cursor." } },
  edit_010 = { en = { title = "Append ; at the end", explanation = "Use A to move to the end of the line and insert there." } },
  edit_011 = { en = { title = "Add an item line below", explanation = "Use o to create a new line below the current one." } },
  edit_012 = { en = { title = "Add an item line above", explanation = "Use O to create a new line above the current one." } },
  edit_013 = { en = { title = "Insert i in the middle", explanation = "Use a to add a character right after the cursor." } },
  edit_014 = { en = { title = "Insert in the middle", explanation = "Use i to insert a character right before the cursor." } },
  edit_015 = { en = { title = "Delete 2 words", explanation = "Use 2dw to delete two words at once." } },
  edit_016 = { en = { title = "Change to the end of the word", explanation = "cw changes from the cursor to the end of the word. The trailing ; stays in place." } },
  edit_017 = { en = { title = "Delete 3 characters", explanation = "If you want to remove exactly three characters and keep what follows, use x with a count prefix." } },
  edit_018 = { en = { title = "Delete one character before the cursor", explanation = "Use X to delete the character just before the cursor." } },
  edit_019 = { en = { title = "Delete 2 lines", explanation = "2dd deletes the current line and the next line together." } },
  edit_020 = { en = { title = "Overwrite in Replace mode", explanation = "R enters Replace mode and overwrites existing characters one by one." } },
  edit_021 = { en = { title = "Toggle the case of a word", explanation = "Combine g~ with a motion to invert the case of a range." } },
  edit_022 = { en = { title = "Repeat the previous change", explanation = "Use . to repeat the last change once more." } },
  edit_023 = { en = { title = "Append { at the end", explanation = "A also works when you need to append multiple characters." } },
  edit_024 = { en = { title = "Insert at the first non-blank", explanation = "I moves to the first non-blank character on the line and starts inserting." } },
  edit_025 = { en = { title = "Insert at the absolute start of the line", explanation = "gI ignores indentation and starts inserting at the true beginning of the line. Here you only add // at the start." } },
  edit_026 = { en = { title = "Delete the last 2 characters", explanation = "If you are repeating the same deletion, 2x is shorter." } },
  edit_027 = { en = { title = "Move the line down", explanation = "Cut with dd, then paste with p to move the current line down by one." } },
  edit_028 = { en = { title = "Move the line up", explanation = "Cut with dd, then paste with P to move the current line up by one." } },
  edit_029 = { en = { title = "Replace one character", explanation = "Use r followed by a character to replace the character under the cursor immediately." } },
  edit_030 = { en = { title = "Delete a character, then insert 2 characters", explanation = "s deletes one character and enters Insert mode. If you need to enter two characters, r is not enough." } },
  edit_031 = { en = { title = "Replace the whole line", explanation = "S deletes the whole line and enters Insert mode." } },
  edit_032 = { en = { title = "Toggle character case", explanation = "~ swaps the case of the character under the cursor and moves right." } },
  edit_033 = { en = { title = "Join the lines", explanation = "J joins the current line with the next line using a single space." } },
  edit_034 = { en = { title = "Indent", explanation = "Use >> to indent the current line to the right." } },
  edit_035 = { en = { title = "Outdent", explanation = "Use << to shift the current line back to the left. After running it, the cursor stays on the fourth character instead of the first." } },
  edit_036 = { en = { title = "Make the word lowercase", explanation = "Use gu with a motion to lowercase the selected range." } },
  edit_037 = { en = { title = "Make the word uppercase", explanation = "Use gU with a motion to uppercase the selected range." } },
}

local function normalize_language(language)
  if language == nil or language == "" or language == "auto" then
    return "auto"
  end
  if language == "ja" or language == "en" then
    return language
  end
  return nil
end

function M.detect_language()
  local locale = vim.env.LC_ALL or vim.env.LC_MESSAGES or vim.env.LANG or ""
  if locale:match("^ja") then
    return "ja"
  end
  return "en"
end

function M.resolve_language(settings_or_language)
  local language = settings_or_language
  if type(settings_or_language) == "table" then
    language = settings_or_language.language
  end
  language = normalize_language(language)
  if language == nil or language == "auto" then
    return M.detect_language()
  end
  return language
end

function M.is_valid_language(language)
  return normalize_language(language) ~= nil
end

function M.t(settings, key, ...)
  local language = M.resolve_language(settings)
  local template = strings[language][key] or strings.en[key] or key
  local args = { ... }
  if #args == 0 then
    return template
  end
  return template:format(unpack(args))
end

local function translated_problem_field(problem, language, field)
  local entry = problem_translations[problem.id]
  if not entry then
    return nil
  end
  local localized = entry[language]
  if not localized then
    return nil
  end
  return localized[field]
end

function M.problem_field(problem, settings, field)
  local language = M.resolve_language(settings)
  local translated = translated_problem_field(problem, language, field)
  if translated ~= nil then
    return translated
  end
  if field == "description" and (problem.description == nil or problem.description == problem.title) then
    return M.problem_field(problem, settings, "title")
  end
  return problem[field]
end

function M.problem_title(problem, settings)
  return M.problem_field(problem, settings, "title")
end

function M.problem_description(problem, settings)
  return M.problem_field(problem, settings, "description")
end

function M.problem_explanation(problem, settings)
  return M.problem_field(problem, settings, "explanation")
end

return M
