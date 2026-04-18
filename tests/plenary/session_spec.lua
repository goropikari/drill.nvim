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

local function input(keys)
  vim.fn.feedkeys(keys, "xt")
  local flushed = false
  vim.schedule(function()
    flushed = true
  end)
  vim.wait(1000, function()
    vim.cmd("redraw")
    return flushed
  end, 10)
end

describe("drill.nvim regressions", function()
  before_each(function()
    problems.reload()
  end)

  it("sorts ex problems after move and edit problems", function()
    local loaded = problems.load()
    local first_ex = nil
    local saw_ex = false

    for index, problem in ipairs(loaded) do
      if problem.type == "ex" then
        first_ex = first_ex or index
        saw_ex = true
      elseif saw_ex then
        assert.is_true(false, ("non-ex problem %s appeared after ex problems"):format(problem.id))
      end
    end

    assert.is_not_nil(first_ex)
    assert.are.same("ex_001", loaded[first_ex].id)
    assert.are.same("ex_021", loaded[#loaded].id)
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

  it("supports ex substitute problems", function()
    start("ex_001")
    input(":s/foo/bar/\r")

    local s, problem, state = current_state("ex_001")
    assert.is_true(judge.is_success(problem, state))
    assert.is_true(s.finished)
    assert.are.same(12, s.keystrokeCount)
  end)

  it("requires global flag for ex_002", function()
    start("ex_002")
    input(":s/foo/bar/\r")

    local _, problem, bad_state = current_state("ex_002")
    assert.is_false(judge.is_success(problem, bad_state))

    start("ex_002")
    input(":s/foo/bar/g\r")

    local _, _, good_state = current_state("ex_002")
    assert.is_true(judge.is_success(problem, good_state))
  end)

  it("requires range and global flag for ex_003", function()
    start("ex_003")
    input(":s/foo/bar/g\r")

    local _, problem, bad_state = current_state("ex_003")
    assert.is_false(judge.is_success(problem, bad_state))

    start("ex_003")
    input(":%s/foo/bar/\r")

    local _, _, no_global_state = current_state("ex_003")
    assert.is_false(judge.is_success(problem, no_global_state))

    start("ex_003")
    input(":%s/foo/bar/g\r")

    local _, _, good_state = current_state("ex_003")
    assert.is_true(judge.is_success(problem, good_state))
  end)

  it("requires reverse sort for ex_005", function()
    start("ex_005")
    input(":sort\r")

    local _, problem, bad_state = current_state("ex_005")
    assert.is_false(judge.is_success(problem, bad_state))

    start("ex_005")
    input(":sort!\r")

    local _, _, good_state = current_state("ex_005")
    assert.is_true(judge.is_success(problem, good_state))
  end)

  it("supports sorting only the selected range for ex_006", function()
    start("ex_006")
    input(":sort\r")

    local _, problem, bad_state = current_state("ex_006")
    assert.is_false(judge.is_success(problem, bad_state))

    start("ex_006")
    input("Vj:sort\r")

    local s, _, good_state = current_state("ex_006")
    assert.is_true(judge.is_success(problem, good_state))
    assert.are.same({ "V", "j", ":", ":", "'", "<", ",", "'", ">", "s", "o", "r", "t", "<CR>" }, s.keystrokes)
  end)

  it("supports :g delete for ex_007", function()
    start("ex_007")
    input(":g/^drop/d\r")

    local _, problem, state = current_state("ex_007")
    assert.is_true(judge.is_success(problem, state))
  end)

  it("treats :g/drop/d as the optimal answer for ex_007", function()
    start("ex_007")
    input(":g/drop/d\r")

    local s, problem, state = current_state("ex_007")
    assert.is_true(judge.is_success(problem, state))
    assert.are.same(":g/drop/d<CR>", problem.solution)
    assert.are.same(10, problem.optimalKeystrokes)
    assert.are.same(10, s.keystrokeCount)
    assert.are.same("S", judge.compute_rank(problem, s.keystrokeCount, true))
  end)

  it("prefers a shorter inverse match for ex_008", function()
    start("ex_008")
    input(":v/^k/d\r")

    local s, problem, good_state = current_state("ex_008")
    assert.is_true(judge.is_success(problem, good_state))
    assert.are.same(8, s.keystrokeCount)

    start("ex_008")
    input(":g/^[^k]/d\r")

    local longer_session, _, longer_state = current_state("ex_008")
    assert.is_true(judge.is_success(problem, longer_state))
    assert.are.same(11, longer_session.keystrokeCount)
  end)

  it("supports partial matches for ex_009", function()
    start("ex_009")
    input(":g/drop/d\r")

    local s, problem, state = current_state("ex_009")
    assert.is_true(judge.is_success(problem, state))
    assert.are.same(10, s.keystrokeCount)
    assert.are.same("S", judge.compute_rank(problem, s.keystrokeCount, true))
  end)

  it("requires word boundaries for ex_010", function()
    start("ex_010")
    input(":g/drop/d\r")

    local _, problem, bad_state = current_state("ex_010")
    assert.is_false(judge.is_success(problem, bad_state))

    start("ex_010")
    input(":g/\\<drop\\>/d\r")

    local s, _, good_state = current_state("ex_010")
    assert.is_true(judge.is_success(problem, good_state))
    assert.are.same(14, s.keystrokeCount)
    assert.are.same("S", judge.compute_rank(problem, s.keystrokeCount, true))
  end)

  it("supports :normal for ex_012", function()
    start("ex_012")
    input(":%normal A;\r")

    local s, problem, state = current_state("ex_012")
    assert.is_true(judge.is_success(problem, state))
    assert.are.same(12, s.keystrokeCount)
    assert.are.same({ ":", "%", "n", "o", "r", "m", "a", "l", " ", "A", ";", "<CR>" }, s.keystrokes)
  end)

  it("supports :move for ex_014", function()
    start("ex_014")
    input(":move 0\r")

    local _, problem, state = current_state("ex_014")
    assert.is_true(judge.is_success(problem, state))
  end)

  it("supports :copy for ex_015", function()
    start("ex_015")
    input(":t$\r")

    local _, problem, state = current_state("ex_015")
    assert.is_true(judge.is_success(problem, state))
  end)

  it("supports :join for ex_016", function()
    start("ex_016")
    input(":2,3join\r")

    local _, problem, state = current_state("ex_016")
    assert.is_true(judge.is_success(problem, state))
  end)

  it("supports :put with an expression register for ex_017", function()
    start("ex_017")
    input(":put ='beta'\r")

    local _, problem, state = current_state("ex_017")
    assert.is_true(judge.is_success(problem, state))
  end)

  it("supports :read command output for ex_018", function()
    start("ex_018")
    input(":read !printf 'beta\\n'\r")

    local _, problem, state = current_state("ex_018")
    assert.is_true(judge.is_success(problem, state))
  end)

  it("requires the global flag for ex_019", function()
    start("ex_019")
    input(":s/,/;/\r")

    local _, problem, bad_state = current_state("ex_019")
    assert.is_false(judge.is_success(problem, bad_state))

    start("ex_019")
    input(":s/,/;/g\r")

    local _, _, good_state = current_state("ex_019")
    assert.is_true(judge.is_success(problem, good_state))
  end)

  it("supports :%!sort for ex_020", function()
    start("ex_020")
    input(":%!sort\r")

    local _, problem, state = current_state("ex_020")
    assert.is_true(judge.is_success(problem, state))
  end)

  it("supports :%!tr for ex_021", function()
    start("ex_021")
    input(":%!tr '[:lower:]' '[:upper:]'\r")

    local _, problem, state = current_state("ex_021")
    assert.is_true(judge.is_success(problem, state))
  end)

end)
