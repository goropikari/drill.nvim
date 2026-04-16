local M = {}

function M.register(app)
  local i18n = require("drill.i18n")

  local function register(name, fn, opts)
    vim.api.nvim_create_user_command(name, fn, opts or {})
  end

  local function start_command(opts)
    if opts.args ~= "" then
      app.start(opts.args)
    else
      app.show_problems()
    end
  end

  local complete_problem = function()
    local result = {}
    for _, problem in ipairs(app.problems.load()) do
      table.insert(result, problem.id)
    end
    return result
  end

  register("DrillStart", start_command, {
    nargs = "?",
    complete = complete_problem,
  })
  register("VimDrillStart", start_command, {
    nargs = "?",
    complete = complete_problem,
  })

  local function problems_command(opts)
    local difficulty = tonumber(opts.args)
    app.show_problems(difficulty)
  end

  local complete_difficulty = function()
    local result = {}
    local seen = {}
    for _, problem in ipairs(app.problems.load()) do
      local d = tostring(problem.difficulty)
      if not seen[d] then
        table.insert(result, d)
        seen[d] = true
      end
    end
    table.sort(result)
    return result
  end

  register("DrillProblems", problems_command, {
    nargs = "?",
    complete = complete_difficulty,
  })
  register("VimDrillProblems", problems_command, {
    nargs = "?",
    complete = complete_difficulty,
  })

  local function stats_command()
    app.show_stats()
  end
  register("DrillStats", stats_command)
  register("VimDrillStats", stats_command)

  local function reset_command()
    app.session.reset(app)
  end
  register("DrillReset", reset_command)
  register("VimDrillReset", reset_command)

  local function give_up_command()
    app.session.give_up(app)
  end
  register("DrillGiveUp", give_up_command)
  register("VimDrillGiveUp", give_up_command)

  local function next_command()
    app.session.next(app)
  end
  register("DrillNext", next_command)
  register("VimDrillNext", next_command)

  local function clear_progress_command()
    vim.ui.input({ prompt = i18n.t(app.settings, "clear_progress_prompt") }, function(input)
      if input and input:lower() == "y" then
        app.progress = app.storage.clear_progress()
        vim.notify(i18n.t(app.settings, "all_progress_cleared"), vim.log.levels.INFO)
      end
    end)
  end
  register("DrillClearProgress", clear_progress_command)

  local function language_command(opts)
    app.set_language(opts.args)
  end

  local complete_language = function()
    return { "auto", "en", "ja" }
  end

  register("DrillLang", language_command, {
    nargs = 1,
    complete = complete_language,
  })
  register("VimDrillLang", language_command, {
    nargs = 1,
    complete = complete_language,
  })
end

return M
