-- Lua: lua-language-server (lspconfig name: lua_ls)
vim.lsp.config("lua_ls", {
  on_init = function(client)
    -- If the project brings its own .luarc.json(c), respect it and do not
    -- inject the Neovim specific runtime.
    if client.workspace_folders then
      local path = client.workspace_folders[1].name
      if
        path ~= vim.fn.stdpath("config")
        and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc"))
      then
        return
      end
    end

    client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
      runtime = {
        version = "LuaJIT", -- Neovim uses LuaJIT
        path = {
          "lua/?.lua",
          "lua/?/init.lua",
        },
      },
      workspace = {
        checkThirdParty = false,
        library = {
          vim.env.VIMRUNTIME, -- let lua_ls know about globals such as vim.*
          vim.api.nvim_get_runtime_file("lua/lspconfig", false)[1],
        },
      },
    })
  end,
  settings = {
    Lua = {
      -- vim is a global injected by Neovim, lua_ls does not know it by
      -- default, so declare it as read-only
      diagnostics = {
        globals = { "vim" },
      },
    },
  },
})

vim.lsp.enable({ "lua_ls" })
