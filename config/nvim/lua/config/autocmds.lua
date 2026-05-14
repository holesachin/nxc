local api = vim.api
local uv = vim.uv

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

-- AutoSave
vim.api.nvim_create_autocmd({"BufLeave", "FocusLost", "InsertLeave"}, {
	group = bufcheck,
	pattern = {
		"*.lua", "*.ts", "*.tsx", "*.js", "*.jsx",
		"*.go", "*.rs", "*.nix",
		"*.html", "*.css", "*.json", "*.toml", "*.yaml", "*.yml",
		"*.vue", "*.svelte", "*.sql", "*.md",
	},
	callback = function()
		if vim.bo.modified then
			vim.cmd("silent! write")
			local name = vim.fn.expand("%:t")
			api.nvim_echo({ { "Saved " .. name .. " (" .. os.date("%I:%M %p") .. ")", "LazyProgressDone" } }, false, {})
			vim.defer_fn(function() vim.api.nvim_echo({}, false, {}) end, 1000)
		end
	end,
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

-- Auto-fix ESLint/Biome on save for JS/TS files
api.nvim_create_autocmd('BufWritePre', {
	group = bufcheck,
	pattern = { '*.js', '*.jsx', '*.ts', '*.tsx', '*.mjs', '*.cjs' },
	callback = function(args)
		local get_clients = vim.lsp.get_clients or vim.lsp.get_active_clients
		local clients = get_clients({ bufnr = args.buf })

		for _, client in ipairs(clients) do
			if client.name == 'eslint' then
				vim.cmd('EslintFixAll')
				break
			elseif client.name == 'biome' then
				vim.lsp.buf.format({ bufnr = args.buf, id = client.id })
				break
			end
		end
	end,
})
