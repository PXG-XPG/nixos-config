vim.pack.add({
  -- vim.pack uses the tag name as the version; pin the stable v1 release
  -- (v2 is still in development)
  { src = "https://github.com/saghen/blink.cmp", version = "v1.10.2" },
  { src = "https://github.com/rafamadriz/friendly-snippets", version = "main" },
})

require("blink.cmp").setup({
  -- use the Lua fuzzy matcher: no cargo / prebuilt binary needed
  fuzzy = { implementation = "lua" },
  -- super-tab: Tab accepts / selects a completion item (like VSCode)
  keymap = {
    preset = "super-tab",
    -- only use <Up>/<Down> to select, disable the built-in <C-p>/<C-n>
    ["<C-p>"] = false,
    ["<C-n>"] = false,
  },
  appearance = {
    nerd_font_variant = "mono",
  },
  sources = {
    default = { "lsp", "path", "snippets", "buffer" },
  },
  signature = { enabled = true },
  completion = {
    list = {
      -- recommended for super-tab: do not preselect an item, to avoid
      -- accidentally accepting it inside a snippet
      selection = {
        preselect = function(ctx)
          return not require("blink.cmp").snippet_active({ direction = 1 })
        end,
      },
    },
    documentation = { auto_show = true, auto_show_delay_ms = 200 },
  },
})
