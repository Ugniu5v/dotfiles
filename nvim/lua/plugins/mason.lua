return {
  {
    "mason-org/mason.nvim",
    cmd = "Mason",
    keys = { { "<leader>cm", "<cmd>Mason<cr>", desc = "Mason" } },
    build = ":MasonUpdate",
    opts = {
      ensure_installed = {
        -- LSP Servers
        "pyright",
        "ruff",
        "typescript-language-server",
        "eslint-lsp",
        "html-lsp",
        "css-lsp",
        "json-lsp",
        "yaml-language-server",
        "lua-language-server",
        "bash-language-server",
        "docker-compose-language-service",
        -- Formatters
        "black",
        "isort",
        "prettier",
        "stylua",
        "shfmt",
        -- Linters
        "ruff",
        "eslint_d",
        "shellcheck",
        -- DAP (Debug Adapter Protocol)
        "debugpy",
      },
      ui = {
        icons = {
          package_installed = "✓",
          package_pending = "➜",
          package_uninstalled = "✗",
        },
      },
    },
    config = function(_, opts)
      require("mason").setup(opts)
      local mr = require("mason-registry")
      local function ensure_installed()
        for _, tool in ipairs(opts.ensure_installed) do
          local p = mr.get_package(tool)
          if not p:is_installed() then
            p:install()
          end
        end
      end
      if mr.refresh then
        mr.refresh(ensure_installed)
      else
        ensure_installed()
      end
    end,
  },
  {
    "mason-org/mason-lspconfig.nvim",
    cmd = { "LspInstall", "LspUninstall" },
    opts = {
      ensure_installed = {
        "pyright",
        "ruff",
        "typescript-language-server",
        "eslint-lsp",
        "html-lsp",
        "css-lsp",
        "json-lsp",
        "yaml-language-server",
        "lua-language-server",
        "bash-language-server",
        "rust-analyzer",
      },
      automatic_installation = true,
    },
  },
}
