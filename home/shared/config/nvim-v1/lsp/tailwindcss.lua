-- Nvim 0.12 merges returned config table with lspconfig's built-in config.
-- Only adds SolidJS-aware classRegex; lspconfig provides the rest (filetypes, root_dir, lint, etc.).
---@type vim.lsp.Config
return {
	settings = {
		tailwindCSS = {
			hover = true,
			experimental = {
				classRegex = {
					-- SolidJS/React: className="..."
					'class(Name)?%s*=%s*["\']([^"\']*)',
					-- clsx/twMerge: clsx(...), twMerge(...)
					'(clsx|twMerge|cn)%s*%(([^)]*)',
				},
			},
		},
	},
}
