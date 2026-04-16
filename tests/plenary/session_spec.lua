local drill = require("drill")
local judge = require("drill.judge")
local problems = require("drill.problems")
local session = require("drill.session")

local function current_state(problem_id)
  local s = session.current()
  local problem = problems.get(problem_id)
  local state = judge.current_state(s.bufnr, s.winid)
  return s, problem, state
end

local function start(problem_id)
  if session.current() then
    pcall(vim.cmd, "vnew")
  end
  drill.start(problem_id)
end

describe("drill.nvim regressions", function()
  before_each(function()
    problems.reload()
  end)

  it("counts 3x as two keystrokes", function()
    start("edit_017")
    vim.cmd("normal! 3x")

    local s = session.current()
    assert.are.same(2, s.keystrokeCount)
    assert.are.same({ "3", "x" }, s.keystrokes)
  end)

  it("counts X as one keystroke", function()
    start("edit_018")
    vim.cmd("normal! X")

    local s = session.current()
    assert.are.same(1, s.keystrokeCount)
    assert.are.same({ "X" }, s.keystrokes)
  end)

  it("requires gE for move_032", function()
    start("move_032")
    vim.cmd("normal! ge")

    local _, problem, bad_state = current_state("move_032")
    assert.is_false(judge.is_success(problem, bad_state))

    start("move_032")
    vim.cmd("normal! gE")

    local _, _, good_state = current_state("move_032")
    assert.is_true(judge.is_success(problem, good_state))
  end)

  it("requires { for move_060", function()
    start("move_060")
    vim.cmd("normal! k")

    local _, problem, bad_state = current_state("move_060")
    assert.is_false(judge.is_success(problem, bad_state))

    start("move_060")
    vim.cmd("normal! {")

    local _, _, good_state = current_state("move_060")
    assert.is_true(judge.is_success(problem, good_state))
  end)

  it("requires g~w for edit_021", function()
    start("edit_021")
    vim.cmd("normal! v$~")

    local _, problem, bad_state = current_state("edit_021")
    assert.is_false(judge.is_success(problem, bad_state))

    start("edit_021")
    vim.cmd("normal! g~w")

    local _, _, good_state = current_state("edit_021")
    assert.is_true(judge.is_success(problem, good_state))
  end)
end)
