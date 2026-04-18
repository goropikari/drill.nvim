local M = {}

local cache = nil
local type_order = {
  move = 1,
  edit = 2,
  ex = 3,
}

local function plugin_root()
  local runtime = vim.api.nvim_get_runtime_file("lua/drill/init.lua", false)[1]
  if not runtime then
    error("drill.nvim: runtime file not found")
  end
  return vim.fn.fnamemodify(runtime, ":p:h:h:h")
end

local function read_json(path)
  local ok, decoded = pcall(vim.fn.json_decode, table.concat(vim.fn.readfile(path), "\n"))
  if not ok then
    return nil, "invalid json: " .. path
  end
  if type(decoded) ~= "table" then
    return nil, "json root must be an array: " .. path
  end
  return decoded
end

local function has_cursor(value)
  return type(value) == "table" and type(value.row) == "number" and type(value.col) == "number"
end

local function has_cursors(value)
  if type(value) ~= "table" then
    return false
  end
  for _, cursor in ipairs(value) do
    if not has_cursor(cursor) then
      return false
    end
  end
  return true
end

local function has_lines(value)
  if type(value) ~= "table" then
    return false
  end
  for _, line in ipairs(value) do
    if type(line) ~= "string" then
      return false
    end
  end
  return true
end

local function preprocess(problem)
  if problem.type then
    return problem
  end

  -- Determine type from ID prefix
  if problem.id:match("^move_") then
    problem.type = "move"
  elseif problem.id:match("^edit_") then
    problem.type = "edit"
  elseif problem.id:match("^ex_") then
    problem.type = "ex"
  end

  -- Use title as description if missing
  if not problem.description then
    problem.description = problem.title
  end

  -- Parse mode "initial → target"
  if type(problem.mode) == "string" and problem.mode:match(" → ") then
    local modes = vim.split(problem.mode, " → ", { plain = true })
    problem.mode = modes[1]
    problem.targetMode = modes[2]
  end

  -- Function to extract lines and cursor from content with [CURSOR]
  local function parse_content(str)
    local lines = vim.split(str, "\n", { plain = true })
    local cursor = { row = 0, col = 0 }
    for i, line in ipairs(lines) do
      local start, finish = line:find("[CURSOR]", 1, true)
      if start then
        cursor.row = i - 1
        cursor.col = start - 1
        lines[i] = line:sub(1, start - 1) .. line:sub(finish + 1)
        break
      end
    end
    return lines, cursor
  end

  if problem.before then
    local lines, cursor = parse_content(problem.before)
    problem.initialContent = lines
    problem.initialCursor = cursor
    if problem.type == "move" then
      problem.content = lines
    end
  end

  if problem.after then
    local lines, cursor = parse_content(problem.after)
    problem.targetContent = lines
    problem.targetCursor = cursor
  end

  return problem
end

local function validate_common(problem)
  local required = {
    "id",
    "type",
    "title",
    "description",
    "solution",
    "explanation",
    "mode",
    "targetMode",
    "initialCursor",
    "targetCursor",
    "maxKeystrokes",
    "optimalKeystrokes",
    "tags",
    "difficulty",
  }

  for _, key in ipairs(required) do
    if problem[key] == nil then
      return false, ("missing field '%s' in %s"):format(key, vim.inspect(problem.id))
    end
  end

  if not has_cursor(problem.initialCursor) or not has_cursor(problem.targetCursor) then
    return false, "cursor must have row and col"
  end
  if problem.targetCursors ~= nil and not has_cursors(problem.targetCursors) then
    return false, "targetCursors must be an array of cursors"
  end
  if type(problem.tags) ~= "table" then
    return false, "tags must be an array"
  end
  return true
end

local function validate(problem)
  local ok, err = validate_common(problem)
  if not ok then
    return ok, err
  end

  if problem.type == "move" then
    if not has_lines(problem.content) then
      return false, "move problem requires content"
    end
    return true
  end

  if problem.type == "edit" or problem.type == "ex" then
    if not has_lines(problem.initialContent) or not has_lines(problem.targetContent) then
      return false, ("%s problem requires initialContent and targetContent"):format(problem.type)
    end
    return true
  end

  return false, "unknown problem type: " .. tostring(problem.type)
end

function M.load()
  if cache then
    return cache
  end

  local dir = plugin_root() .. "/data/problems"
  local files = vim.fn.globpath(dir, "*.json", false, true)
  table.sort(files)

  local problems = {}
  for _, path in ipairs(files) do
    local decoded, err = read_json(path)
    if not decoded then
      vim.notify("drill.nvim: " .. err, vim.log.levels.ERROR)
    else
      for _, problem in ipairs(decoded) do
        problem = preprocess(problem)
        local valid, validation_err = validate(problem)
        if valid then
          table.insert(problems, problem)
        else
          vim.notify("drill.nvim: " .. validation_err, vim.log.levels.ERROR)
        end
      end
    end
  end

  table.sort(problems, function(a, b)
    local a_order = type_order[a.type] or math.huge
    local b_order = type_order[b.type] or math.huge
    if a_order ~= b_order then
      return a_order < b_order
    end
    return a.id < b.id
  end)

  cache = problems
  return cache
end

function M.reload()
  cache = nil
  return M.load()
end

function M.get(problem_id)
  for _, problem in ipairs(M.load()) do
    if problem.id == problem_id then
      return problem
    end
  end
  return nil
end

function M.next_problem(current_id)
  local problems = M.load()
  for index, problem in ipairs(problems) do
    if problem.id == current_id then
      return {
        problem = problems[index + 1],
        wrapped = false,
      }
    end
  end
  return {
    problem = problems[1],
    wrapped = false,
  }
end

return M
