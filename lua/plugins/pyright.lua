return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        pyright = {
          settings = {
            python = {
              -- always resolve imports using the uv venv for THIS project
              pythonPath = vim.fn.getcwd() .. "/.venv/bin/python",
            },
            analysis = {
              extraPaths = { "src" },
              autoSearchPaths = true,
              diagnosticMode = "workspace",
              useLibraryCodeForTypes = true,
              typeCheckingMode = "basic",
            },
          },
        },
      },
    },
  },
}
