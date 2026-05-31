-- Nvim 0.12: lsp/ files are auto-loaded and register via vim.lsp.config().
-- mason-lspconfig still handles installation; this config is merged when the
-- server starts.
vim.lsp.config('lua_ls', {
	cmd = { 'lua-language-server' },
	filetypes = { 'lua' },
	root_markers = { '.luarc.json', '.git' },
	settings = {
		Lua = {
			runtime = { version = 'LuaJIT' },
			diagnostics = {
				globals = {
					'vim',
					'require',
					'io', 'os', 'package', 'table', 'string', 'math',
				},
			},
			workspace = {
				library = vim.api.nvim_get_runtime_file('', true),
				checkThirdParty = false,
			},
			telemetry = { enable = false },
		},
	},
})

-- Return empty table to satisfy vim.lsp.config resolver (return value merged
-- with config from explicit vim.lsp.config() call above, lower precedence).
return {}
