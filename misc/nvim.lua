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
