vim.pack.add({ "https://github.com/folke/which-key.nvim" })

require("which-key").setup({
  preset = "helix",
  delay = 0, -- show it right away (the wait for multi key sequences is
  -- controlled by timeoutlen=300)
  icons = {
    mappings = false, -- set this to false when there is no Nerd Font, to avoid
    -- boxes instead of glyphs
  },
})

-- Human-readable group names for every <leader> prefix.
--
-- The add() calls are queued and processed by setup() on VimEnter, so the
-- order of setup() and add() does not matter here.
require("which-key").add({
  { "<leader>b", group = "Buffer" },
  { "<leader>c", group = "Code" },
  { "<leader>d", group = "Debug" },
  { "<leader>f", group = "Find" },
  { "<leader>h", group = "Hunk" },
  { "<leader>i", group = "Image" },
  { "<leader>l", group = "LSP" },
  { "<leader>m", group = "Markdown" },
  { "<leader>P", group = "Plugin" },
  { "<leader>q", desc = "Quit" },
  { "<leader>r", group = "Rename" },
  { "<leader>s", group = "Search" },
  { "<leader>t", group = "Toggle" },
  { "<leader>T", group = "Tab" },
  { "<leader>u", group = "Undo tree" },
  { "<leader>v", group = "Multicursor" },
  { "<leader>w", group = "Window" },
})
