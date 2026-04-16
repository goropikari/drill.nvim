vim.g.mapleader = ","
vim.g.maplocalleader = ","

local root = vim.fn.getcwd()

vim.opt.runtimepath:prepend(root)
vim.opt.runtimepath:append(root .. "/deps/plenary.nvim")
vim.opt.shada = ""

require("drill").setup()
