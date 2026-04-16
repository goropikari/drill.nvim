if vim.g.loaded_drill then
  return
end

vim.g.loaded_drill = 1

require("drill").setup()
