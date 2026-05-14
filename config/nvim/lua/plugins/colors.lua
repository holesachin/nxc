return {
	{
		"wnkz/monoglow.nvim",
		lazy = false,
		priority = 1000,
		enabled = true,
		config = function() 
			require('monoglow').setup({
				transparent = not vim.g.neovide,
				-- on_colors = function(colors)
				-- 	colors.glow = "#fd1b7c"
				-- end
			})
			vim.cmd[[colorscheme monoglow]]
		end
	},
	{
		"olimorris/onedarkpro.nvim",
		lazy = false,
		priority = 1000,
		enabled = false,
		config = function() 
			require('onedarkpro').setup({
				options = {
					transparency = not vim.g.neovide,
				},
			})
			vim.cmd[[colorscheme onedark]]
		end
	},
	{
		"Mofiqul/dracula.nvim",
		lazy = false,
		priority = 1000,
		enabled = false,
		config = function()
			require('dracula').setup({
				transparent_bg = not vim.g.neovide,
			})
			vim.cmd[[colorscheme dracula]]
		end
	},
	{
		"ellisonleao/gruvbox.nvim", 
		lazy = false,
		priority = 1000,
		enabled = false,
		config = function() 
			require('gruvbox').setup({
				transparent_bg = not vim.g.neovide,
			})
			vim.cmd[[colorscheme gruvbox]]
		end
	},
	{
		'projekt0n/github-nvim-theme',
		name = 'github-theme',
		lazy = false, -- make sure we load this during startup if it is your main colorscheme
		priority = 1000, -- make sure to load this before all the other start plugins
		enabled = false,
		config = function()
			require('github-theme').setup({
				options = { transparent = not vim.g.neovide, },
			})

			vim.cmd('colorscheme github_dark_dimmed')
		end,
	},
}
