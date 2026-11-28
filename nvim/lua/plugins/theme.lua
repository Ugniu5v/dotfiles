-- return {
--   {
--     "catppuccin/nvim",
--     name = "catppuccin",
--     opts = {
--       flavour = "mocha",
--     },
--     config = function(_, opts)
--       require("catppuccin").setup(opts)
--       vim.cmd.colorscheme("catppuccin")
--     end,
--   },
-- }
--
return {
  -- Add the VSCode theme
  {
    "Mofiqul/vscode.nvim",
    priority = 1000, -- Make sure to load this before other start plugins
    opts = {
      transparent = false, -- Set to true if you want a transparent background
      italic_comments = true,
      disable_nvimtree_bg = true,
    },
  },

  -- Configure LazyVim to load the vscode theme
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "vscode",
    },
  },
}
