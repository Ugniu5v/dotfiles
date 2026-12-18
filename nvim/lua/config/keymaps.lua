-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local map = vim.keymap.set
local opts = { noremap = true, silent = true }

-- Normal mode adjustments
map("n", "H", "^", opts)
map("n", "L", "g_", opts)
map("n", "dH", "d^", opts)
map("n", "dL", "d$", opts)

-- remove the J to bring up the line
map("n", "J", "", opts)
map("n", "K", "", opts)

-- Visual mode adjustments
map("v", "H", "^", opts)
map("v", "L", "g_", opts)

-- remove the J to bring up the line
map("v", "J", "", opts)
map("v", "K", "", opts)

-- LSP keymaps (additional to defaults)
map("n", "<leader>lr", "<cmd>lsp restart<cr>", { desc = "Restart LSP", noremap = true, silent = true })
map("n", "<leader>li", "<cmd>checkhealth vim.lsp<cr>", { desc = "LSP Info", noremap = true, silent = true })
map("n", "<leader>ll", "<cmd>lua vim.cmd.tabnew(vim.lsp.log.get_filename())<cr>", { desc = "LSP Log", noremap = true, silent = true })

-- Code actions
map("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "Code Action", noremap = true, silent = true })
map("v", "<leader>ca", vim.lsp.buf.code_action, { desc = "Code Action", noremap = true, silent = true })

-- Formatting
map("n", "<leader>fm", function()
  vim.lsp.buf.format({ async = true })
end, { desc = "Format", noremap = true, silent = true })
map("v", "<leader>fm", function()
  vim.lsp.buf.format({ async = true })
end, { desc = "Format Selection", noremap = true, silent = true })

-- Diagnostics
map("n", "<leader>xd", vim.diagnostic.open_float, { desc = "Line Diagnostics", noremap = true, silent = true })
map("n", "[d", vim.diagnostic.goto_prev, { desc = "Previous Diagnostic", noremap = true, silent = true })
map("n", "]d", vim.diagnostic.goto_next, { desc = "Next Diagnostic", noremap = true, silent = true })
map("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Quickfix", noremap = true, silent = true })

-- fuzzy search

vim.keymap.set("n", "<C-f>", function()
  Snacks.picker.smart()
end, {
  desc = "Find files",
})

-- buffer management
local map = vim.keymap.set

for i = 1, 9 do
  map("n", "<leader>" .. i, function()
    local buffers = vim.fn.getbufinfo({ buflisted = 1 })

    if buffers[i] then
      vim.cmd("buffer " .. buffers[i].bufnr)
    end
  end, { desc = "Go to buffer " .. i })
end

map("n", "<leader>0", function()
  local buffers = vim.fn.getbufinfo({ buflisted = 1 })

  if #buffers > 0 then
    vim.cmd("buffer " .. buffers[#buffers].bufnr)
  end
end, { desc = "Last buffer" })
