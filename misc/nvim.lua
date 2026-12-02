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

-- :e yeni_dosya.cpp gibi diskte henuz olmayan dosyalar
vim.api.nvim_create_autocmd("BufNewFile", {
	group = group,
	pattern = patterns,
	callback = function(args)
		insert_header(args.buf)
	end,
})

-- Dosya gezgini (snacks explorer 'a') dosyayi once diskte bos olarak olusturur,
-- bu yuzden BufNewFile tetiklenmez: bos dosya acilinca da header ekle.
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
-- Build / Run kisayollari
--   <leader>hb  code\build.bat'i calistir, hatalar quickfix listesine
--   <leader>hr  build\win32_handmade.exe'yi calistir
-- ==========================================================

-- Proje koku: bu dosya misc\ icinde, bir ust klasor
local root = vim.fs.dirname(vim.fs.dirname(vim.fs.normalize(debug.getinfo(1, "S").source:sub(2))))
local build_bat = root .. "/code/build.bat"
local exe = root .. "/build/win32_handmade.exe"

-- cl hata formati:  C:\...\win32_handmade.cpp(18): error C2065: 'x': undeclared identifier
local msvc_efm = table.concat({
	"%f(%l\\,%c): %t%*[^ ] %m",
	"%f(%l): %t%*[^ ] %m",
}, ",")

local function handmade_build()
	-- Kaydetmeden derlersen diskteki eski hali derlenir: sadece uyar, kendiliginden kaydetme
	local unsaved = vim.tbl_filter(function(b)
		return b.listed == 1 and b.name ~= ""
	end, vim.fn.getbufinfo({ bufmodified = 1 }))
	if #unsaved > 0 then
		vim.notify("Kaydedilmemis degisiklik var, diskteki hali derleniyor", vim.log.levels.WARN)
	end

	-- Alttaki derleme penceresini ac, imleci koddan alma
	local function show_window()
		vim.cmd("botright copen 12")
		vim.cmd("wincmd p")
	end

	vim.fn.setqflist({}, " ", { title = "handmade build", lines = { "Derleniyor..." }, efm = "%m" })
	show_window()

	-- gsub iki deger dondurur, parantez sadece ilkini alir
	local bat = (build_bat:gsub("/", "\\"))
	local started = vim.uv.hrtime()

	-- Arka planda derle: bu surede Neovim donmaz
	-- 2>&1: cl'in stderr'ini stdout'a kat, satirlar ekrandaki sirayla gelsin
	vim.system({ "cmd", "/c", bat, "2>&1" }, { text = true }, function(result)
		vim.schedule(function()
			local output = result.stdout or ""
			local lines = vim.split(output:gsub("\r", ""), "\n", { trimempty = true })

			-- cl'in tam ciktisi; hata/uyari satirlari tiklanabilir
			vim.fn.setqflist({}, "r", { title = "handmade build", lines = lines, efm = msvc_efm })

			local errors, warnings = 0, 0
			for _, item in ipairs(vim.fn.getqflist()) do
				if item.valid == 1 and item.type == "e" then
					errors = errors + 1
				elseif item.valid == 1 and item.type == "w" then
					warnings = warnings + 1
				end
			end
			-- Linker hatalari (LNK...) dosya/satir icermez, onlari metinden yakala
			for _, line in ipairs(lines) do
				if line:match(" error LNK%d+") or line:match("fatal error") then
					errors = errors + 1
				end
			end

			local seconds = (vim.uv.hrtime() - started) / 1e9
			local msg
			if errors > 0 then
				msg = ("Build FAILED: %d hata, %d uyari (%.2fs)"):format(errors, warnings, seconds)
			else
				msg = ("Build OK: %d uyari (%.2fs)"):format(warnings, seconds)
			end
			-- Ozeti listenin sonuna ekle
			vim.fn.setqflist({}, "a", { lines = { "", "==== " .. msg .. " ====" }, efm = "%m" })
			vim.notify(msg, errors > 0 and vim.log.levels.ERROR or vim.log.levels.INFO)

			show_window()
			-- Pencerede en alta (ozete) kaydir
			local qf = vim.fn.getqflist({ winid = 0 }).winid
			if qf ~= 0 then
				vim.api.nvim_win_call(qf, function()
					vim.cmd("normal! G")
				end)
			end
		end)
	end)
end

local function handmade_run()
	if vim.fn.filereadable(exe) == 0 then
		vim.notify("Once derle (<leader>hb): " .. exe .. " yok", vim.log.levels.WARN)
		return
	end
	vim.fn.jobstart({ exe }, { cwd = vim.fs.dirname(exe), detach = true })
end

vim.keymap.set("n", "<leader>hb", handmade_build, { desc = "Handmade: Build (build.bat)" })
vim.keymap.set("n", "<leader>hr", handmade_run, { desc = "Handmade: Run exe" })

-- which-key'de <leader>h grubuna isim ver (which-key yoksa sessizce gec)
pcall(function()
	require("which-key").add({ { "<leader>h", group = "handmade" } })
end)
