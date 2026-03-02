return {
  {
    "goolord/alpha-nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      local alpha = require("alpha")
      local dashboard = require("alpha.themes.dashboard")
      local open_tree_after_logo = false

      local logo = {
        "██████╗ ██╗   ██╗██████╗ ██╗   ██╗███╗   ██╗███████╗ ██████╗ ",
        "██╔══██╗██║   ██║██╔══██╗╚██╗ ██╔╝████╗  ██║██╔════╝██╔═══██╗",
        "██████╔╝██║   ██║██████╔╝ ╚████╔╝ ██╔██╗ ██║█████╗  ██║   ██║",
        "██╔══██╗██║   ██║██╔══██╗  ╚██╔╝  ██║╚██╗██║██╔══╝  ██║   ██║",
        "██║  ██║╚██████╔╝██████╔╝   ██║   ██║ ╚████║███████╗╚██████╔╝",
        "╚═╝  ╚═╝ ╚═════╝ ╚═════╝    ╚═╝   ╚═╝  ╚═══╝╚══════╝ ╚═════╝ ",
      }

      local spinner = { "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" }
      local frames = {}

      local logo_char_lengths = {}
      local max_chars = 0
      for i, line in ipairs(logo) do
        local length = vim.fn.strchars(line)
        logo_char_lengths[i] = length
        if length > max_chars then
          max_chars = length
        end
      end

      for step = 1, max_chars do
        local frame = { "" }

        for i, line in ipairs(logo) do
          local visible = math.min(step, logo_char_lengths[i])
          local typed = vim.fn.strcharpart(line, 0, visible)
          local padding = string.rep(" ", logo_char_lengths[i] - visible)
          table.insert(frame, typed .. padding)
        end

        table.insert(frame, "")
        local icon = spinner[((step - 1) % #spinner) + 1]
        table.insert(frame, "                          " .. icon .. " loading packages " .. icon)
        table.insert(frames, frame)
      end

      local final_frame = { "" }
      vim.list_extend(final_frame, logo)
      table.insert(final_frame, "")
      table.insert(final_frame, "                          ✓ done")

      dashboard.section.header.val = frames[1]

      dashboard.section.buttons.val = {
        dashboard.button("f", "  Find file", "<cmd>Telescope find_files<CR>"),
        dashboard.button("g", "  Live grep", "<cmd>Telescope live_grep<CR>"),
        dashboard.button("o", "  Open folder", "<cmd>OpenFolder<CR>"),
        dashboard.button("c", "  Credits", "<cmd>Credits<CR>"),
        dashboard.button("e", "  New file", "<cmd>ene<CR>"),
        dashboard.button("q", "  Quit", "<cmd>qa<CR>"),
      }

      dashboard.section.footer.val = "made with ♥ by rubyaj24"
      alpha.setup(dashboard.config)

      local function start_logo_animation(alpha_buf)
        local current = 1
        local timer = vim.uv.new_timer()

        local function stop_animation()
          if timer and not timer:is_closing() then
            timer:stop()
            timer:close()
          end
        end

        timer:start(0, 35, vim.schedule_wrap(function()
          if not vim.api.nvim_buf_is_valid(alpha_buf) or vim.bo[alpha_buf].filetype ~= "alpha" then
            stop_animation()
            return
          end

          if current > #frames then
            dashboard.section.header.val = final_frame
            pcall(alpha.redraw)
            stop_animation()
            return
          end

          dashboard.section.header.val = frames[current]
          pcall(alpha.redraw)
          current = current + 1
        end))

        vim.api.nvim_create_autocmd({ "BufLeave", "BufWipeout" }, {
          buffer = alpha_buf,
          callback = stop_animation,
          once = true,
        })
      end

      vim.api.nvim_create_autocmd("FileType", {
        pattern = "alpha",
        callback = function(event)
          pcall(vim.api.nvim_buf_set_name, event.buf, "welcome")
          start_logo_animation(event.buf)

          if open_tree_after_logo then
            open_tree_after_logo = false

            vim.defer_fn(function()
              if not vim.api.nvim_buf_is_valid(event.buf) or vim.bo[event.buf].filetype ~= "alpha" then
                return
              end

              pcall(vim.cmd, "NvimTreeOpen")
              pcall(vim.cmd, "NvimTreeFocus")
              pcall(vim.api.nvim_buf_delete, event.buf, { force = true })
            end, 2000)
          end
        end,
      })

      vim.api.nvim_create_autocmd("VimEnter", {
        callback = function()
          local args = vim.fn.argv()
          if #args ~= 1 then
            return
          end

          local arg = args[1]
          if arg == "." or vim.fn.isdirectory(vim.fn.fnamemodify(arg, ":p")) == 1 then
            open_tree_after_logo = true
            vim.schedule(function()
              pcall(vim.cmd, "NvimTreeClose")
              pcall(vim.cmd, "Alpha")
            end)
          end
        end,
      })
    end,
  },
}
