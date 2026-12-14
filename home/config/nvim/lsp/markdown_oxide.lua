-- Nvim 0.12: auto-loaded from lsp/ directory.
-- Registers markdown_oxide config with didChangeWatchedFiles capability.
vim.lsp.config('markdown_oxide', {
	capabilities = vim.tbl_deep_extend(
		'force',
		vim.lsp.protocol.make_client_capabilities(),
		{
			workspace = {
				didChangeWatchedFiles = {
					dynamicRegistration = true,
				},
			},
		}
	),
})

-- Return empty table to satisfy vim.lsp.config resolver (return value merged
-- with config from explicit vim.lsp.config() call above, lower precedence).
return {}
