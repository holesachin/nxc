return {
	-- UndoTree
	{
		'mbbill/undotree'
	},

	-- Print statement debugging
	{
		'andrewferrier/debugprint.nvim',
		lazy = false,
	},

	-- Smart file history per directory
	{
		"otavioschwanck/fzf-lua-enchanted-files",
		dependencies = { "ibhagwan/fzf-lua" },
		config = function()
			vim.g.fzf_lua_enchanted_files = {
				max_history_per_cwd = 50,
				history_file = vim.fn.stdpath("data") .. "/fzf-lua-enchanted-files-history.json",
			}
		end
	},

	-- Navigating form vim to tmux panes
	{
		"christoomey/vim-tmux-navigator",
		cmd = {
			"TmuxNavigateLeft",
			"TmuxNavigateDown",
			"TmuxNavigateUp",
			"TmuxNavigateRight",
			"TmuxNavigatePrevious",
		},
		keys = {
			{ "<c-h>", "<cmd><C-U>TmuxNavigateLeft<cr>" },
			{ "<c-j>", "<cmd><C-U>TmuxNavigateDown<cr>" },
			{ "<c-k>", "<cmd><C-U>TmuxNavigateUp<cr>" },
			{ "<c-l>", "<cmd><C-U>TmuxNavigateRight<cr>" },
			{ "<c-\\>", "<cmd><C-U>TmuxNavigatePrevious<cr>" },
		},
	},

}
