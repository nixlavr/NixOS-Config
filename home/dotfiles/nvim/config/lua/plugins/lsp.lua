return {
	"neovim/nvim-lspconfig",
	config = function()
		vim.lsp.config("nixd", {
			cmd = { "nixd" },
			settings = {
				nixd = {
					nixpkgs = {
						expr = "import <nixpkgs> { }",
					},
					formatting = {
						command = { "alejandra" },
					},
				},
			},
		})
		vim.lsp.enable({
			"lua_ls",
			"vue_ls",
			"gopls",
			"clangd",
			"rust_analyzer",
			"nixd",
			"ts_ls",
			"tailwindcss",
		})
	end,
}
