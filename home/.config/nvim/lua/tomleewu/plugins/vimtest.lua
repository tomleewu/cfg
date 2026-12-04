return {
  {
    "vim-test/vim-test",
    keys = {
      { "<C-c>", "<cmd>TestNearest -strategy=toggleterm<cr>", "run nearest test" },
      { "<leader>tf", "<cmd>TestFile -strategy=toggleterm<cr>", "run all tests in file" },
    },
  },
}
