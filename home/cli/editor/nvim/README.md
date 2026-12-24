# Neovim configuration

The Neovim configuration of this repository. It is managed by Home Manager
and deployed to `~/.config/nvim`.

This document describes how the configuration is put together, which keys it
binds, and the conventions that were followed while writing it. The "why"
behind a specific decision usually lives in a comment next to the code; the
interesting exceptions are listed under [Conventions](#conventions).

## Deployment

The configuration is a plain directory of Lua files. Home Manager copies it
to `~/.config/nvim` as-is:

```nix
# home/cli/editor/default.nix
home.file.".config/nvim" = {
  source = ./nvim;
  recursive = true;
};
```

Because the whole directory is copied recursively, this README is deployed
to `~/.config/nvim/README.md` as well.

The repository is the only place to edit; `~/.config/nvim` is generated. The
workflow is:

```
edit here -> commit & push -> just deploy (in /etc/nixos)
```

`just deploy` is `just sync` followed by `just build`: it pulls the
deployment clone at `/etc/nixos` and then builds the system. The push has
to happen first, otherwise the sync pulls the previous commit.

## Layout

```
init.lua              entry point: sets the leader, loads the modules below
options.lua            options (':set' equivalent)
keymaps.lua            the keybindings that are not owned by a plugin
lua/
  plugins/             one file per plugin, see below
  lsp/                 one file per language, plus the shared LSP keymaps
  daps/                one file per language, plus the shared DAP keymaps
  packmgr/             the plugin manager (list / update / revert / restart)
```

`init.lua` loads the modules in this order:

```lua
require("options")
require("keymaps")
require("plugins")
require("packmgr")
```

The order matters: `options` has to run before the plugins, because they
read the options. The ui2 module is the clearest case - `cmdheight = 0`
hides the classic command line, which is the whole point of ui2, and the
module is enabled after the option is set.

### The `lua/plugins/` directory

`lua/plugins/init.lua` discovers the files in that directory and requires
them in **alphabetical order**:

```lua
local names = {}
for name in vim.fs.dir(dir) do
  if name:sub(-4) == ".lua" and name ~= "init.lua" then
    names[#names + 1] = (name:gsub("%.lua$", ""))
  end
end
table.sort(names)
```

So a file is loaded by its name, and the load order is the alphabetical
order of the file names. If a file has to be loaded before another one,
prefix it with a number (`00-plenary.lua`).

The same pattern is used for `lua/lsp/` and `lua/daps/`: one file per
language, discovered automatically.

A plugin file does three things, in this order:

1. `vim.pack.add(...)` declares the plugin and pins its version.
2. `require("<plugin>").setup(...)` configures it.
3. The keymaps that belong to the plugin are defined here, so that they stay
   next to the plugin they belong to.

Plugins are **not** lazy-loaded. Every plugin is set up on startup, which
keeps the behaviour predictable and the startup fast enough.

## Plugins

| Plugin | Purpose |
| --- | --- |
| `saghen/blink.cmp` | Completion (the Lua fuzzy matcher, no binary needed) |
| `rafamadriz/friendly-snippets` | Snippets for blink.cmp |
| `windwp/nvim-autopairs` | Auto pair brackets and quotes |
| `nvim-treesitter/nvim-treesitter` | Syntax highlighting and parsing |
| `nvim-lualine/lualine.nvim` | Status line |
| `folke/tokyonight.nvim` | Colorscheme |
| `nvim-tree/nvim-web-devicons` | File type icons |
| `folke/which-key.nvim` | Shows the leader menu and the group names |
| `stevearc/oil.nvim` | File manager (replaces netrw) |
| `ibhagwan/fzf-lua` | Fuzzy finder (files, grep, buffers, help tags) |
| `MeanderingProgrammer/render-markdown.nvim` | Render markdown in the buffer |
| `MagicDuck/grug-far.nvim` | Search and replace |
| `lewis6991/gitsigns.nvim` | Git status in the gutter and hunk navigation |
| `gbprod/yanky.nvim` | Yank history |
| `3rd/image.nvim` | Image preview (kitty graphics protocol) |

Plus the built-in Neovim modules that are enabled explicitly:

| Module | File | Purpose |
| --- | --- | --- |
| ui2 | `lua/plugins/ui2.lua` | The experimental message / cmdline redesign |
| multicursor | `lua/plugins/multicursor.lua` | Keybindings for the 0.13 multicursor support |
| fcitx5 | `lua/plugins/fcitx5.lua` | Keeps fcitx5 in sync with the Neovim mode |
| LSP | `lua/lsp/` | nvim-lspconfig, one file per language |
| DAP | `lua/daps/` | nvim-dap, nvim-dap-ui, nvim-nio, one file per language |

## Keys

`<leader>` is the space bar, `<leader>` and `<localleader>` are the same.

The leader groups are defined in `lua/plugins/which-key.lua`, which is what
shows the menu when the leader is pressed.

### Windows and tabs

| Key | Action |
| --- | --- |
| `<C-h>` / `<C-j>` / `<C-k>` / `<C-l>` | Move to the window in that direction |
| `<C-Up>` / `<C-Down>` | Move the horizontal divider up / down |
| `<C-Left>` / `<C-Right>` | Move the vertical divider left / right |
| `<leader>w\|` | Split vertically |
| `<leader>w-` | Split horizontally |
| `<leader>wc` | Close the window |
| `<leader>wo` / `<leader>wO` | Close the other windows (force) |
| `<leader>w=` | Equalize the window sizes |
| `<leader>Tn` / `<leader>Tc` | New tab / close tab |
| `<leader>TC` | Close the other tabs |
| `<leader>T]` / `<leader>T[` | Next / previous tab |

The `<C-arrow>` keys move the *shared* divider, not the current window, so
the divider always travels in the direction of the arrow. A count resizes
further (`5<C-Right>` moves the divider by 5 cells).

### Buffers, files and tabs

| Key | Action |
| --- | --- |
| `<leader>bn` / `<leader>bp` | Next / previous buffer |
| `<leader>bl` | Last buffer |
| `<leader>bd` / `<leader>bD` | Delete the buffer (force) |
| `<leader>q` / `<leader>Q` | Quit / quit all |
| `<leader>ff` | Find files |
| `<leader>fg` | Live grep |
| `<leader>fb` | Find buffers |
| `<leader>fr` | Recent files |
| `<leader>fh` | Help tags |
| `<leader>e` | Toggle the oil file manager (floating) |
| `<leader>E` | Open the oil file manager at the working directory |

### Searching and replacing

| Key | Action |
| --- | --- |
| `<leader>sf` | Search and replace in the current file |
| `<leader>sF` | Search and replace the selection in the current file (Visual mode) |
| `<leader>sr` | Search and replace in the project |
| `<leader>sw` | Search and replace the word under the cursor |
| `/` / `n` / `N` | The usual search keys |

### Git

| Key | Action |
| --- | --- |
| `<leader>hs` | Stage hunk |
| `<leader>hr` | Reset hunk |
| `<leader>hS` / `<leader>hR` | Stage / reset the buffer |
| `<leader>hp` | Preview hunk |
| `<leader>hi` | Preview hunk inline |
| `<leader>hb` | Blame the line |
| `<leader>hd` / `<leader>hD` | Diff this / diff against the branch |
| `<leader>tb` | Toggle the line blame |

### Language server

These are buffer-local, attached when a server attaches to the buffer.

| Key | Action |
| --- | --- |
| `gd` / `gD` | Go to the definition / declaration |
| `gr` / `gi` | Go to the references / implementation |
| `K` | Hover documentation |
| `<leader>ca` | Code action |
| `<leader>lf` | Format the buffer |
| `<leader>rn` | Rename the symbol |
| `<leader>ch` | Switch between the source and the header (clangd) |

### Debugging

| Key | Action |
| --- | --- |
| `<leader>db` | Toggle a breakpoint |
| `<leader>dB` | Set a conditional breakpoint |
| `<leader>dc` | Continue / start |
| `<leader>dC` | Run to the cursor |
| `<leader>di` / `<leader>do` / `<leader>dO` | Step into / over / out |
| `<leader>dt` | Terminate |
| `<leader>dl` | Run the last configuration |
| `<leader>dr` | Toggle the REPL |
| `<leader>du` | Toggle the DAP UI |
| `<leader>de` | Evaluate an expression |

### Editing

| Key | Action |
| --- | --- |
| `<Esc>` | Clear the search highlighting |
| `<C-s>` | Save (also in Insert and Visual mode) |
| `<A-j>` / `<A-k>` | Move the line (or the selection) down / up |
| `<leader>z` | Toggle the fold |
| `<leader>W` | Wrap the selection in brackets or quotes (Visual mode) |
| `<leader>ut` | Toggle the undo tree |
| `<leader>p` | Open the yank history |
| `<leader>ic` | Toggle the image preview |
| `<leader>mt` | Toggle the markdown rendering |
| `gl` | Show the diagnostics under the cursor |
| `[d` / `]d` | Jump to the previous / next diagnostic |

### Multicursor

Neovim 0.13 has built-in multicursor support (`:help multicursor`): extra
cursors are placed in a buffer and every action is replayed at each of
them. The commands that are awkward to reach get a `<leader>v` prefix. The
`<leader>m` prefix was not free, it is already the Markdown group.

| Key | Action | Built-in |
| --- | --- | --- |
| `<leader>vz` | A cursor on every word | `zqw` |
| `<leader>vn` | A cursor on every match of the word under the cursor | `zqgn` |
| `<leader>vL` | A cursor at the start of every line, numbered | `zqj` + `g CTRL-A` |
| `<leader>vl` | A cursor on every line of the selection (Visual mode) | `v_Q` |
| `<leader>vq` | Toggle a cursor at the cursor position | `Q` |
| `<leader>vu` | Restore the multicursors of the last session | `gQ` |
| `<leader>vc` | Clear the multicursors | |
| `<leader>vs` | Toggle the follow mode | `q=` |
| `<leader>va` | Insert an ascending number at every cursor | `g CTRL-A` |

`<C-l>` clears the multicursors as well (it is the Neovim default, see
[Conventions](#conventions)).

### Plugins

The plugin manager lives in `lua/packmgr/`, the keys start with `<leader>P`
(uppercase, because `<leader>p` is the yank history).

| Key | Action |
| --- | --- |
| `<leader>Pl` | Plugin list |
| `<leader>Pu` / `<leader>PU` | Update all plugins / force the update |
| `<leader>Pd` | Uninstall a plugin |
| `<leader>PR` | Revert the last update |
| `<leader>Pr` | Restart nvim |

## Conventions

The rules that were followed while writing this configuration. They are not
enforced by anything, but breaking them usually means breaking something
else.

### The leader groups live in one place

Every `<leader>x` prefix has a group name, and all of them are listed in
`lua/plugins/which-key.lua`. A new `<leader>x` mapping needs a group entry
too, otherwise the menu shows an empty header.

The `add()` calls are queued and processed by `setup()` on `VimEnter`, so
the order of `setup()` and `add()` does not matter.

### Versions are pinned

`vim.pack.add()` pins the version of every plugin:

```lua
vim.pack.add({
  { src = "https://github.com/saghen/blink.cmp", version = "v1.10.2" },
  { src = "https://github.com/rafamadriz/friendly-snippets", version = "main" },
})
```

The pin is what keeps a `just deploy` reproducible. The resolved revisions
are written to `~/.config/nvim/nvim-pack-lock.json`, which is not part of
the repository.

### Do not hook `CmdAtom`

`CmdAtom` is the event that the multicursor implementation itself uses to
replay the actions at every cursor. An autocommand on it **stops the
cascade completely** - the multicursors are then not placed at all. This was
measured, not guessed: `zqw` placed 4 cursors with the autocommand removed
and 0 with it in place.

If a notification about the multicursors is ever wanted, it has to be
triggered by something else.

### `:normal` does not trigger the multicursor cascade

The multicursor actions are replayed through the `CmdAtom` event, and
`:normal` bypasses that. A mapping that has to work with the multicursors
has to feed the keys instead:

```lua
-- does not cascade
vim.cmd("normal! zqj")
-- cascades
vim.api.nvim_feedkeys(
  vim.api.nvim_replace_termcodes("zqj", true, false, true),
  "x",
  false
)
```

### Create the augroup once

`vim.api.nvim_create_augroup(name, { clear = true })` removes the
autocommands that are already registered in that group. Calling it again
for a second autocommand silently deletes the first one - the handler is
gone and nothing complains.

```lua
-- wrong: the ModeChanged handler is deleted by the second call
vim.api.nvim_create_autocmd("ModeChanged", {
  group = vim.api.nvim_create_augroup("fcitx5_sync", { clear = true }),
  ...
})
vim.api.nvim_create_autocmd("CmdlineEnter", {
  group = vim.api.nvim_create_augroup("fcitx5_sync", { clear = true }),
  ...
})

-- right
local augroup = vim.api.nvim_create_augroup("fcitx5_sync", { clear = true })
vim.api.nvim_create_autocmd("ModeChanged", { group = augroup, ... })
vim.api.nvim_create_autocmd("CmdlineEnter", { group = augroup, ... })
```

### Overriding a default mapping means taking over its whole job

`<C-l>` was mapped to `<C-w>l`, which overrode the Neovim default. The
default also clears the search highlighting and removes the multicursors,
and those parts were lost with the override, so they are done by hand now.

The window navigation behaviour was compared against the old mapping and
behaves the same.

### `vim._core` is an internal API

`vim._core.ui2` is internal, so it can change between releases. The ui2
module in particular: Neovim 0.13 removed several of its config keys and
made passing them a hard error, see the comment in
`lua/plugins/ui2.lua`.

### Built-in APIs are preferred over wrappers

`vim.pack`, `vim.lsp` and `vim.diagnostic` are used instead of the
third-party plugin manager wrappers. `vim.pack` is the built-in plugin
manager since Neovim 0.10 and it is enough here.

### Everything is in English

The comments, the descriptions and this document.

## Notes on the environment

Two parts of the configuration depend on the environment and are easy to
break:

- **kitty** is needed for the image preview: `image.nvim` is configured with
  `backend = "kitty"`, so the previews are drawn with the kitty graphics
  protocol. Neovim 0.13 also draws the multicursor cursors as real terminal
  cursors when the terminal supports the kitty multiple-cursors protocol,
  which kitty does; in another terminal they show up as `hl-MCursor`
  highlights instead.
- **fcitx5** is needed for the Chinese input. `lua/plugins/fcitx5.lua`
  switches the input method on every mode change, so that the navigation
  keys work in Normal and Visual mode. It needs `fcitx5-remote` in the
  `PATH`, and the input method names it uses (`keyboard-us`, `pinyin`) are
  the ones from the fcitx5 profile.
