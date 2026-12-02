-- C/C++ debug adapter: lldb-dap (provided by the lldb package in nixpkgs)
-- For learning / single file scenarios you usually compile an executable with
-- gcc -g first and then debug it from nvim.

local dap = require("dap")

dap.adapters.lldb = {
  type = "executable",
  command = "lldb-dap",
  name = "lldb",
}

local function cwd_executable()
  -- default to a.out in the current working directory (gcc's default output
  -- name)
  local default = vim.fn.getcwd() .. "/a.out"
  local path = vim.fn.input({
    prompt = "Path to executable: ",
    default = default,
    completion = "file",
  })
  return (path ~= "") and path or dap.ABORT
end

local c_configs = {
  {
    name = "Launch (lldb-dap)",
    type = "lldb",
    request = "launch",
    program = cwd_executable,
    cwd = "${workspaceFolder}",
    stopOnEntry = false,
    args = {},
  },
}

dap.configurations.c = c_configs
dap.configurations.cpp = c_configs
