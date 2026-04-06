return {
	"ibhagwan/fzf-lua",
	dependencies = { "nvim-tree/nvim-web-devicons" },

	keys = {
		{ "<leader><leader>", function() require('fzf-lua').buffers() end, desc = "Buffers" },
		{ "<leader>ff", function() require('fzf-lua').files() end, desc = "[f] Find Files" }
	},

	config = function()
		require('fzf-lua').setup({
			'fzf-native',
			fzf_opts = {
				["--layout"]   = false,
				["--style"]    = 'full',
				["--tmux"]     = '65%',
				["--no-scrollbar"]  = true,
			},
			winopts = {
				border = 'none',
				backdrop = 0,
				title_flags = false,

				preview = {
					border = 'sharp',
					title = false,
					scrollbar = false,
				},
			},
		})
	end
}
