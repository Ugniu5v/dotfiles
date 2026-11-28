return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {},
      explorer = {},
    },
    keys = {
      {
        "<leader>e",
        function()
          require("snacks").explorer.open({
            layout = {
              position = "right",
            },
          })
        end,
        desc = "Explorer (right side)",
      },
    },
  },
}
