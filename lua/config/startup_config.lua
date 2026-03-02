-- ┌─────────────────────────────────────────────────────────┐
-- │           Startup Screen Customization                  │
-- │   Edit this file to change your welcome screen          │
-- └─────────────────────────────────────────────────────────┘

local M = {}

-- ── Logo ──────────────────────────────────────────────────────────────
-- Replace lines below with any ASCII art. Use https://patorjk.com/software/taag
-- or set to {} for no logo.
M.logo = {
  "██████╗ ██╗   ██╗██████╗ ██╗   ██╗███╗   ██╗███████╗ ██████╗ ",
  "██╔══██╗██║   ██║██╔══██╗╚██╗ ██╔╝████╗  ██║██╔════╝██╔═══██╗",
  "██████╔╝██║   ██║██████╔╝ ╚████╔╝ ██╔██╗ ██║█████╗  ██║   ██║",
  "██╔══██╗██║   ██║██╔══██╗  ╚██╔╝  ██║╚██╗██║██╔══╝  ██║   ██║",
  "██║  ██║╚██████╔╝██████╔╝   ██║   ██║ ╚████║███████╗╚██████╔╝",
  "╚═╝  ╚═╝ ╚═════╝ ╚═════╝    ╚═╝   ╚═╝  ╚═══╝╚══════╝ ╚═════╝ ",
}

-- ── Footer text ───────────────────────────────────────────────────────
M.footer = "made with ♥ by rubyaj24"

-- ── Animation ─────────────────────────────────────────────────────────
-- Speed in milliseconds per frame (lower = faster, default 35)
M.animation_speed_ms = 35

-- Text shown below logo while animating. Set to "" to hide.
M.loading_text  = "loading packages"

-- Text shown when animation finishes
M.done_text     = "✓ done"

-- ── Buttons ───────────────────────────────────────────────────────────
-- Each entry: { key, label, command }
-- Remove or reorder lines to customise the menu.
M.buttons = {
  { "f", "  Find file",    "<cmd>Telescope find_files<CR>" },
  { "g", "  Live grep",    "<cmd>Telescope live_grep<CR>"  },
  { "r", "  Recent files", "<cmd>Telescope oldfiles<CR>"   },
  { "o", "  Open folder",  "<cmd>OpenFolder<CR>"           },
  { "c", "  Credits",      "<cmd>Credits<CR>"              },
  { "e", "  New file",     "<cmd>ene<CR>"                  },
  { "q", "  Quit",         "<cmd>qa<CR>"                   },
}

-- ── Recent files ───────────────────────────────────────────────────────
-- How many recent files to list below buttons (0 to disable)
M.recent_files_count = 0

-- ── Auto-open NvimTree on directory launch ────────────────────────────
-- Delay in ms before switching from logo to file tree when `nvim .` is used
M.dir_open_delay_ms = 2000

return M
