return {
	'saghen/blink.cmp',
	version = "1.*",
	dependencies = {
		'rafamadriz/friendly-snippets'
	},

	opts = {
		snippets = { preset = 'default' },
		signature = { enabled = true },

		fuzzy = { implementation = "prefer_rust_with_warning" },

		appearance = {
			use_nvim_cmp_as_default = true,
			nerd_font_variant = 'mono',
		},

		keymap = { preset = 'default' },

		sources = {
			default = { 'lsp', 'path', 'snippets', 'buffer' },
		},

		cmdline = {
			enabled = false,
		},

		completion = {
			ghost_text = { enabled = true },

			menu = {
				border = nil,
				scrolloff = 1,
				scrollbar = false,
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
					border = nil,
					scrollbar = false,
					winhighlight = 'Normal:BlinkCmpDoc,FloatBorder:BlinkCmpDocBorder,EndOfBuffer:BlinkCmpDoc',
				},
				auto_show = false,
				auto_show_delay_ms = 500,
			},
		},
	},
}
