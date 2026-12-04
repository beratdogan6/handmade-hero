-- Load relative to this file, not the cwd (works even if nvim is opened from a subfolder)
local root = vim.fs.dirname(debug.getinfo(1, "S").source:sub(2))
dofile(root .. "/misc/nvim.lua")
