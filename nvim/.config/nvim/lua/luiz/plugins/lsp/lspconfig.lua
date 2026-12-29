-- import cmp-nvim-lsp plugin safely
local cmp_nvim_lsp_status, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
if not cmp_nvim_lsp_status then
	return
end

local keymap = vim.keymap

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("luiz-lsp-attach", { clear = true }),
	callback = function(event)
		local opts = { noremap = true, silent = true, buffer = event.buf }

		keymap.set("n", "gR", "<cmd>Telescope lsp_references<CR>", opts)
		keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
		keymap.set("n", "gd", "<cmd>Telescope lsp_definitions<CR>", opts)
		keymap.set("n", "gi", "<cmd>Telescope lsp_implementations<CR>", opts)
		keymap.set("n", "gt", "<cmd>Telescope lsp_type_definitions<CR>", opts)
		keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
		keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, opts)
		keymap.set("n", "<leader>rn", ":IncRename ", opts)
		keymap.set("n", "<leader>D", "<cmd>Telescope diagnostics bufnr=0<CR>", opts)
		keymap.set("n", "<leader>d", vim.diagnostic.open_float, opts)
		keymap.set("n", "[d", vim.diagnostic.goto_prev, opts)
		keymap.set("n", "]d", vim.diagnostic.goto_next, opts)
		keymap.set("n", "K", vim.lsp.buf.hover, opts)
	end,
})

vim.lsp.config("*", {
	capabilities = cmp_nvim_lsp.default_capabilities(),
})

vim.lsp.config("gopls", {
	settings = {
		gopls = {
			staticcheck = true,
			analyses = {
				unusedparams = true,
				-- Restored in gopls 0.22, still off by default.
				fieldalignment = true,
			},
			hoverKind = "FullDocumentation",
			linkTarget = "pkg.go.dev",
			usePlaceholders = true,
			vulncheck = "Imports",
		},
	},
})

vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			diagnostics = {
				globals = { "vim" },
			},
			workspace = {
				library = {
					[vim.fn.expand("$VIMRUNTIME/lua")] = true,
					[vim.fn.stdpath("config") .. "/lua"] = true,
				},
			},
		},
	},
})

vim.lsp.enable({ "gopls", "lua_ls" })
