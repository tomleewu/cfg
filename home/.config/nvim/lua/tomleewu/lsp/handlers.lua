local M = {}

M.setup = function()
  local config = {
    diagnostic = {
      virtual_text = false,
      virtual_lines = false,
      -- update_in_insert = false,
      -- underline = true,
      -- severity_sort = true,
      signs = {
        text = {
          [vim.diagnostic.severity.ERROR] = ">>",
          [vim.diagnostic.severity.WARN] = "--",
          [vim.diagnostic.severity.HINT] = "󰌶",
          [vim.diagnostic.severity.INFO] = "󰋽",
        },
        numhl = {
          [vim.diagnostic.severity.ERROR] = "DiagnosticSignError",
          [vim.diagnostic.severity.WARN] = "DiagnosticSignWarn",
          [vim.diagnostic.severity.HINT] = "DiagnosticSignHint",
          [vim.diagnostic.severity.INFO] = "DiagnosticSignInfo",
        },
      },
    },

  }

  vim.diagnostic.config(config.diagnostic)
end

return M
