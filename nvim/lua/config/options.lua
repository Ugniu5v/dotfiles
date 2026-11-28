-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

local M = {}

local function set_python_host()
  local candidates = {}

  local env_override = vim.env.NVIM_PYTHON3_HOST_PROG or vim.env.PYTHON3_HOST_PROG
  if env_override and env_override ~= "" then
    table.insert(candidates, env_override)
  end

  local exepath = vim.fn.exepath("python3.12")
  if exepath and exepath ~= "" then
    table.insert(candidates, exepath)
  end

  -- Also check for python3.13
  local exepath13 = vim.fn.exepath("python3.13")
  if exepath13 and exepath13 ~= "" then
    table.insert(candidates, exepath13)
  end

  vim.list_extend(candidates, {
    "/usr/local/bin/python3.12",
    "/opt/homebrew/bin/python3.12",
    "/Library/Frameworks/Python.framework/Versions/3.12/bin/python3",
    "/usr/local/bin/python3.13",
    "/opt/homebrew/bin/python3.13",
    "/Library/Frameworks/Python.framework/Versions/3.13/bin/python3",
    vim.fn.expand("~/python312/bin/python"),
    vim.fn.expand("~/python313/bin/python"),
    vim.fn.expand("~/.local/share/virtualenvs/nvim/bin/python"),
  })

  for _, path in ipairs(candidates) do
    if path ~= "" and vim.fn.filereadable(path) == 1 then
      vim.g.python3_host_prog = path
      return
    end
  end

  vim.notify(
    "Preferred python3.12/python3.13 interpreter not found. Using default python provider.",
    vim.log.levels.WARN,
    { title = "Neovim Python Provider" }
  )
end

set_python_host()

return M
