local M = {}

local problems = require("drill.problems")

local state = {
  stats_bufnr = nil,
  stats_winid = nil,
}

local function difficulty_label(level)
  return ("D%d"):format(level)
end

local function status_label(progress)
  if not progress then
    return "[ ]"
  end
  local rank = progress.bestRank or " "
  return progress.solved and ("[" .. rank .. "]") or "[ ]"
end

local function close_window(winid)
  if winid and vim.api.nvim_win_is_valid(winid) then
    vim.api.nvim_win_close(winid, true)
  end
end

local function configure_scratch(bufnr, filetype)
  vim.bo[bufnr].buftype = "nofile"
  vim.bo[bufnr].bufhidden = "wipe"
  vim.bo[bufnr].swapfile = false
  vim.bo[bufnr].modifiable = true
  vim.bo[bufnr].filetype = filetype
end

local function open_tab_buffer(name, filetype)
  vim.cmd("tabnew")
  local winid = vim.api.nvim_get_current_win()
  local bufnr = vim.api.nvim_get_current_buf()
  configure_scratch(bufnr, filetype)
  vim.api.nvim_buf_set_name(bufnr, name)
  return bufnr, winid
end

local function problem_items(app, difficulty)
  local items = {}
  for _, problem in ipairs(problems.load()) do
    if not difficulty or problem.difficulty == difficulty then
      local progress = app.progress.problems[problem.id]
      table.insert(items, {
        problem = problem,
        text = ("%s %-5s %-12s %s"):format(
          status_label(progress),
          difficulty_label(problem.difficulty),
          problem.id,
          problem.title
        ),
        description = ("%s | tags: %s | optimal/max: %d/%d"):format(
          problem.description,
          table.concat(problem.tags, ", "),
          problem.optimalKeystrokes,
          problem.maxKeystrokes
        ),
      })
    end
  end
  return items
end

local function problem_label(item)
  return item.text .. "  " .. item.description
end

local function select_with_snacks(items, on_choice, difficulty)
  local ok, picker = pcall(require, "snacks.picker")
  if not ok or type(picker.select) ~= "function" then
    return false
  end

  local prompt = "drill.nvim problems"
  if difficulty then
    prompt = prompt .. " (Difficulty " .. difficulty .. ")"
  end

  local selected = pcall(picker.select, items, {
    prompt = prompt,
    format_item = function(item)
      return item.text .. "  " .. item.description
    end,
  }, function(choice)
    if choice then
      on_choice(choice)
    end
  end)

  return selected
end

function M.render_problem_list(app, difficulty)
  local items = problem_items(app, difficulty)
  local on_choice = function(choice)
    app.start(choice.problem.id)
  end

  if select_with_snacks(items, on_choice, difficulty) then
    return
  end

  local prompt = "drill.nvim problem"
  if difficulty then
    prompt = prompt .. " (Difficulty " .. difficulty .. ")"
  end

  vim.ui.select(items, {
    prompt = prompt,
    format_item = problem_label,
  }, on_choice)
end

function M.render_stats(app)
  close_window(state.stats_winid)

  local problems_list = problems.load()
  local total = #problems_list
  local solved = 0
  local attempts = 0
  local clears = 0
  local best_s = 0
  local best_a = 0

  for _, problem in ipairs(problems_list) do
    local progress = app.progress.problems[problem.id]
    if progress then
      attempts = attempts + (progress.attempts or 0)
      clears = clears + (progress.clears or 0)
      if progress.solved then
        solved = solved + 1
      end
      if progress.bestRank == "S" then
        best_s = best_s + 1
      elseif progress.bestRank == "A" then
        best_a = best_a + 1
      end
    end
  end

  local lines = {
    "drill.nvim Stats",
    "",
    ("Total problems: %d"):format(total),
    ("Solved: %d"):format(solved),
    ("Attempts: %d"):format(attempts),
    ("Clears: %d"):format(clears),
    ("Best rank S: %d"):format(best_s),
    ("Best rank A: %d"):format(best_a),
    "",
    "Per problem:",
    "",
  }

  for _, problem in ipairs(problems_list) do
    local progress = app.progress.problems[problem.id]
    local summary = progress
        and ("%s attempts=%d clears=%d best=%s best_keys=%s"):format(
          progress.solved and "[x]" or "[ ]",
          progress.attempts or 0,
          progress.clears or 0,
          progress.bestRank or "-",
          progress.bestKeystrokes and tostring(progress.bestKeystrokes) or "-"
        )
      or "[ ] attempts=0 clears=0 best=- best_keys=-"
    table.insert(lines, ("%s %s %s"):format(problem.id, difficulty_label(problem.difficulty), summary))
  end

  local bufnr, winid = open_tab_buffer("drill://stats", "drill-stats")

  state.stats_bufnr = bufnr
  state.stats_winid = winid

  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
  vim.bo[bufnr].modifiable = false
  vim.wo[winid].number = false
  vim.wo[winid].relativenumber = false
  vim.wo[winid].wrap = false

  vim.keymap.set("n", "q", function()
    close_window(winid)
  end, { buffer = bufnr, silent = true })
end

function M.render_hud(session, problem)
  local previous_win = vim.api.nvim_get_current_win()

  if session.hud_winid == nil or not vim.api.nvim_win_is_valid(session.hud_winid) then
    vim.api.nvim_set_current_win(session.winid)
    vim.cmd("botright vsplit")
    session.hud_winid = vim.api.nvim_get_current_win()
    session.hud_bufnr = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_win_set_buf(session.hud_winid, session.hud_bufnr)
    configure_scratch(session.hud_bufnr, "drill-hud")
    vim.api.nvim_buf_set_name(session.hud_bufnr, "drill://session-info")
    vim.cmd("vertical resize 42")
  end

  local function format_target(prob)
    local target_lines = {}
    local content = prob.type == "edit" and prob.targetContent or prob.content
    local cursor = prob.targetCursor

    for i, line in ipairs(content) do
      table.insert(target_lines, line)
      if i - 1 == cursor.row then
        local arrow_line = string.rep(" ", cursor.col) .. "^"
        table.insert(target_lines, arrow_line)
      end
    end
    table.insert(target_lines, ("Mode: %s"):format(prob.targetMode))
    return target_lines
  end

  local lines = {
    ("Problem: %s"):format(problem.title),
    problem.description,
    "",
    "Goal:",
  }

  local target_info = format_target(problem)
  for _, line in ipairs(target_info) do
    table.insert(lines, "  " .. line)
  end

  table.insert(lines, "")
  table.insert(lines, ("Mode: %s"):format(session.mode))
  table.insert(lines, ("Keys: %d / %d"):format(session.keystrokeCount, problem.maxKeystrokes))
  table.insert(lines, ("Remaining: %d"):format(math.max(problem.maxKeystrokes - session.keystrokeCount, 0)))

  if #session.keystrokes > 0 then
    table.insert(lines, "")
    table.insert(lines, "History:")
    table.insert(lines, table.concat(vim.list_slice(session.keystrokes, math.max(#session.keystrokes - 9, 1), #session.keystrokes), " "))
  end

  table.insert(lines, "")
  table.insert(lines, "Commands:")
  table.insert(lines, ",p  problems")
  table.insert(lines, ",n  next")
  table.insert(lines, ",r  reset")
  table.insert(lines, ",g  give up")
  table.insert(lines, "")
  table.insert(lines, ":DrillReset")
  table.insert(lines, ":DrillGiveUp")
  table.insert(lines, ":DrillNext")

  vim.bo[session.hud_bufnr].modifiable = true
  vim.api.nvim_buf_set_lines(session.hud_bufnr, 0, -1, false, lines)
  vim.bo[session.hud_bufnr].modifiable = false
  vim.wo[session.hud_winid].number = false
  vim.wo[session.hud_winid].relativenumber = false
  vim.wo[session.hud_winid].wrap = true
  vim.wo[session.hud_winid].winfixwidth = true

  if session.winid and vim.api.nvim_win_is_valid(session.winid) then
    vim.api.nvim_set_current_win(session.winid)
  elseif previous_win and vim.api.nvim_win_is_valid(previous_win) then
    vim.api.nvim_set_current_win(previous_win)
  end
end

function M.close_hud(session)
  close_window(session and session.hud_winid)
  session.hud_winid = nil
end

function M.show_result(session, result, problem, progress_entry, settings)
  if not settings.autoOpenResult then
    vim.notify(("drill.nvim: %s rank=%s keys=%d"):format(result.message, result.rank, result.keystrokes))
    return
  end

  close_window(session.result_winid)

  local lines = {
    result.message,
    "",
    ("Rank: %s"):format(result.rank),
    ("Keystrokes: %d"):format(result.keystrokes),
    ("Best: %s"):format(progress_entry and progress_entry.bestKeystrokes and tostring(progress_entry.bestKeystrokes) or "-"),
    ("Optimal: %d"):format(problem.optimalKeystrokes),
    ("Max: %d"):format(problem.maxKeystrokes),
  }

  if result.show_solution then
    table.insert(lines, "")
    table.insert(lines, "Solution:")
    table.insert(lines, problem.solution)
    table.insert(lines, "")
    table.insert(lines, "Explanation:")
    table.insert(lines, problem.explanation)
  end

  vim.api.nvim_set_current_win(session.winid)
  vim.cmd("botright split")
  local winid = vim.api.nvim_get_current_win()
  local bufnr = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_win_set_buf(winid, bufnr)
  configure_scratch(bufnr, "drill-result")
  vim.api.nvim_buf_set_name(bufnr, "drill://result")
  local max_height = math.max(8, math.floor(vim.o.lines / 2))
  local height = math.min(math.max(#lines + 1, 8), max_height)
  vim.cmd(("resize %d"):format(height))

  session.result_bufnr = bufnr
  session.result_winid = winid
  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
  vim.bo[bufnr].modifiable = false
  vim.wo[winid].number = false
  vim.wo[winid].relativenumber = false
  vim.wo[winid].wrap = true
  vim.wo[winid].winfixheight = true

  vim.keymap.set("n", "q", function()
    close_window(winid)
  end, { buffer = bufnr, silent = true })
  vim.keymap.set("n", "<Esc>", function()
    close_window(winid)
  end, { buffer = bufnr, silent = true })
end

return M
