-- Nvim 0.12 merges returned config table with lspconfig's built-in config.
-- Only specify additional settings here; lspconfig provides cmd/filetypes/root_dir/handlers.
---@type vim.lsp.Config
return {
	settings = {
		typescript = {
			inlayHints = {
				parameterNames = { enabled = 'literals' },
				parameterTypes = { enabled = true },
				variableTypes = { enabled = true },
				propertyDeclarationTypes = { enabled = true },
				functionLikeReturnTypes = { enabled = true },
				enumMemberValues = { enabled = true },
			},
			preferences = {
				importModuleSpecifier = 'relative',
				autoImportFileExcludePatterns = { 'node_modules' },
			},
			suggest = {
				autoImports = true,
				completeFunctionCalls = true,
			},
		},
		javascript = {
			inlayHints = {
				parameterNames = { enabled = 'literals' },
				parameterTypes = { enabled = true },
				variableTypes = { enabled = true },
				propertyDeclarationTypes = { enabled = true },
				functionLikeReturnTypes = { enabled = true },
				enumMemberValues = { enabled = true },
			},
			preferences = {
				importModuleSpecifier = 'relative',
				autoImportFileExcludePatterns = { 'node_modules' },
			},
			suggest = {
				autoImports = true,
				completeFunctionCalls = true,
			},
		},
	},
}
