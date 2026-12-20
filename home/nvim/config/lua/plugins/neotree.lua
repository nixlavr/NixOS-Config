return { 
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "nvim-tree/nvim-web-devicons", -- optional, but recommended
    },
    lazy = false, -- neo-tree will lazily load itself
    config = function()
		-- Настройка NeoTree
		require("neo-tree").setup({})

		-- Настройка горячей клавиши Space + t для открытия/закрытия NeoTree
		vim.api.nvim_set_keymap("n", "<Space>t", ":Neotree toggle<CR>", { noremap = true, silent = true })
	end,

  }

