local M = {}

local function mode_group(mode)
  if mode:sub(1, 1) == "i" then
    return "insert"
  end
  if mode:sub(1, 1) == "v" then
    return "visual"
  end
  if mode == "V" then
    return "visual_line"
  end
  if mode == "\22" then
    return "visual_block"
  end
  return "normal"
end

function M.current_mode()
  return mode_group(vim.api.nvim_get_mode().mode)
end

function M.current_state(bufnr, winid)
  local cursor = vim.api.nvim_win_get_cursor(winid)
  return {
    lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false),
    cursor = {
      row = cursor[1] - 1,
      col = cursor[2],
    },
    mode = M.current_mode(),
  }
end

local function cursor_matches(problem, state)
  local targets = problem.targetCursors or { problem.targetCursor }
  for _, cursor in ipairs(targets) do
    if state.cursor.row == cursor.row and state.cursor.col == cursor.col then
      return true
    end
  end
  return false
end

local function mode_matches(problem, state)
  if problem.targetMode == "visual" then
    return state.mode == "visual" or state.mode == "visual_line" or state.mode == "visual_block"
  end
  return state.mode == problem.targetMode
end

local function content_matches(problem, state)
  local target = (problem.type == "edit" or problem.type == "ex") and problem.targetContent or problem.content
  return vim.deep_equal(state.lines, target)
end

function M.is_success(problem, state)
  if not cursor_matches(problem, state) or not mode_matches(problem, state) then
    return false
  end

  if problem.type == "edit" or problem.type == "ex" then
    return content_matches(problem, state)
  end

  return true
end

function M.compute_rank(problem, keystrokes, success)
  if not success then
    return "F"
  end
  if keystrokes <= problem.optimalKeystrokes then
    return "S"
  end
  return "A"
end

function M.evaluate(problem, state, keystroke_count)
  local success = M.is_success(problem, state)
  if success then
    return {
      done = true,
      success = true,
      rank = M.compute_rank(problem, keystroke_count, true),
      reason = "success",
    }
  end

  if keystroke_count > problem.maxKeystrokes then
    return {
      done = true,
      success = false,
      rank = "F",
      reason = "limit",
    }
  end

  return {
    done = false,
  }
end

return M
