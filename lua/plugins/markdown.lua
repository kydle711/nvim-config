return {
  -- Render markdown beautifully in nvim (headers, code blocks, etc.)
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    ft = { "markdown" },
    opts = {
      heading = { enabled = true },
      code = { enabled = true },
    },
  },

  -- Preview in browser
  {
    "iamcco/markdown-preview.nvim",
    ft = { "markdown" },
    build = function()
      vim.fn.jobstart({ "npm", "install" }, { cwd = vim.fn.stdpath("data") .. "/lazy/markdown-preview.nvim" })
    end,
    keys = {
      { "<leader>mp", "<cmd>MarkdownPreviewToggle<cr>", desc = "Markdown Preview" },
    },
  },

  -- Better list/checkbox handling
  {
    "bullets-vim/bullets.vim",
    ft = { "markdown" },
  },
}
