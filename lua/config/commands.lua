local keymaps_doc = vim.fn.stdpath("config") .. "/KEYMAPS.md"
local credits_doc = vim.fn.stdpath("config") .. "/CREDITS.md"

local function switch_to_folder(path)
  local target = vim.fn.fnamemodify(path, ":p")
  if vim.fn.isdirectory(target) ~= 1 then
    vim.notify("Not a valid folder: " .. path, vim.log.levels.WARN)
    return
  end

  vim.cmd("cd " .. vim.fn.fnameescape(target))

  -- close alpha dashboard if open
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].filetype == "alpha" then
      pcall(vim.api.nvim_buf_delete, buf, { force = true })
    end
  end

  pcall(vim.cmd, "NvimTreeOpen")
  pcall(vim.cmd, "NvimTreeFocus")
end

local function open_folder_manual_input()
  vim.ui.input({ prompt = "Folder path: ", default = vim.fn.getcwd(), completion = "dir" }, function(input)
    if not input or input == "" then
      return
    end

    switch_to_folder(input)
  end)
end

local function open_doc_overlay(file_path, title)
  if vim.fn.filereadable(file_path) == 0 then
    vim.notify(title .. " document not found at " .. file_path, vim.log.levels.WARN)
    return
  end

  local lines = vim.fn.readfile(file_path)
  local ui = vim.api.nvim_list_uis()[1]
  local width = math.floor(ui.width * 0.8)
  local height = math.floor(ui.height * 0.8)
  local row = math.floor((ui.height - height) / 2)
  local col = math.floor((ui.width - width) / 2)

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  vim.bo[buf].modifiable = false
  vim.bo[buf].filetype = "markdown"

  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    style = "minimal",
    border = "rounded",
    title = " " .. title .. " ",
    title_pos = "center",
  })

  vim.wo[win].wrap = false
  vim.wo[win].cursorline = true

  local function close_overlay()
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
  end

  vim.keymap.set("n", "q", close_overlay, { buffer = buf, silent = true, desc = "Close overlay" })
  vim.keymap.set("n", "<Esc>", close_overlay, { buffer = buf, silent = true, desc = "Close overlay" })
end

vim.api.nvim_create_user_command("Keymaps", function()
  local ok_telescope, _ = pcall(require, "telescope")
  if not ok_telescope then
    open_doc_overlay(keymaps_doc, "Keymaps")
    return
  end

  local pickers    = require("telescope.pickers")
  local finders    = require("telescope.finders")
  local conf       = require("telescope.config").values
  local previewers = require("telescope.previewers")

  -- full mode names
  local mode_names = {
    n = "Normal", i = "Insert", v = "Visual", x = "Visual (block)",
    o = "Operator-pending", t = "Terminal", c = "Command",
  }

  -- derive a human-readable category from the key
  local function get_category(lhs)
    if lhs:match("^<leader>e")  then return "Explorer"
    elseif lhs:match("^<leader>f") then return "Find / Telescope"
    elseif lhs:match("^<leader>s") then return "Splits"
    elseif lhs:match("^<leader>t") then return "Tabs"
    elseif lhs:match("^<leader>g") then return "Git"
    elseif lhs:match("^%[d") or lhs:match("^%]d") then return "Diagnostics"
    elseif lhs:match("^<leader>d") or lhs:match("^<leader>q") then return "Diagnostics"
    elseif lhs:match("^<leader>h") then return "Help"
    elseif lhs:match("^<leader>l") then return "LSP"
    elseif lhs:match("^<leader>o") then return "Open"
    elseif lhs:match("^<leader>gg") then return "Git"
    else return "General" end
  end

  -- wrap a string to lines of max `width` characters
  local function wrap(text, width)
    local lines = {}
    local line = ""
    for word in text:gmatch("%S+") do
      if #line + #word + 1 > width then
        if line ~= "" then table.insert(lines, line) end
        line = word
      else
        line = line == "" and word or (line .. " " .. word)
      end
    end
    if line ~= "" then table.insert(lines, line) end
    return lines
  end

  local all_keymaps = {}
  for _, mode in ipairs({ "n", "i", "v", "x", "o", "t", "c" }) do
    for _, km in ipairs(vim.api.nvim_get_keymap(mode)) do
      if km.desc and km.desc ~= "" then
        table.insert(all_keymaps, {
          mode     = mode,
          lhs      = km.lhs,
          rhs      = km.rhs or "",
          desc     = km.desc,
          category = get_category(km.lhs),
        })
      end
    end
  end

  local previewer = previewers.new_buffer_previewer({
    title = "Details",
    define_preview = function(self, entry)
      local km     = entry.value
      local buf    = self.state.bufnr
      local width  = vim.api.nvim_win_get_width(self.state.winid) - 6

      local desc_lines = wrap(km.desc or "No description", width)

      local lines = {
        "",
        "  Key       :  " .. km.lhs,
        "  Mode      :  " .. (mode_names[km.mode] or km.mode),
        "  Category  :  " .. km.category,
        "",
        "  What it does",
        "  " .. string.rep("─", math.max(width - 2, 10)),
      }
      for _, dl in ipairs(desc_lines) do
        table.insert(lines, "    " .. dl)
      end
      table.insert(lines, "")
      table.insert(lines, "  Action")
      table.insert(lines, "  " .. string.rep("─", math.max(width - 2, 10)))
      local action = km.rhs ~= "" and km.rhs or "(Lua function)"
      table.insert(lines, "    " .. action)
      table.insert(lines, "")

      vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)

      -- highlights
      local function hl(ln, group) vim.api.nvim_buf_add_highlight(buf, -1, group, ln, 0, -1) end
      hl(1, "Keyword")   -- Key
      hl(2, "Keyword")   -- Mode
      hl(3, "Keyword")   -- Category
      hl(5, "Title")     -- "What it does"
      hl(6, "Comment")   -- separator
      for i = 7, 7 + #desc_lines - 1 do hl(i, "String") end
      hl(7 + #desc_lines + 1, "Title")   -- "Action"
      hl(7 + #desc_lines + 2, "Comment") -- separator
      hl(7 + #desc_lines + 3, "Number")  -- action value
    end,
  })

  pickers.new({}, {
    prompt_title = "Keymaps",
    finder = finders.new_table({
      results = all_keymaps,
      entry_maker = function(km)
        return {
          value   = km,
          display = string.format(" [%s]  %-24s  %s", km.mode, km.lhs, km.desc),
          ordinal = km.lhs .. " " .. km.desc .. " " .. km.category,
        }
      end,
    }),
    sorter    = conf.generic_sorter({}),
    previewer = previewer,
  }):find()
end, {
  desc = "Show keymaps with detailed description preview",
})

vim.api.nvim_create_user_command("Credits", function()
  if vim.fn.filereadable(credits_doc) == 0 then
    vim.notify("Credits file not found", vim.log.levels.WARN)
    return
  end

  local raw = vim.fn.readfile(credits_doc)
  local ui  = vim.api.nvim_list_uis()[1]

  -- dimensions
  local W    = math.min(70, ui.width - 4)
  local H    = math.min(28, ui.height - 4)
  local row  = math.floor((ui.height - H) / 2)
  local col  = math.floor((ui.width  - W) / 2)

  -- ── content buffer ───────────────────────────────────────────────────
  local cbuf = vim.api.nvim_create_buf(false, true)
  local content = { "" }
  local hl_regions = {}   -- { line, col_start, col_end, hl_group }

  for _, line in ipairs(raw) do
    if line:match("^# ") then
      -- h1 → centered title-like line
      local t = line:sub(3)
      local pad = math.floor((W - 2 - #t) / 2)
      local padded = string.rep(" ", pad) .. t
      table.insert(hl_regions, { #content, 0, -1, "Title" })
      table.insert(content, padded)
      table.insert(content, "")
    elseif line:match("^## ") then
      local t = "  " .. line:sub(4)
      table.insert(hl_regions, { #content, 0, -1, "Keyword" })
      table.insert(content, t)
      table.insert(hl_regions, { #content, 0, -1, "Comment" })
      table.insert(content, "  " .. string.rep("─", W - 6))
      table.insert(content, "")
    elseif line:match("^%- ") then
      table.insert(hl_regions, { #content, 2, 3, "Special" })
      table.insert(content, "  • " .. line:sub(3))
    elseif line == "" then
      table.insert(content, "")
    else
      table.insert(content, "  " .. line)
    end
  end
  table.insert(content, "")

  vim.api.nvim_buf_set_lines(cbuf, 0, -1, false, content)
  vim.bo[cbuf].modifiable = false
  vim.bo[cbuf].bufhidden  = "wipe"
  vim.bo[cbuf].buftype    = "nofile"

  for _, r in ipairs(hl_regions) do
    pcall(vim.api.nvim_buf_add_highlight, cbuf, -1, r[4], r[1], r[2], r[3])
  end

  -- ── footer buffer ─────────────────────────────────────────────────────
  local fbuf = vim.api.nvim_create_buf(false, true)
  local hint = "  [q / Esc] close   [j/k] scroll   [g/G] top/bottom  "
  vim.api.nvim_buf_set_lines(fbuf, 0, -1, false, { hint })
  vim.bo[fbuf].modifiable = false
  vim.bo[fbuf].bufhidden  = "wipe"
  vim.bo[fbuf].buftype    = "nofile"

  -- ── windows ───────────────────────────────────────────────────────────
  local cwin = vim.api.nvim_open_win(cbuf, true, {
    relative   = "editor",
    width      = W,
    height     = H - 2,
    row        = row,
    col        = col,
    style      = "minimal",
    border     = { "╭","─","╮","│","┤","─","├","│" },
    title      = "  Credits  ",
    title_pos  = "center",
  })
  vim.wo[cwin].cursorline  = true
  vim.wo[cwin].scrolloff   = 3
  vim.wo[cwin].wrap        = false
  vim.api.nvim_set_option_value("winhl", "Normal:Normal,CursorLine:Visual,FloatBorder:FloatBorder", { win = cwin })

  local fwin = vim.api.nvim_open_win(fbuf, false, {
    relative   = "editor",
    width      = W,
    height     = 1,
    row        = row + H - 1,
    col        = col,
    style      = "minimal",
    border     = { "├","─","┤","│","╯","─","╰","│" },
    focusable  = false,
    zindex     = 50,
  })
  vim.api.nvim_set_option_value("winhl", "Normal:Comment,FloatBorder:FloatBorder", { win = fwin })

  local function close()
    if vim.api.nvim_win_is_valid(cwin) then vim.api.nvim_win_close(cwin, true) end
    if vim.api.nvim_win_is_valid(fwin) then vim.api.nvim_win_close(fwin, true) end
  end

  vim.keymap.set("n", "q",   close, { buffer = cbuf, silent = true, nowait = true })
  vim.keymap.set("n", "<Esc>", close, { buffer = cbuf, silent = true, nowait = true })
end, {
  desc = "Show credits in lazygit-style popup",
})

vim.api.nvim_create_user_command("OpenFolder", function()
  local ok_telescope, _ = pcall(require, "telescope")
  if not ok_telescope then
    open_folder_manual_input()
    return
  end

  local pickers = require("telescope.pickers")
  local finders = require("telescope.finders")
  local conf = require("telescope.config").values
  local actions = require("telescope.actions")
  local action_state = require("telescope.actions.state")

  local search_root = vim.loop.os_homedir() or vim.fn.expand("~")
  local fd_bin = nil
  if vim.fn.executable("fd") == 1 then
    fd_bin = "fd"
  elseif vim.fn.executable("fdfind") == 1 then
    fd_bin = "fdfind"
  end

  if fd_bin then
    local fd_command = {
      fd_bin,
      "--type",
      "directory",
      "--hidden",
      "--follow",
      "--absolute-path",
      "--exclude",
      ".git",
      ".",
      search_root,
    }

    pickers
      .new({}, {
        prompt_title = "Open Folder (Home)",
        finder = finders.new_oneshot_job(fd_command, {}),
        sorter = conf.generic_sorter({}),
        previewer = false,
        attach_mappings = function(prompt_bufnr, map)
          actions.select_default:replace(function()
            local selection = action_state.get_selected_entry()
            actions.close(prompt_bufnr)

            if not selection then
              return
            end

            local selected_path = selection.value or selection[1]
            if selected_path and selected_path ~= "" then
              switch_to_folder(selected_path)
            end
          end)

          map("i", "<C-l>", function()
            actions.close(prompt_bufnr)
            open_folder_manual_input()
          end)

          return true
        end,
      })
      :find()

    return
  end

  local ok_scandir, scandir = pcall(require, "plenary.scandir")
  if not ok_scandir then
    open_folder_manual_input()
    return
  end

  local directories = scandir.scan_dir(search_root, {
    hidden = false,
    add_dirs = true,
    only_dirs = true,
    respect_gitignore = true,
    depth = 4,
  })

  table.insert(directories, 1, search_root)

  if #directories == 0 then
    open_folder_manual_input()
    return
  end

  pickers
    .new({}, {
      prompt_title = "Open Folder (Home)",
      finder = finders.new_table({ results = directories }),
      sorter = conf.generic_sorter({}),
      previewer = false,
      attach_mappings = function(prompt_bufnr, map)
        actions.select_default:replace(function()
          local selection = action_state.get_selected_entry()
          actions.close(prompt_bufnr)

          if not selection then
            return
          end

          local selected_path = selection.value or selection[1]
          if selected_path and selected_path ~= "" then
            switch_to_folder(selected_path)
          end
        end)

        map("i", "<C-l>", function()
          actions.close(prompt_bufnr)
          open_folder_manual_input()
        end)

        return true
      end,
    })
    :find()
end, {
  desc = "Open folder with fuzzy search and switch working directory",
})

vim.keymap.set("n", "<leader>hk", "<cmd>Keymaps<CR>", { desc = "Open Keymaps browser with full descriptions" })
vim.keymap.set("n", "<leader>hc", "<cmd>Credits<CR>", { desc = "Show credits and acknowledgements popup" })
vim.keymap.set("n", "<leader>of", "<cmd>OpenFolder<CR>", { desc = "Fuzzy-search and open a folder as project root" })
vim.keymap.set("n", "<leader>ft", function()
  require("telescope.builtin").colorscheme({ enable_preview = true })
end, { desc = "Pick and preview a colour theme with live preview" })
