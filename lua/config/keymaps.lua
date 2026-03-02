vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "Toggle the file explorer sidebar (NvimTree)" })
vim.keymap.set("n", "<leader>ff", "<cmd>Telescope find_files<CR>", { desc = "Fuzzy-find and open any file in the project" })
vim.keymap.set("n", "<leader>fg", "<cmd>Telescope live_grep<CR>", { desc = "Search text across all files in the project (live grep)" })

vim.keymap.set("n", "<leader>sv", "<cmd>vsplit<CR>", { desc = "Split the current window into two side-by-side panes (vertical)" })
vim.keymap.set("n", "<leader>sh", "<cmd>split<CR>", { desc = "Split the current window into two stacked panes (horizontal)" })
vim.keymap.set("n", "<leader>se", "<C-w>=", { desc = "Resize all open split panes to equal width and height" })
vim.keymap.set("n", "<leader>sx", "<cmd>close<CR>", { desc = "Close the currently focused split pane" })

vim.keymap.set("n", "<leader>to", "<cmd>tabnew<CR>", { desc = "Open a new empty tab page" })
vim.keymap.set("n", "<leader>tx", "<cmd>tabclose<CR>", { desc = "Close the current tab page" })
vim.keymap.set("n", "<leader>tn", "<cmd>tabn<CR>", { desc = "Switch to the next tab page" })
vim.keymap.set("n", "<leader>tp", "<cmd>tabp<CR>", { desc = "Switch to the previous tab page" })

vim.keymap.set("n", "<leader>gs", "<cmd>Git<CR>", { desc = "Open vim-fugitive Git panel (stage, commit, diff, push)" })
vim.keymap.set("n", "<leader>gc", "<cmd>Telescope git_commits<CR>", { desc = "Browse and search the full Git commit history" })
vim.keymap.set("n", "<leader>gS", "<cmd>Telescope git_status<CR>", { desc = "View files with uncommitted or staged changes" })

vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, { desc = "Jump to the previous LSP diagnostic in the file" })
vim.keymap.set("n", "]d", vim.diagnostic.goto_next, { desc = "Jump to the next LSP diagnostic in the file" })
vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float, { desc = "Show the full LSP diagnostic message for the current line" })
vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Load all LSP diagnostics into the location list" })
