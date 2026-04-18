local judge = require("drill.judge")
local ui = require("drill.ui")
local problems = require("drill.problems")
local i18n = require("drill.i18n")

local M = {}

local ns = vim.api.nvim_create_namespace("drill_session")
local augroup = vim.api.nvim_create_augroup("drill_session", { clear = true })

local state = {
  active = nil,
}

local finish
local record_key

local synthetic_expansions = {
  x = { "d", "l" },
  X = { "d", "h" },
  s = { "c", "l" },
  S = { "c", "c" },
  D = { "d", "$" },
  C = { "c", "$" },
}

local function split_chars(text)
  return vim.split(text, "", { plain = true, trimempty = true })
end

local function key_label(key)
  return vim.fn.keytrans(key)
end

local function leader_label()
  local leader = vim.g.mapleader
  if leader == nil or leader == "" then
    leader = "\\"
  end
  return vim.fn.keytrans(leader)
end

local function buffer_lines(problem)
  if problem.type == "edit" or problem.type == "ex" then
    return vim.deepcopy(problem.initialContent)
  end
  return vim.deepcopy(problem.content)
end

local function is_ex_problem(session)
  local problem = session and problems.get(session.problemId)
  return problem ~= nil and problem.type == "ex"
end

local function record_text(session, text)
  for _, char in ipairs(split_chars(text)) do
    record_key(session, char)
  end
end

local function common_prefix_len(left, right)
  local limit = math.min(#left, #right)
  for index = 1, limit do
    if left:sub(index, index) ~= right:sub(index, index) then
      return index - 1
    end
  end
  return limit
end

local function set_cursor(winid, cursor)
  vim.api.nvim_win_set_cursor(winid, { cursor.row + 1, cursor.col })
end

local function close_result(session)
  if session.result_winid and vim.api.nvim_win_is_valid(session.result_winid) then
    vim.api.nvim_win_close(session.result_winid, true)
    session.result_winid = nil
  end
end

local function close_session_windows(session)
  if not session then
    return
  end
  close_result(session)
  ui.close_hud(session)
  if session.winid and vim.api.nvim_win_is_valid(session.winid) then
    vim.api.nvim_win_close(session.winid, true)
  end
end

local function refresh_state(session, problem)
  local current = judge.current_state(session.bufnr, session.winid)
  session.currentLines = current.lines
  session.currentCursor = current.cursor
  session.mode = current.mode
  local status = ("%s  %s  keys:%d/%d  mode:%s"):format(
    problem.id,
    i18n.problem_title(problem, session.settings),
    session.keystrokeCount,
    problem.maxKeystrokes,
    session.mode
  )
  vim.wo[session.winid].statusline = status
  ui.render_hud(session, problem)
end

local function evaluate_current(app)
  local current = state.active
  if not current or current.finished or not vim.api.nvim_buf_is_valid(current.bufnr) then
    return
  end

  current.ex_command_executing = false

  local problem = problems.get(current.problemId)
  if not problem then
    return
  end

  refresh_state(current, problem)
  local evaluation = judge.evaluate(problem, {
    lines = current.currentLines,
    cursor = current.currentCursor,
    mode = current.mode,
  }, current.keystrokeCount)

  if evaluation.done then
    finish(app, evaluation.success, evaluation.reason, evaluation.success)
  end
end

record_key = function(session, label)
  session.keystrokeCount = session.keystrokeCount + 1
  table.insert(session.keystrokes, label)
  if label:match("^%d$") then
    session.pending_count_prefix = (session.pending_count_prefix or "") .. label
  else
    local count_prefix = session.pending_count_prefix
    session.pending_count_prefix = nil
    if count_prefix and synthetic_expansions[label] then
      session.pending_internal_count_echo = vim.split(count_prefix, "", { plain = true, trimempty = true })
    else
      session.pending_internal_count_echo = nil
    end
  end
  local expansion = synthetic_expansions[label]
  if expansion then
    for _, expanded_key in ipairs(expansion) do
      table.insert(session.skip_keys, expanded_key)
    end
  end
  session.isDirty = true
end

finish = function(app, success, reason, show_solution)
  local session = state.active
  if not session or session.finished then
    return
  end

  local problem = problems.get(session.problemId)
  if not problem then
    return
  end

  session.finished = true
  refresh_state(session, problem)

  local rank = judge.compute_rank(problem, session.keystrokeCount, success)
  local result = {
    success = success,
    rank = rank,
    keystrokes = session.keystrokeCount,
  }

  app.storage.record_result(app.progress, problem.id, result)

  ui.show_result(session, {
    rank = rank,
    keystrokes = session.keystrokeCount,
    message = success and i18n.t(app.settings, "success", rank)
      or (reason == "giveup" and i18n.t(app.settings, "gave_up") or i18n.t(app.settings, "failed")),
    show_solution = show_solution,
  }, problem, app.progress.problems[problem.id], app.settings)

  if success then
    vim.notify(i18n.t(app.settings, "cleared_with_rank", problem.id, rank), vim.log.levels.INFO)
  elseif reason == "limit" then
    vim.notify(i18n.t(app.settings, "failed_limit", problem.id, problem.maxKeystrokes), vim.log.levels.WARN)
  end
end

function M.current()
  return state.active
end

function M.reset(app)
  local session = state.active
  if not session then
    vim.notify(i18n.t(app.settings, "no_active_session"), vim.log.levels.WARN)
    return
  end

  local problem = problems.get(session.problemId)
  if not problem then
    return
  end

  close_result(session)
  vim.bo[session.bufnr].modifiable = true
  vim.api.nvim_buf_set_lines(session.bufnr, 0, -1, false, buffer_lines(problem))
  set_cursor(session.winid, problem.initialCursor)
  session.keystrokes = {}
  session.keystrokeCount = 0
  session.pending_leader = nil
  session.pending_count_prefix = nil
  session.pending_internal_count_echo = nil
  session.ex_cmdline_active = false
  session.ex_cmdline_prev = nil
  session.ex_command_executing = false
  session.isDirty = false
  session.gaveUp = false
  session.finished = false
  if problem.mode == "insert" then
    vim.cmd("startinsert")
  else
    vim.cmd("stopinsert")
  end
  refresh_state(session, problem)
end

function M.give_up(app)
  local session = state.active
  if not session then
    vim.notify(i18n.t(app.settings, "no_active_session"), vim.log.levels.WARN)
    return
  end
  session.gaveUp = true
  finish(app, false, "giveup", true)
end

function M.next(app)
  local session = state.active
  local next_result = problems.next_problem(session and session.problemId or app.progress.lastProblemId)
  local next_problem = next_result and next_result.problem or nil
  if next_problem then
    app.start(next_problem.id)
  else
    vim.notify(i18n.t(app.settings, "reached_last_problem"), vim.log.levels.INFO)
  end
end

function M.start(app, problem)
  close_session_windows(state.active)
  vim.cmd("tabnew")
  local winid = vim.api.nvim_get_current_win()
  local bufnr = vim.api.nvim_get_current_buf()
  vim.bo[bufnr].buftype = "nofile"
  vim.bo[bufnr].bufhidden = "wipe"
  vim.bo[bufnr].swapfile = false
  vim.bo[bufnr].modifiable = true
  vim.bo[bufnr].filetype = "drill"
  -- Keep edit problems deterministic regardless of the user's global indent settings.
  vim.bo[bufnr].expandtab = true
  vim.bo[bufnr].shiftwidth = 4
  vim.bo[bufnr].softtabstop = 4
  vim.bo[bufnr].tabstop = 4
  vim.api.nvim_buf_set_name(bufnr, "drill://" .. problem.id)
  vim.wo[winid].number = true
  vim.wo[winid].relativenumber = false
  vim.wo[winid].wrap = false

  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, buffer_lines(problem))
  set_cursor(winid, problem.initialCursor)

  state.active = {
    problemId = problem.id,
    bufnr = bufnr,
    winid = winid,
    currentLines = buffer_lines(problem),
    currentCursor = vim.deepcopy(problem.initialCursor),
    mode = problem.mode,
    settings = app.settings,
    keystrokes = {},
    skip_keys = {},
    pending_leader = nil,
    pending_count_prefix = nil,
    pending_internal_count_echo = nil,
    ex_cmdline_active = false,
    ex_cmdline_prev = nil,
    ex_command_executing = false,
    keystrokeCount = 0,
    isDirty = false,
    gaveUp = false,
    finished = false,
  }

  vim.keymap.set("n", "q", function()
    vim.notify(i18n.t(app.settings, "use_giveup"), vim.log.levels.INFO)
  end, { buffer = bufnr, silent = true })

  app.progress.lastProblemId = problem.id
  app.storage.save_progress(app.progress)

  if problem.mode == "insert" then
    vim.cmd("startinsert")
  else
    vim.cmd("stopinsert")
  end

  refresh_state(state.active, problem)
end

function M.attach(app)
  vim.on_key(function(key)
    local session = state.active
    if not session or session.finished then
      return
    end

    local mode_info = vim.api.nvim_get_mode()
    if mode_info.blocking then
      return
    end

    local in_cmdline = mode_info.mode:sub(1, 1) == "c"
    local ex_problem = is_ex_problem(session)
    if in_cmdline then
      local cmdtype = vim.fn.getcmdtype()
      if cmdtype == ":" then
        if not ex_problem then
          return
        end
      elseif cmdtype ~= "/" and cmdtype ~= "?" then
        return
      end
    end

    if not in_cmdline and vim.api.nvim_get_current_buf() ~= session.bufnr then
      return
    end

    local label = key_label(key)
    local leader = leader_label()

    if label:match("^<t_.*>$") then
      return
    end

    if ex_problem and session.ex_command_executing and not in_cmdline then
      return
    end

    if in_cmdline and ex_problem then
      if not session.ex_cmdline_active and label == ":" then
        session.ex_cmdline_active = true
        record_key(session, label)
      end
      return
    end

    if session.pending_internal_count_echo and #session.pending_internal_count_echo > 0 then
      if session.pending_internal_count_echo[1] == label then
        table.remove(session.pending_internal_count_echo, 1)
        if #session.pending_internal_count_echo == 0 then
          session.pending_internal_count_echo = nil
        end
        return
      end
      session.pending_internal_count_echo = nil
    end

    if #session.skip_keys > 0 then
      for i, skip_key in ipairs(session.skip_keys) do
        if skip_key == label then
          table.remove(session.skip_keys, i)
          return
        end
      end
    end

    if not in_cmdline and session.pending_leader then
      local combo = session.pending_leader.label .. label
      local mapping = vim.fn.maparg(combo, "n", false, true)
      if type(mapping) == "table" and not vim.tbl_isempty(mapping) then
        session.pending_leader = nil
        return
      end
      record_key(session, session.pending_leader.label)
      session.pending_leader = nil
    end

    if not in_cmdline and session.mode == "normal" and label == leader then
      local token = vim.loop.hrtime()
      session.pending_leader = {
        label = label,
        token = token,
      }
      vim.defer_fn(function()
        local current = state.active
        if not current or current.pending_leader == nil or current.pending_leader.token ~= token then
          return
        end
        record_key(current, current.pending_leader.label)
        current.pending_leader = nil
        vim.schedule(function()
          evaluate_current(app)
        end)
      end, vim.o.timeoutlen)
      return
    end

    record_key(session, label)

    vim.schedule(function()
      evaluate_current(app)
    end)
  end, ns)

  vim.api.nvim_create_autocmd("CmdlineLeave", {
    group = augroup,
    callback = function(args)
      local session = state.active
      if not session or session.finished or not is_ex_problem(session) or args.match ~= ":" then
        return
      end

      if session.ex_cmdline_active then
        record_key(session, "<CR>")
      end
      session.ex_cmdline_active = false
      session.ex_cmdline_prev = nil
      session.ex_command_executing = true
      vim.schedule(function()
        evaluate_current(app)
      end)
    end,
  })

  vim.api.nvim_create_autocmd("CmdlineEnter", {
    group = augroup,
    callback = function(args)
      local session = state.active
      if not session or session.finished or not is_ex_problem(session) or args.match ~= ":" then
        return
      end

      session.ex_cmdline_active = true
      session.ex_cmdline_prev = vim.fn.getcmdline()
    end,
  })

  vim.api.nvim_create_autocmd("CmdlineChanged", {
    group = augroup,
    callback = function(args)
      local session = state.active
      if not session or session.finished or not is_ex_problem(session) or args.match ~= ":" or not session.ex_cmdline_active then
        return
      end

      local previous = session.ex_cmdline_prev or ""
      local current = vim.fn.getcmdline()

      if (previous == "" or previous == ":") and current == ":'<,'>" then
        session.ex_cmdline_prev = current
        return
      end

      local prefix_len = common_prefix_len(previous, current)

      if #previous > prefix_len then
        for _ = prefix_len + 1, #previous do
          record_key(session, "<BS>")
        end
      end

      if #current > prefix_len then
        record_text(session, current:sub(prefix_len + 1))
      end

      session.ex_cmdline_prev = current
    end,
  })
end

return M
