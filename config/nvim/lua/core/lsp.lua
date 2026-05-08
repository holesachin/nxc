local diagnostic_severity = vim.diagnostic.severity

vim.diagnostic.config({
	virtual_text = true,
	underline = true,
	update_in_insert = false,
	severity_sort = true,
	float = { source = true },
	signs = {
		text = {
			[diagnostic_severity.ERROR] = "",
			[diagnostic_severity.WARN] = "",
			[diagnostic_severity.INFO] = "",
			[diagnostic_severity.HINT] = "",
		},
		numhl = {
			[diagnostic_severity.ERROR] = "ErrorMsg",
			[diagnostic_severity.WARN] = "WarningMsg",
		},
	},
})

-- Define border highlight groups for blink.cmp popups
local function setup_border_highlights()
	vim.api.nvim_set_hl(0, 'FloatBorder', { fg = '#6272a4', bg = 'none' })
	vim.api.nvim_set_hl(0, 'BlinkCmpSignatureHelpBorder', { fg = '#6272a4', bg = 'none' })
	vim.api.nvim_set_hl(0, 'BlinkCmpDocBorder', { fg = '#6272a4', bg = 'none' })
	vim.api.nvim_set_hl(0, 'BlinkCmpMenuBorder', { fg = '#6272a4', bg = 'none' })
end

-- Setup borders after colorscheme is loaded
vim.api.nvim_create_autocmd('ColorScheme', {
	callback = setup_border_highlights,
})

-- Also setup immediately in case colorscheme already loaded
vim.defer_fn(setup_border_highlights, 100)

-- Set blink.cmp capabilities globally for all LSPs (Neovim 0.11+)
-- This must happen BEFORE LSPs start for auto-import to work
local ok, blink_cmp = pcall(require, 'blink.cmp')
if ok and vim.fn.has('nvim-0.11') == 1 and vim.lsp.config then
	vim.lsp.config('*', {
		capabilities = blink_cmp.get_lsp_capabilities(),
	})
end

local function on_attach(client, bufnr)
	vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { buffer = bufnr, desc = '[G]oto [D]efinition' })
	vim.keymap.set('n', 'gr', vim.lsp.buf.references, { buffer = bufnr, desc = '[G]oto [R]eferences' })
	vim.keymap.set('n', 'ca', vim.lsp.buf.code_action, { buffer = bufnr, desc = '[C]ode [A]ctions' })
	vim.keymap.set('n', 'rn', vim.lsp.buf.rename, { buffer = bufnr, desc = 'Re[N]ame' })
	vim.keymap.set('n', 'cf', function() vim.lsp.buf.format() end, { buffer = bufnr, desc = '[F]ormat buffer' })
	vim.keymap.set('n', 'K', function()
		vim.lsp.buf.hover({
			border = 'single',
		})
	end, { buffer = bufnr, desc = 'Hover documentation' })
	vim.keymap.set('n', 'gh', function()
		vim.lsp.buf.signature_help({
			border = 'single',
		})
	end, { buffer = bufnr, desc = 'Signature [H]elp' })

	-- Toggle inlay hints only when the current buffer is attached to a supporting client.
	if vim.lsp.inlay_hint then
		vim.keymap.set('n', '<leader>ih', function()
			local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr })
			vim.lsp.inlay_hint.enable(not enabled, { bufnr = bufnr })
		end, { buffer = bufnr, desc = '[I]nlay [H]ints toggle' })
	end

	-- Code lenses are opt-in in Neovim 0.12.
	if vim.lsp.codelens then
		vim.keymap.set('n', '<leader>cl', function()
			vim.lsp.codelens.run({ bufnr = bufnr })
		end, { buffer = bufnr, desc = '[C]ode [L]ens run' })

		vim.keymap.set('n', '<leader>cr', function()
			vim.lsp.codelens.refresh({ bufnr = bufnr })
		end, { buffer = bufnr, desc = '[C]ode lens [R]efresh' })
	end
end

local capabilities = nil
local ok, blink = pcall(require, 'blink.cmp')
if ok then
	capabilities = blink.get_lsp_capabilities()
end

vim.api.nvim_create_autocmd('LspAttach', {
	callback = function(args)
		local client = vim.lsp.get_client_by_id(args.data.client_id)
		on_attach(client, args.buf)
		if capabilities then
			client.server_capabilities = vim.tbl_deep_extend('force', client.server_capabilities or {}, capabilities)
		end
	end,
})

return {
	on_attach = on_attach,
}
