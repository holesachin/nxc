return {
	"mason-org/mason.nvim",
	dependencies = {
		"neovim/nvim-lspconfig",
		"mason-org/mason-lspconfig.nvim",
		"WhoIsSethDaniel/mason-tool-installer.nvim",
	},
	lazy = false,

	config = function()
		require('mason').setup()

		require('mason-lspconfig').setup({
			ensure_installed = {
				"lua_ls",
				"gopls",
				"ts_ls",
				"tailwindcss",
				"astro",
				"html",
				"cssls",
				"hyprls",
				"eslint",
				"yamlls",
				"markdown_oxide",
			},
			automatic_enable = true,
		})
		require('mason-tool-installer').setup({
			ensure_installed = {
				"stylua",              -- Formatters
				"goimports",
				"prettier",
				"golangci-lint",       -- Linters
				"eslint_d",
				"luacheck",
				"shfmt",               -- Shell
				"shellcheck",
				"yamllint",
				"jsonlint",
				"delve",               -- Debuggers
				"js-debug-adapter",
			}
		})
	end
}
