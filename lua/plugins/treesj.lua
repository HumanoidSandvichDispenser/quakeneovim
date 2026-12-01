return {
  "Wansmer/treesj",
  dependencies = { "nvim-treesitter/nvim-treesitter" },
  keys = {
    { "<leader>cm", function() require("treesj").toggle() end, desc = "TreeSJ toggle" },
    { "<leader>cj", function() require("treesj").join() end, desc = "TreeSJ join" },
    { "<leader>cs", function() require("treesj").split() end, desc = "TreeSJ split" },
  },
  config = function()
    require("treesj").setup({
      use_default_keymaps = false,
    })
  end,
}
