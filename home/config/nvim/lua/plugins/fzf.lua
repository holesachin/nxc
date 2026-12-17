-- Project root via vim.fs.root() (Nvim 0.12+) — respects root_markers, no shell out.
local function project_root()
	return vim.fs.root(0, { '.git', 'package.json', 'go.mod', '.luarc.json', 'Cargo.toml', 'pyproject.toml', 'deno.json' }) or vim.fn.getcwd()
end

return {
	"ibhagwan/fzf-lua",
	lazy = false,
	dependencies = {
		"otavioschwanck/fzf-lua-enchanted-files",
		"nvim-tree/nvim-web-devicons",
	},

	keys = {
		{ "<leader><leader>", function() require('fzf-lua').buffers() end, desc = "Buffers" },
		{ "<leader>ff", function() require('fzf-lua').files({ cwd = project_root() }) end, desc = "Find Files" },
		{ "<leader>fg", function() require('fzf-lua').live_grep({ cwd = project_root() }) end, desc = "Live Grep" },
		{ "<leader>f.", function() require('fzf-lua').oldfiles() end, desc = "Old Files" },
		{ "<leader>fI", function() require('fzf-lua').lsp_implementations() end, desc = "Implementations" },
		{ "<leader>fr", function() require('fzf-lua').resume() end, desc = "Resume" },
		{ "<leader>gc", function() require('fzf-lua').git_commits() end, desc = "Git Commits" },
		{ "<leader>gs", function() require('fzf-lua').git_status() end, desc = "Git Status" },
		{ "<leader>fw", function() require('fzf-lua').lsp_workspace_symbols() end, desc = "Workspace Symbols" },
		{ "<leader>fi", function() require('fzf-lua').lsp_implementations() end, desc = "Implementations" },
		{ "<leader>fl", function() require('fzf-lua').lsp_finder() end, desc = "LSP Finder (Smart Switch)" },
		{ "<leader>fe", function() require('fzf-lua').diagnostics_workspace({ qflist = { open = true } }) end, desc = "Diagnostics" },
		{ "<leader>*",  function() require('fzf-lua').grep_cword() end, desc = "Grep Word" },
		{ "<leader>*",  function() require('fzf-lua').grep_visual() end, desc = "Grep Visual", mode = "v" },
		{ "<leader>fk", function() require('fzf-lua').keymaps() end, desc = "Keymaps" },
		{ "<leader>fs", function() require('fzf-lua').spell_suggest() end, desc = "Spell Suggestions" },
	},

	config = function()
		local fzf_lua = require('fzf-lua')
		local actions = require('fzf-lua.actions')

		-- fzf_lua_enchanted_files
		vim.g.fzf_lua_enchanted_files = {
			max_history_per_cwd = 50,
			history_file = vim.fn.stdpath("data") .. "/fzf-lua-enchanted-files-history.json",
		}

		fzf_lua.setup({
			fzf_opts = {
				["--layout"] = "reverse",
				["--tmux"] = '60%',
				["--no-scrollbar"] = true,
				["--style"] = "full",
			},
			winopts = {
				height = 0.5,
				width = 0.8,
				row = 0.3,
				border = 'none',
				backdrop = 0,
				title_flags = false,

				preview = {
					default = 'bat',
					width = 0.7,
					border = 'bold',
					title = false,
					scrollbar = false,
					syntax_limit_b = 1024 * 100,
				},
			},
			keymap = {
				builtin = {
					["<Space>"] = "hide",
				},
				fzf = {
					["ctrl-q"] = "select-all+accept",
				},
			},
			oldfiles = {
				include_current_session = true,
			},
			grep = {
				multiprocess = true,
				actions = {
					["ctrl-g"] = { actions.toggle_ignore },
				},
			},
			files = {
				file_icons = true,
			},
			buffers = {
				winopts = {
					preview = {
						layout = "vertical",
					}
				},
			},
			lsp = {
				finder = {
					providers = {
						{ "definitions",     prefix = "def " },
						{ "implementations", prefix = "impl" },
						{ "references",      prefix = "ref " },
						{ "typedefs",        prefix = "tdef" },
					},
				},
			},
			git = {
				file_icons = true,
				git_icons = true,
			},
			colors = function() return {
				['fg']      = { 'fg', 'Normal' },
				['fg+']     = { 'fg', 'Normal' },
				['bg+']     = { 'bg', 'IncSearch' },
				['bg']      = { 'bg', 'Normal' },
				['hl']      = { 'fg', 'Comment' },
				['hl+']     = { 'fg', 'Statement' },
				['info']    = { 'fg', 'PreProc' },
				['prompt']  = { 'fg', 'Keyword' },
				['pointer'] = { 'fg', 'Exception' },
				['marker']  = { 'fg', 'Number' },
				['spinner'] = { 'fg', 'Label' },
				['header']  = { 'fg', 'Comment' },
			} end,
		})

		fzf_lua.register_ui_select()
	end
}
