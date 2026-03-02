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

  local pickers = require("telescope.pickers")
  local finders = require("telescope.finders")
  local conf = require("telescope.config").values
  local previewers = require("telescope.previewers")

  local all_keymaps = {}
  for _, mode in ipairs({ "n", "i", "v", "x", "o", "t", "c" }) do
    for _, km in ipairs(vim.api.nvim_get_keymap(mode)) do
      if km.desc and km.desc ~= "" then
        table.insert(all_keymaps, {
          mode = mode,
          lhs = km.lhs,
          rhs = km.rhs or "",
          desc = km.desc,
        })
      end
    end
  end

  local previewer = previewers.new_buffer_previewer({
    title = "Description",
    define_preview = function(self, entry)
      local km = entry.value
      local lines = {
        "",
        "  Key    : " .. km.lhs,
        "  Mode   : " .. km.mode,
        "",
        "  " .. (km.desc or "No description"),
        "",
        "  Action : " .. (km.rhs ~= "" and km.rhs or "(lua function)"),
      }
      vim.api.nvim_buf_set_lines(self.state.bufnr, 0, -1, false, lines)
      vim.api.nvim_buf_add_highlight(self.state.bufnr, -1, "TelescopePreviewTitle", 4, 0, -1)
    end,
  })

  pickers.new({}, {
    prompt_title = "Keymaps",
    finder = finders.new_table({
      results = all_keymaps,
      entry_maker = function(km)
        return {
          value = km,
          display = string.format(" [%s]  %-22s  %s", km.mode, km.lhs, km.desc),
          ordinal = km.lhs .. " " .. km.desc,
        }
      end,
    }),
    sorter = conf.generic_sorter({}),
    previewer = previewer,
  }):find()
end, {
  desc = "Show keymaps with description preview",
})

vim.api.nvim_create_user_command("Credits", function()
  open_doc_overlay(credits_doc, "Credits")
end, {
  desc = "Show credits overlay",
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

vim.keymap.set("n", "<leader>hk", "<cmd>Keymaps<CR>", { desc = "Help keymaps" })
vim.keymap.set("n", "<leader>hc", "<cmd>Credits<CR>", { desc = "Help credits" })
vim.keymap.set("n", "<leader>of", "<cmd>OpenFolder<CR>", { desc = "Open folder" })
