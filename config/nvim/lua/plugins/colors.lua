return {
	{
		"wnkz/monoglow.nvim",
		lazy = false,
		priority = 1000,
		enabled = true,
		config = function() 
			require('monoglow').setup({
				transparent = not vim.g.neovide,
				on_colors = function(colors)
					colors.glow = "#e06c75"
				end
			})
			vim.cmd[[colorscheme monoglow]]
		end
	},
}
