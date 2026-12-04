return
{
    enabled = false,
    'stevearc/conform.nvim',
    opts = {
        formatters_by_ft = {
            html = { "prettier" },
        },
        format_after_save = {
            lsp_format = "fallback"
        },
    },
    config = true,
}
