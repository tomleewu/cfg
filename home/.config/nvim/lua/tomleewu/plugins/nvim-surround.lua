local function configure()
    vim.keymap.set("x", "<C-s>", "<Plug>(nvim-surround-visual)", {
        desc = "Add a surrounding pair around a visual selection",
    })
    vim.keymap.set("x", "gS", "<Plug>(nvim-surround-visual-line)", {
        desc = "Add a surrounding pair around a visual selection, on new lines",
    })
end

return {
    "kylechui/nvim-surround",
    version = "*",
    event = "VeryLazy",
    init = function()
        vim.g.nvim_surround_no_visual_mappings = true
    end,
    config = configure,
}
