local M = {}

local opts = { noremap = true, silent = true }
local float_opts = { border = "rounded", focusable = false }

local function lsp_keymaps(bufnr)
  vim.api.nvim_buf_set_keymap(bufnr, "n", "gd", "<cmd>lua vim.lsp.buf.definition()<CR>", opts)
  vim.api.nvim_buf_set_keymap(bufnr, "n", "gi", "<cmd>lua vim.lsp.buf.implementation()<CR>", opts)
  vim.keymap.set("n", "K", function()
    vim.lsp.buf.hover(float_opts)
  end, { buffer = bufnr, silent = true })
  vim.keymap.set("n", "<C-k>", function()
    vim.lsp.buf.signature_help(float_opts)
  end, { buffer = bufnr, silent = true })
  vim.api.nvim_buf_set_keymap(bufnr, "n", "<leader>r", "<cmd>lua vim.lsp.buf.rename()<CR>", opts)
  vim.api.nvim_buf_set_keymap(bufnr, "n", "gs", "<cmd>lua vim.lsp.buf.references({includeDeclaration = false})<CR>", opts)
  vim.api.nvim_buf_set_keymap(bufnr, "n", "<leader>a", "<cmd>lua vim.lsp.buf.code_action()<CR>", opts)
end

function M.setup(bufnr)
  lsp_keymaps(bufnr)
end

return M
