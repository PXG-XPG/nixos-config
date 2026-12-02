vim.pack.add({ "https://github.com/nvim-treesitter/nvim-treesitter" })

require("nvim-treesitter").setup({})

-- Install the parsers (asynchronous; a no-op if they are already installed)
require("nvim-treesitter").install({
  "lua",
  "c",
  "nix",
  "markdown",
  "markdown_inline",
  "query",
  "vim",
  "vimdoc",
  "bash",
  "json",
  "yaml",
  "toml",
})

-- Enable the treesitter features for the languages whose parser is
-- installed: highlighting, folding, indenting
-- Note: on the main branch they have to be enabled manually; here folding and
-- indenting are enabled depending on what the language supports (whether the
-- query exists)
vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    local lang = vim.treesitter.language.get_lang(args.match) or args.match
    if not vim.treesitter.language.add(lang) then
      return
    end

    -- highlighting
    vim.treesitter.start(args.buf)

    -- folding (only when the language provides a folds query) - foldexpr is a
    -- window option
    if vim.treesitter.query.get(lang, "folds") then
      vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
      vim.wo.foldmethod = "expr"
    end

    -- indenting (only when the language provides an indents query) -
    -- indentexpr is a buffer option
    if vim.treesitter.query.get(lang, "indents") then
      vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})
