local M = {}

local function ensure_dir(path)
  if vim.fn.isdirectory(path) == 0 then
    local ok, err = pcall(vim.fn.mkdir, path, "p")
    if not ok then
      vim.notify("drill.nvim: failed to create dir " .. path .. ": " .. tostring(err), vim.log.levels.WARN)
      return false
    end
  end
  return true
end

local function read_json(path)
  if vim.fn.filereadable(path) == 0 then
    return nil
  end

  local ok, decoded = pcall(vim.fn.json_decode, table.concat(vim.fn.readfile(path), "\n"))
  if ok then
    return decoded
  end

  vim.notify("drill.nvim: failed to decode " .. path, vim.log.levels.ERROR)
  return nil
end

local function write_json(path, value)
  local ok, encoded = pcall(vim.fn.json_encode, value)
  if not ok then
    vim.notify("drill.nvim: failed to encode " .. path, vim.log.levels.ERROR)
    return false
  end

  local lines = vim.split(encoded, "\n", { plain = true })
  local write_ok = pcall(vim.fn.writefile, lines, path)
  if not write_ok then
    vim.notify("drill.nvim: failed to write " .. path, vim.log.levels.ERROR)
    return false
  end

  return true
end

local function now()
  return os.date("!%Y-%m-%dT%H:%M:%SZ")
end

function M.progress_path()
  local dir = vim.fn.stdpath("data") .. "/drill"
  if not ensure_dir(dir) then
    return nil
  end
  return dir .. "/progress.json"
end

function M.settings_path()
  local dir = vim.fn.stdpath("state") .. "/drill"
  if not ensure_dir(dir) then
    return nil
  end
  return dir .. "/settings.json"
end

function M.default_progress()
  return {
    version = 1,
    problems = {},
    updatedAt = now(),
  }
end

function M.default_settings()
  return {
    showHints = true,
    autoOpenResult = true,
    language = "auto",
  }
end

function M.load_progress()
  local path = M.progress_path()
  local progress = path and read_json(path) or nil
  if type(progress) ~= "table" then
    progress = M.default_progress()
  end

  progress.version = progress.version or 1
  progress.problems = progress.problems or {}
  progress.updatedAt = progress.updatedAt or now()
  return progress
end

function M.save_progress(progress)
  local path = M.progress_path()
  if not path then
    return false
  end
  progress.updatedAt = now()
  return write_json(path, progress)
end

function M.load_settings()
  local path = M.settings_path()
  local settings = path and read_json(path) or nil
  if type(settings) ~= "table" then
    settings = M.default_settings()
  end

  if settings.showHints == nil then
    settings.showHints = true
  end
  if settings.autoOpenResult == nil then
    settings.autoOpenResult = true
  end
  if settings.language == nil or settings.language == "" then
    settings.language = "auto"
  end
  return settings
end

function M.save_settings(settings)
  local path = M.settings_path()
  if not path then
    return false
  end
  return write_json(path, settings)
end

local rank_order = {
  S = 1,
  A = 2,
  F = 3,
}

function M.record_result(progress, problem_id, result)
  local current = progress.problems[problem_id] or {
    solved = false,
    attempts = 0,
    clears = 0,
  }

  current.attempts = (current.attempts or 0) + 1
  current.lastKeystrokes = result.keystrokes
  current.lastRank = result.rank
  current.lastPlayedAt = now()

  if result.success then
    current.solved = true
    current.clears = (current.clears or 0) + 1

    if current.bestKeystrokes == nil or result.keystrokes < current.bestKeystrokes then
      current.bestKeystrokes = result.keystrokes
    end

    if current.bestRank == nil or rank_order[result.rank] < rank_order[current.bestRank] then
      current.bestRank = result.rank
    end
  end

  progress.problems[problem_id] = current
  progress.lastProblemId = problem_id
  return M.save_progress(progress)
end

function M.clear_progress()
  local path = M.progress_path()
  if not path then
    return nil
  end
  local progress = M.default_progress()
  M.save_progress(progress)
  return progress
end

return M
