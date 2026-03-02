# Keymaps Guide (Simple)

Leader key = `Space`

When you see `<leader>x`, press `Space` then `x`.

## Quick Start (Most used)

| Press | What it does |
|---|---|
| `<leader>e` | Open/close file tree |
| `<leader>ff` | Find a file by name |
| `<leader>fg` | Search text in project |
| `gd` | Go to definition |
| `K` | Show docs for symbol under cursor |
| `<leader>ca` | Show code actions |
| `[d` / `]d` | Previous / next error or warning |
| `<leader>gs` | Open Git status |

## File Navigation

| Press | Use when | Result |
|---|---|---|
| `<leader>e` | Need project file list | Toggles file explorer |
| `<leader>of` | Need to switch to another project folder | Opens fuzzy folder picker from Home directory (fast `fd` search), changes cwd, opens tree (`<C-l>` for manual path) |
| `<leader>ff` | Know file name partly | Fuzzy file finder opens |
| `<leader>fg` | Need to find text in project | Live grep search opens |

## Split Windows

| Press | Use when | Result |
|---|---|---|
| `<leader>sv` | Want side-by-side view | Vertical split |
| `<leader>sh` | Want top/bottom view | Horizontal split |
| `<leader>se` | Split sizes look uneven | Equalizes all split sizes |
| `<leader>sx` | Done with current pane | Closes current split |

## Tabs

| Press | Use when | Result |
|---|---|---|
| `<leader>to` | Need a clean workspace | Opens a new tab |
| `<leader>tx` | Tab no longer needed | Closes current tab |
| `<leader>tn` | Move forward through tabs | Next tab |
| `<leader>tp` | Move backward through tabs | Previous tab |

## LSP / IntelliSense

These work only after a language server attaches to the file.

| Press | Use when | Result |
|---|---|---|
| `gd` | Want function/variable definition | Jumps to definition |
| `gD` | Want declaration | Jumps to declaration |
| `gi` | Want implementation | Jumps to implementation |
| `gr` | Want all usages | Shows references |
| `K` | Need documentation | Hover docs popup |
| `<leader>rn` | Rename symbol everywhere | Renames safely via LSP |
| `<leader>ca` | Need quick fix/refactor | Code action menu |
| `<leader>f` | Need formatting | Formats current file |

## Errors and Warnings

| Press | Use when | Result |
|---|---|---|
| `[d` | Go to previous issue | Previous diagnostic |
| `]d` | Go to next issue | Next diagnostic |
| `<leader>d` | Need details of current issue | Floating diagnostic message |
| `<leader>q` | Want all issues list | Fills location list |

## Git (Project Level)

| Press | Use when | Result |
|---|---|---|
| `<leader>gs` | Start Git workflow | Opens Fugitive status |
| `<leader>gc` | Inspect commit history | Telescope commits list |
| `<leader>gS` | See changed files now | Telescope git status |

## Git Hunks (Line-level changes)

These work in git-tracked files.

| Press | Use when | Result |
|---|---|---|
| `]h` | Move to next changed block | Next hunk |
| `[h` | Move to previous changed block | Previous hunk |
| `<leader>gh` | Inspect exact changes | Hunk preview |
| `<leader>gr` | Undo current changed block | Reset hunk |
| `<leader>gR` | Undo all changes in file | Reset buffer |
| `<leader>gb` | See who changed current line | Git blame line |
| `<leader>gd` | Compare current file | Diff this file |
| `<leader>gD` | Compare with previous revision | Diff against `~` |

## Autocomplete (Insert mode)

| Press | Use when | Result |
|---|---|---|
| `<C-Space>` | Need suggestions manually | Opens completion menu |
| `<CR>` | Accept suggestion | Confirms selected item |
| `<Tab>` | Move to next suggestion/snippet field | Next item or snippet jump |
| `<S-Tab>` | Move back in suggestions/snippet | Previous item or snippet jump back |

## Tips

- Press `Space` and wait: `which-key` shows available leader shortcuts.
- Run `:map` to view all active mappings.
- If an LSP/Git mapping does nothing, check if LSP attached or file is git-tracked.
