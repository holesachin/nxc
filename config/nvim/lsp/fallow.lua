-- Nvim 0.12: auto-loaded from lsp/ directory.
-- fallow-lsp: codebase intelligence for JS/TS (dead code, duplication, complexity).
vim.lsp.config('fallow', {
	cmd = { 'fallow-lsp' },
	filetypes = {
		'javascript', 'javascriptreact', 'typescript', 'typescriptreact',
		'vue', 'svelte', 'astro',
	},
	root_markers = {
		'.fallowrc.json', '.fallowrc.jsonc', 'fallow.toml', '.git',
	},
})

-- Return empty table to satisfy vim.lsp.config resolver.
return {}
