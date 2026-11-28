return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        rust_analyzer = {},
      },
    },
  },
  {
    "j-hui/fidget.nvim",
    enabled = true,
  },
  {
    "nvimdev/lspsaga.nvim",
    enabled = true,
  },
}
