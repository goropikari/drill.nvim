vim.g.mapleader = ","
vim.g.maplocalleader = ","

local root = vim.env.DRILL_ROOT
if not root or root == "" then
  root = vim.fn.getcwd()
end

vim.opt.runtimepath:prepend(root)
vim.opt.shada = ""

local snacks_rtp = vim.env.DRILL_SNACKS_RTP
if snacks_rtp and snacks_rtp ~= "" and vim.fn.isdirectory(snacks_rtp) == 1 then
  vim.opt.runtimepath:append(snacks_rtp)
end

local drill = require("drill").setup()

vim.keymap.set("n", "<leader>n", function()
  vim.schedule(function()
    drill.session.next(drill)
  end)
end, { silent = true, desc = "Next drill problem" })

vim.keymap.set("n", "<leader>p", function()
  vim.schedule(function()
    drill.show_problems()
  end)
end, { silent = true, desc = "Pick drill problem" })

vim.keymap.set("n", "<leader>r", function()
  vim.schedule(function()
    drill.session.reset(drill)
  end)
end, { silent = true, desc = "Reset drill problem" })

vim.keymap.set("n", "<leader>g", function()
  vim.schedule(function()
    drill.session.give_up(drill)
  end)
end, { silent = true, desc = "Give up drill problem" })

vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function()
    if #vim.api.nvim_list_uis() == 0 then
      return
    end
    vim.schedule(function()
      drill.show_problems()
    end)
  end,
})
