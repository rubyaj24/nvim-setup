return {
  { "folke/tokyonight.nvim",        lazy = false, priority = 1000,
    config = function() vim.cmd.colorscheme("tokyonight") end },
  { "catppuccin/nvim",               name = "catppuccin", lazy = true },
  { "rose-pine/neovim",              name = "rose-pine",  lazy = true },
  { "rebelot/kanagawa.nvim",         lazy = true },
  { "EdenEast/nightfox.nvim",        lazy = true },
  { "sainnhe/everforest",            lazy = true },
  { "ellisonleao/gruvbox.nvim",      lazy = true },
}
