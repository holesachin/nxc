local api = vim.api

local augroup = api.nvim_create_augroup("UserConfig", {})
local bufcheck = api.nvim_create_augroup('bufcheck', { clear = true })

-- Clear hlsearch
api.nvim_create_autocmd({ 'InsertEnter' }, {
	group = augroup,
	pattern = "*",
	command = 'nohlsearch'
})

-- Config reload
api.nvim_create_autocmd('BufWritePost', {
	group = bufcheck,
	pattern = vim.env.MYVIMRC,
	command = 'silent source %'
})

-- Restore cursor position
api.nvim_create_autocmd("BufReadPost", {
	group = augroup,
	callback = function()
		local mark = api.nvim_buf_get_mark(0, '"')
		local lcount = api.nvim_buf_line_count(0)
		if mark[1] > 0 and mark[1] <= lcount then
			pcall(api.nvim_win_set_cursor, 0, mark)
		end
	end,
})

-- Highlight yanked text
api.nvim_create_autocmd('TextYankPost', {
	group = bufcheck,
	pattern = '*',
	callback = function() vim.hl.on_yank({ timeout = 500 }) end
})

-- Git filetypes
api.nvim_create_autocmd('FileType', {
	group = bufcheck,
	pattern = { 'gitcommit', 'gitrebase' },
	command = 'startinsert | 1'
})

-- Manual page navigation
api.nvim_create_autocmd('FileType', {
	group = bufcheck,
	pattern = 'man',
	callback = function()
		vim.keymap.set('n', '<enter>', 'K', { buffer = true })
		vim.keymap.set('n', '<backspace>', '<c-o>', { buffer = true })
	end
})

-- Help window
api.nvim_create_autocmd('FileType', {
	group = bufcheck,
	pattern = 'help',
	command = 'wincmd o',
})

-- Format on save for JS/TS/Solid files
-- Tries LSP formatters (biome, eslint), falls back to prettier CLI.
api.nvim_create_autocmd('BufWritePre', {
	group = bufcheck,
	pattern = { '*.js', '*.jsx', '*.ts', '*.tsx', '*.mjs', '*.cjs' },
	callback = function(args)
		local clients = vim.lsp.get_clients({ bufnr = args.buf })
		local formatted = false

		-- Prioritise biome over eslint if both are attached
		for _, client in ipairs(clients) do
			if client.name == 'biome' or client.name == 'eslint' then
				vim.lsp.buf.format({ bufnr = args.buf, id = client.id })
				formatted = true
				break
			end
		end

		-- Fallback: any LSP that supports formatting (e.g. null-ls replacements)
		if not formatted then
			for _, client in ipairs(clients) do
				if client.supports_method and client:supports_method('textDocument/formatting') then
					vim.lsp.buf.format({ bufnr = args.buf, id = client.id })
					formatted = true
					break
				end
			end
		end

		-- Last resort: prettier CLI (installed via mason)
		if not formatted and vim.fn.executable('prettier') == 1 then
			local bufnr = args.buf
			local view = vim.fn.winsaveview()
			local filepath = vim.api.nvim_buf_get_name(bufnr)
			local full = table.concat(vim.api.nvim_buf_get_lines(bufnr, 0, -1, false), '\n')
			local result = vim.fn.system('prettier --stdin-filepath ' .. vim.fn.shellescape(filepath), full)
			if vim.v.shell_error == 0 and result ~= full then
				local lines = vim.split(result, '\n', { plain = true })
				if #lines > 0 and lines[#lines] == '' then
					table.remove(lines)
				end
				vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
			end
			vim.fn.winrestview(view)
		end
	end,
})

-- Optimized Buffer Janitor (Max 11, 20min cleanup)
local last_access = {}
api.nvim_create_autocmd("BufEnter", {
	group = augroup,
	callback = function(args)
		local bufnr = args.buf
		if vim.bo[bufnr].buftype ~= "" then return end
		last_access[bufnr] = os.time()

		local buffers = vim.fn.getbufinfo({ buflisted = 1 })
		if #buffers <= 11 then return end

		-- Find oldest unedited buffer to close
		local oldest_buf, oldest_time = nil, os.time()
		for _, b in ipairs(buffers) do
			local b_time = last_access[b.bufnr] or 0
			if b.bufnr ~= bufnr and not b.changed and b_time < oldest_time then
				oldest_buf = b.bufnr
				oldest_time = b_time
			end
		end

		if oldest_buf then api.nvim_buf_delete(oldest_buf, { unload = false }) end
	end,
})

-- 20min Cleanup (Check every 3min)
vim.fn.timer_start(180000, function()
	local now = os.time()
	for bufnr, last in pairs(last_access) do
		if (now - last) > 1200 and api.nvim_buf_is_valid(bufnr) then
			local binfo = vim.fn.getbufinfo(bufnr)[1]
			if binfo and not binfo.changed and api.nvim_get_current_buf() ~= bufnr then
				api.nvim_buf_delete(bufnr, { unload = false })
				last_access[bufnr] = nil
			end
		end
	end
end, { ["repeat"] = -1 })

-- Terminal focus behavior
api.nvim_create_autocmd({ "BufEnter", "WinEnter", "TermOpen" }, {
	group = augroup,
	callback = function()
		if vim.bo.buftype == "terminal" then
			vim.opt.laststatus = 0
			-- vim.cmd("startinsert")
		else
			vim.opt.laststatus = 3
		end
	end,
})
