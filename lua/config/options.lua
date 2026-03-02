vim.g.mapleader = " "

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.mouse = "a"
vim.opt.clipboard = "unnamedplus"
vim.opt.termguicolors = true

-- Minimum split sizes
vim.opt.winminwidth = 10

-- Warn when terminal is too small
local MIN_W, MIN_H = 120, 30
local small_win = nil

local function check_size()
  local cols = vim.o.columns
  local lines = vim.o.lines

  if cols < MIN_W or lines < MIN_H then
    if small_win and vim.api.nvim_win_is_valid(small_win) then return end
    local msg = string.format(
      "  Terminal too small: %dx%d  (min %dx%d)  ",
      cols, lines, MIN_W, MIN_H
    )
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, { msg })
    small_win = vim.api.nvim_open_win(buf, false, {
      relative = "editor",
      width    = #msg,
      height   = 1,
      row      = 0,
      col      = math.floor((cols - #msg) / 2),
      style    = "minimal",
      border   = "none",
      zindex   = 200,
      focusable = false,
    })
    vim.api.nvim_set_option_value("winhl", "Normal:WarningMsg", { win = small_win })
  else
    if small_win and vim.api.nvim_win_is_valid(small_win) then
      vim.api.nvim_win_close(small_win, true)
      small_win = nil
    end
  end
end

vim.api.nvim_create_autocmd("VimResized", { callback = check_size })
