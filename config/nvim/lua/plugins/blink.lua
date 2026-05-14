return {
	'saghen/blink.cmp',
	version = "1.*",
	dependencies = {
		'rafamadriz/friendly-snippets'
	},

	cmdline = {
		enabled = true,
		sources = { 'buffer', 'cmdline' },
	},

	opts = {
		snippets = { preset = 'default' },
		signature = {
			enabled = true,
			trigger = {
				enabled = true,
			},
			window = {
				border = 'single',
				winhighlight = 'Normal:BlinkCmpSignatureHelp,FloatBorder:BlinkCmpSignatureHelpBorder',
			},
		},

		fuzzy = { implementation = "prefer_rust" },

		appearance = {
			use_nvim_cmp_as_default = true,
			nerd_font_variant = 'mono',
		},

		keymap = {
			preset = 'default',
			['<C-space>'] = { 'show', 'show_documentation', 'hide_documentation' },
		},

		sources = {
			default = { 'lsp', 'path', 'snippets', 'buffer' },
		},

		completion = {
			ghost_text = { enabled = true },

			accept = {
				auto_brackets = {
					enabled = true,
				},
			},

			keyword = {
				range = 'prefix',
			},

			trigger = {
				show_on_blocked_trigger_characters = { '-' },
			},

			menu = {
				auto_show = true,
				auto_show_delay_ms = 200,
				border = 'single',

				draw = {
					treesitter = { 'lsp' },
					columns = {
						{ 'kind_icon' },
						{ 'label', 'label_description', gap = 1 },
						{ 'kind' },
						{ 'source_name' },
					},
				},
			},
			documentation = {
				window = {
					border = 'single',
					scrollbar = false,
					winhighlight = 'Normal:BlinkCmpDoc,FloatBorder:BlinkCmpDocBorder,EndOfBuffer:BlinkCmpDoc',
				},
				auto_show = true,
				auto_show_delay_ms = 500,
			},
		},
	},
}
