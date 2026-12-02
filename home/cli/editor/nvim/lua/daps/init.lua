-- DAP entry point: installs nvim-dap / nvim-dap-ui / nvim-nio, loads the per
-- language adapter configurations and registers the shared keymaps and the
-- automatic UI toggling.
-- The per language adapters live in this directory, one file per language.

vim.pack.add({
  { src = "https://github.com/mfussenegger/nvim-dap", version = "0.10.0" },
  { src = "https://github.com/rcarriga/nvim-dap-ui", version = "v4.0.0" },
  { src = "https://github.com/nvim-neotest/nvim-nio" },
})

local dap = require("dap")
local dapui = require("dapui")

dapui.setup()

-- The UI is opened and closed automatically with the debug session
dap.listeners.before.attach.dapui_config = function()
  dapui.open()
end
dap.listeners.before.launch.dapui_config = function()
  dapui.open()
end
dap.listeners.before.event_terminated.dapui_config = function()
  dapui.close()
end
dap.listeners.before.event_exited.dapui_config = function()
  dapui.close()
end

-- Discover the language adapters in this directory automatically (excluding
-- init.lua) and load them in alphabetical order
local dir = vim.fn.stdpath("config") .. "/lua/daps"
local names = {}
for name in vim.fs.dir(dir) do
  if name:sub(-4) == ".lua" and name ~= "init.lua" then
    names[#names + 1] = (name:gsub("%.lua$", ""))
  end
end
table.sort(names)

for _, name in ipairs(names) do
  require("daps." .. name)
end

-- Keymaps
local map = function(mode, lhs, rhs, desc)
  vim.keymap.set(mode, lhs, rhs, { desc = desc })
end

map("n", "<leader>db", function()
  dap.toggle_breakpoint()
end, "Toggle breakpoint")
map("n", "<leader>dB", function()
  dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
end, "Set conditional breakpoint")
map("n", "<leader>dc", function()
  dap.continue()
end, "Continue / start")
map("n", "<leader>dC", function()
  dap.run_to_cursor()
end, "Run to cursor")
map("n", "<leader>di", function()
  dap.step_into()
end, "Step into")
map("n", "<leader>do", function()
  dap.step_over()
end, "Step over")
map("n", "<leader>dO", function()
  dap.step_out()
end, "Step out")
map("n", "<leader>dt", function()
  dap.terminate()
end, "Terminate")
map("n", "<leader>dr", function()
  dap.repl.toggle()
end, "Toggle REPL")
map("n", "<leader>dl", function()
  dap.run_last()
end, "Run last")
map({ "n", "v" }, "<leader>de", function()
  dapui.eval()
end, "Evaluate expression")
map("n", "<leader>du", function()
  dapui.toggle()
end, "Toggle DAP UI")
