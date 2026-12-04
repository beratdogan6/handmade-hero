local group = vim.api.nvim_create_augroup("HandmadeHeader", {
	clear = true,
})

local function insert_header(buf)
	local filename = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ":t")
	local date = os.date("%Y-%m-%d")

	vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
		"/* ==========================================================",
		"   $File: " .. filename .. " $",
		"   $Date: " .. date .. " $",
		"   $Revision: $",
		"   $Creator: mango $",
		"   $Notice: (C) Copyright (c) 2026 by Mango Software, Inc. All Rights Reserved. $",
		"   ========================================================== */",
		"",
	})
end

local patterns = { "*.cpp", "*.h" }

-- Files that don't exist on disk yet, e.g. :e new_file.cpp
vim.api.nvim_create_autocmd("BufNewFile", {
	group = group,
	pattern = patterns,
	callback = function(args)
		insert_header(args.buf)
	end,
})

-- File explorers (e.g. snacks explorer 'a') create an empty file on disk first,
-- so BufNewFile never fires: also add the header when an empty file is opened.
vim.api.nvim_create_autocmd("BufReadPost", {
	group = group,
	pattern = patterns,
	callback = function(args)
		local lines = vim.api.nvim_buf_get_lines(args.buf, 0, -1, false)
		if #lines == 1 and lines[1] == "" then
			insert_header(args.buf)
		end
	end,
})

-- ==========================================================
-- Build / Run keymaps
--   <leader>hb  run code\build.bat, errors go to the quickfix list
--   <leader>hr  run build\win32_handmade.exe
-- ==========================================================

-- Project root: this file lives in misc\, so go one folder up
local root = vim.fs.dirname(vim.fs.dirname(vim.fs.normalize(debug.getinfo(1, "S").source:sub(2))))
local build_bat = root .. "/code/build.bat"
local exe = root .. "/build/win32_handmade.exe"

-- cl diagnostic format:  C:\...\win32_handmade.cpp(18): error C2065: 'x': undeclared identifier
local msvc_efm = table.concat({
	"%f(%l\\,%c): %t%*[^ ] %m",
	"%f(%l): %t%*[^ ] %m",
}, ",")

local function handmade_build()
	-- Unsaved buffers mean the old version on disk gets built: only warn, never save automatically
	local unsaved = vim.tbl_filter(function(b)
		return b.listed == 1 and b.name ~= ""
	end, vim.fn.getbufinfo({ bufmodified = 1 }))
	if #unsaved > 0 then
		vim.notify("Unsaved changes: building the version on disk", vim.log.levels.WARN)
	end

	-- gsub returns two values; the parentheses keep only the first
	local bat = (build_bat:gsub("/", "\\"))
	local lines = vim.fn.systemlist({ "cmd", "/c", bat })
	vim.fn.setqflist({}, " ", { title = "handmade build", lines = lines, efm = msvc_efm })

	local errors, warnings = 0, 0
	for _, item in ipairs(vim.fn.getqflist()) do
		if item.valid == 1 and item.type == "e" then
			errors = errors + 1
		elseif item.valid == 1 and item.type == "w" then
			warnings = warnings + 1
		end
	end
	-- Linker errors (LNK...) have no file/line, so catch them from the raw text
	for _, line in ipairs(lines) do
		if line:match(" error LNK%d+") or line:match("fatal error") then
			errors = errors + 1
		end
	end

	if errors > 0 then
		vim.notify(("Build FAILED: %d error(s), %d warning(s)"):format(errors, warnings), vim.log.levels.ERROR)
		vim.cmd("botright copen")
	elseif warnings > 0 then
		vim.notify(("Build OK: %d warning(s)"):format(warnings), vim.log.levels.WARN)
		vim.cmd("botright copen")
	else
		vim.notify("Build OK", vim.log.levels.INFO)
		vim.cmd("cclose")
	end
end

local function handmade_run()
	if vim.fn.filereadable(exe) == 0 then
		vim.notify("Build first (<leader>hb): " .. exe .. " not found", vim.log.levels.WARN)
		return
	end
	vim.fn.jobstart({ exe }, { cwd = vim.fs.dirname(exe), detach = true })
end

vim.keymap.set("n", "<leader>hb", handmade_build, { desc = "Handmade: Build (build.bat)" })
vim.keymap.set("n", "<leader>hr", handmade_run, { desc = "Handmade: Run exe" })

-- Name the <leader>h group in which-key (silently skipped if which-key is missing)
pcall(function()
	require("which-key").add({ { "<leader>h", group = "handmade" } })
end)
