local M = {
  _setup_done = false,
}

local storage = require("drill.storage")
local problems = require("drill.problems")
local session = require("drill.session")
local ui = require("drill.ui")
local commands = require("drill.commands")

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

function M.setup()
  if M._setup_done then
    return M
  end

  setup_snacks()

  M.storage = storage
  M.problems = problems
  M.session = session
  M.ui = ui
  M.progress = storage.load_progress()
  M.settings = storage.load_settings()

  function M.start(problem_id)
    local problem = problems.get(problem_id)
    if not problem then
      vim.notify("drill.nvim: unknown problem id " .. tostring(problem_id), vim.log.levels.ERROR)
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
