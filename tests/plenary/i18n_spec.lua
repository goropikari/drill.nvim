local drill = require("drill")
local i18n = require("drill.i18n")
local problems = require("drill.problems")
local session = require("drill.session")

describe("drill.nvim i18n", function()
  before_each(function()
    problems.reload()
    drill.settings.language = "auto"
  end)

  it("resolves English problem text", function()
    local problem = problems.get("move_001")

    assert.are.same("Move to the next word start", i18n.problem_title(problem, { language = "en" }))
    assert.are.same("Use w to move to the start of the next word.", i18n.problem_explanation(problem, { language = "en" }))
  end)

  it("falls back to Japanese problem text", function()
    local problem = problems.get("move_001")

    assert.are.same("次の単語先頭へ", i18n.problem_title(problem, { language = "ja" }))
    assert.are.same("w は次の単語先頭へ進む基本移動で、単語単位で前へ進みたいときの基準になる。文字を1つずつ追うより、単語境界を使うほうがコードや文章を速く読める。", i18n.problem_explanation(problem, { language = "ja" }))
  end)

  it("updates session HUD text when language changes", function()
    drill.set_language("en", false)
    drill.start("move_001")

    local current = session.current()
    local hud_lines = vim.api.nvim_buf_get_lines(current.hud_bufnr, 0, 4, false)

    assert.are.same("Problem: Move to the next word start", hud_lines[1])
    assert.are.same("", hud_lines[2])
    assert.are.same("Goal:", hud_lines[3])
  end)
end)
