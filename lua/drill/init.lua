local M = {
  _setup_done = false,
}

local storage = require("drill.storage")
local problems = require("drill.problems")
local session = require("drill.session")
local ui = require("drill.ui")
local commands = require("drill.commands")
local i18n = require("drill.i18n")

local function setup_snacks()
  local ok, snacks = pcall(require, "snacks")
  if not ok then
    return
  end

  if snacks.did_setup then
    return
  end

  pcall(snacks.setup, {
    picker = { enabled = true },
  })
end

function M.setup(opts)
  if M._setup_done then
    return M
  end

  opts = opts or {}

  setup_snacks()

  M.storage = storage
  M.problems = problems
  M.session = session
  M.ui = ui
  M.progress = storage.load_progress()
  M.settings = storage.load_settings()
  if opts.language ~= nil then
    if not i18n.is_valid_language(opts.language) then
      error(i18n.t(M.settings, "invalid_language"))
    end
    M.settings.language = opts.language
  end

  function M.set_language(language, persist)
    if not i18n.is_valid_language(language) then
      vim.notify(i18n.t(M.settings, "invalid_language"), vim.log.levels.ERROR)
      return false
    end

    M.settings.language = language
    if persist ~= false then
      M.storage.save_settings(M.settings)
    end
    vim.notify(i18n.t(M.settings, "language_updated", i18n.resolve_language(M.settings)), vim.log.levels.INFO)
    return true
  end

  function M.start(problem_id)
    local problem = problems.get(problem_id)
    if not problem then
      vim.notify(i18n.t(M.settings, "unknown_problem_id", tostring(problem_id)), vim.log.levels.ERROR)
      return
    end
    session.start(M, problem)
  end

  function M.show_problems(difficulty)
    ui.render_problem_list(M, difficulty)
  end

  function M.show_stats()
    ui.render_stats(M)
  end

  commands.register(M)
  session.attach(M)

  M._setup_done = true
  return M
end

return M
