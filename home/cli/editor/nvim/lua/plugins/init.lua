local dir = vim.fn.stdpath("config") .. "/lua/plugins"

local names = {}
for name in vim.fs.dir(dir) do
  if name:sub(-4) == ".lua" and name ~= "init.lua" then
    names[#names + 1] = (name:gsub("%.lua$", ""))
  end
end
table.sort(names) -- load in alphabetical order; use a numeric prefix such as
-- 00-plenary.lua when a fixed order is needed

for _, name in ipairs(names) do
  require("plugins." .. name)
end
