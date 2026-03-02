return {
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      local clock = function()
        return "  " .. os.date("%a %d %b  %I:%M %p")
      end

      require("lualine").setup({
        options = {
          theme = "tokyonight",
          section_separators = { left = "", right = "" },
          component_separators = { left = "", right = "" },
          globalstatus = true,
        },
        sections = {
          lualine_a = { "mode" },
          lualine_b = { "branch", "diff", "diagnostics" },
          lualine_c = { "filename" },
          lualine_x = { "encoding", "fileformat", "filetype" },
          lualine_y = { "progress" },
          lualine_z = { clock },
        },
      })

      -- refresh every minute so clock stays current
      vim.uv.new_timer():start(0, 60000, vim.schedule_wrap(function()
        if package.loaded["lualine"] then
          require("lualine").refresh()
        end
      end))
    end,
  },
}
