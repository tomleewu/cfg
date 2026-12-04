local ensure_installed = { "go", "lua", "vim", "gomod" }

local function configure()
    local treesitter = require("nvim-treesitter")

    treesitter.setup({})
    treesitter.install(ensure_installed)

    local group = vim.api.nvim_create_augroup("tomleewu_treesitter", { clear = true })
    vim.api.nvim_create_autocmd("FileType", {
        group = group,
        callback = function(args)
            -- Not every filetype has a parser. Missing parsers should fall back to
            -- Vim syntax without interrupting buffer rendering.
            pcall(vim.treesitter.start, args.buf)
        end,
    })

    require("nvim-treesitter-textobjects").setup({
        move = {
            set_jumps = true,
        },
        select = {
            lookahead = true,
            selection_modes = {
                ["@parameter.outer"] = "v",
                ["@function.outer"] = "V",
                ["@class.outer"] = "<c-v>",
            },
            include_surrounding_whitespace = true,
        },
    })

    local select = require("nvim-treesitter-textobjects.select")
    vim.keymap.set({ "x", "o" }, "af", function()
        select.select_textobject("@function.outer", "textobjects")
    end, { desc = "Select outer function" })
    vim.keymap.set({ "x", "o" }, "if", function()
        select.select_textobject("@function.inner", "textobjects")
    end, { desc = "Select inner function" })
    vim.keymap.set({ "x", "o" }, "ac", function()
        select.select_textobject("@class.outer", "textobjects")
    end, { desc = "Select outer class" })
    vim.keymap.set({ "x", "o" }, "ic", function()
        select.select_textobject("@class.inner", "textobjects")
    end, { desc = "Select inner class" })
    vim.keymap.set({ "x", "o" }, "aP", function()
        select.select_textobject("@parameter.outer", "textobjects")
    end, { desc = "Select outer parameter" })

    local move = require("nvim-treesitter-textobjects.move")
    vim.keymap.set({ "n", "x", "o" }, "]]", function()
        move.goto_next_start("@function.outer", "textobjects")
    end, { desc = "Next function start" })
    vim.keymap.set({ "n", "x", "o" }, "[[", function()
        move.goto_previous_start("@function.outer", "textobjects")
    end, { desc = "Previous function start" })

    local swap = require("nvim-treesitter-textobjects.swap")
    vim.keymap.set("n", "<leader>S", function()
        swap.swap_next("@parameter.inner")
    end, { desc = "Swap with next parameter" })
    vim.keymap.set("n", "<leader>s", function()
        swap.swap_previous("@parameter.inner")
    end, { desc = "Swap with previous parameter" })
end

return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    dependencies = {
        {
            "nvim-treesitter/nvim-treesitter-textobjects",
            branch = "main",
        },
    },
    config = configure,
}
