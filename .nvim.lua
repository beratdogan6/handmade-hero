-- cwd'ye degil bu dosyanin konumuna gore yukle (nvim alt klasorden acilsa da calissin)
local root = vim.fs.dirname(debug.getinfo(1, "S").source:sub(2))
dofile(root .. "/misc/nvim.lua")
