-- [[ Basic Keymaps ]]

-- Set highlight on search, but clear on pressing <Esc> in normal mode
vim.opt.hlsearch = true

-- Diagnostic keymaps
vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { desc = 'Show diagnostic [E]rror messages' })
vim.keymap.set('n', '<leader>Q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

-- or just use <C-\><C-n> to exit terminal mode
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Move lines up/down
vim.keymap.set("n", "<A-j>", ":m .+1<CR>==", { desc = "Move line down" })
vim.keymap.set("n", "<A-k>", ":m .-2<CR>==", { desc = "Move line up" })
vim.keymap.set("v", "<A-j>", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
vim.keymap.set("v", "<A-k>", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- TIP: Disable arrow keys in normal mode
vim.keymap.set('n', '<left>', '<cmd>echo "Use h to move!!"<CR>')
vim.keymap.set('n', '<right>', '<cmd>echo "Use l to move!!"<CR>')
vim.keymap.set('n', '<up>', '<cmd>echo "Use k to move!!"<CR>')
vim.keymap.set('n', '<down>', '<cmd>echo "Use j to move!!"<CR>')

--  See `:help wincmd` for a list of all window commands
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

-- Splits
vim.keymap.set('n', '<leader>-', '<cmd>split<CR>')
vim.keymap.set('n', '<leader>\\', '<cmd>vsplit<CR>')

-- Toggle between the two most recent buffers
vim.keymap.set('n', '<leader>b', '<C-^>', { noremap = true, silent = true })

-- Toggle UndoTree (built-in in Nvim 0.12)
vim.keymap.set('n', '<leader>u', '<cmd>Undotree<CR>', { desc = "Toggle UndoTree" })

-- Open URL under cursor with system handler (Nvim 0.12+)
vim.keymap.set({ 'n', 'x' }, '<leader>go', function()
	local url = vim.fn.expand('<cfile>')
	if url ~= '' then vim.ui.open(url) end
end, { desc = '[G]o to [O]pen URL' })

-- Open current file in system file manager
vim.keymap.set('n', '<leader>of', function()
	vim.ui.open(vim.fn.expand('%:p:h'))
end, { desc = '[O]pen parent [F]older' })

-- Smart Context Switch: Find all related code (Def/Ref/Impl)
vim.keymap.set('n', '<leader>s', function()
	-- Try LSP first (Semantic context)
	local clients = vim.lsp.get_clients({ bufnr = 0 })
	if #clients > 0 then
		require('fzf-lua').lsp_finder()
	else
		-- Fallback to Treesitter (Structural context)
		require('fzf-lua').btags() -- Browser buffer symbols/tags
	end
end, { desc = "Smart Context Switch (LSP + Treesitter)" })

-- Quick Structural Jump (Treesitter)
vim.keymap.set('n', '<leader>j', function()
	require('fzf-lua').lsp_document_symbols()
end, { desc = "Jump to Symbol (Treesitter/LSP)" })

-- Alternate file: toggle between impl and test
vim.keymap.set('n', '<leader>at', function()
	local file = vim.fn.expand('%:p')
	local ext  = vim.fn.fnamemodify(file, ':e')
	local base = vim.fn.fnamemodify(file, ':r')
	local test_pats = { '_test', '.test', '.spec', '_spec' }

	for _, pat in ipairs(test_pats) do
		local esc = pat:gsub('%.', '%%.')
		if base:match(esc .. '$') then
			local impl = base:gsub(esc .. '$', '') .. '.' .. ext
			if vim.fn.filereadable(impl) == 1 then vim.cmd.edit(impl) return end
		end
	end
	for _, pat in ipairs(test_pats) do
		local candidate = base .. pat .. '.' .. ext
		if vim.fn.filereadable(candidate) == 1 then vim.cmd.edit(candidate) return end
	end
	vim.notify('No alternate file found', vim.log.levels.WARN)
end, { desc = 'Alternate: toggle test/impl' })

