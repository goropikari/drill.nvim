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

  it("requires ( for move_049", function()
    start("move_049")
    vim.cmd("normal! B")

    local _, problem, bad_state = current_state("move_049")
    assert.is_false(judge.is_success(problem, bad_state))

    start("move_049")
    vim.cmd("normal! (")

    local _, _, good_state = current_state("move_049")
    assert.is_true(judge.is_success(problem, good_state))
  end)

  it("requires ) for move_037", function()
    start("move_037")
    vim.cmd("normal! W")

    local _, problem, bad_state = current_state("move_037")
    assert.is_false(judge.is_success(problem, bad_state))

    start("move_037")
    vim.cmd("normal! )")

    local _, _, good_state = current_state("move_037")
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

  it("supports reverse find repeat for move_066", function()
    start("move_066")
    vim.cmd("normal! f(;,")

    local _, problem, state = current_state("move_066")
    assert.is_true(judge.is_success(problem, state))
  end)

  it("supports da\" for edit_039", function()
    start("edit_039")
    vim.cmd([[normal! da"]])

    local _, problem, state = current_state("edit_039")
    assert.is_true(judge.is_success(problem, state))
  end)

  it("requires daw for edit_040", function()
    start("edit_040")
    vim.cmd("normal! dw")

    local _, problem, bad_state = current_state("edit_040")
    assert.is_false(judge.is_success(problem, bad_state))

    start("edit_040")
    vim.cmd("normal! daw")

    local _, _, good_state = current_state("edit_040")
    assert.is_true(judge.is_success(problem, good_state))
  end)

  it("supports yyp for edit_041", function()
    start("edit_041")
    vim.cmd("normal! yyp")

    local _, problem, state = current_state("edit_041")
    assert.is_true(judge.is_success(problem, state))
  end)
end)
