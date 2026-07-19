return {
  {
    "mrcjkb/rustaceanvim",
    ft = "rust",
    config = function()
      vim.g.rustaceanvim = {
        server = {
          on_attach = function(client, bufnr)
            vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })

            local map = function(mode, lhs, rhs, desc)
              vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
            end
            map("n", "K", function() vim.cmd.RustLsp({ "hover", "actions" }) end, "Hover Actions")
            map("n", "<leader>ca", function() vim.cmd.RustLsp("codeAction") end, "Code Action")
            map("n", "<leader>rr", function() vim.cmd.RustLsp("runnables") end, "Runnables")
            map("n", "<leader>rd", function() vim.cmd.RustLsp("debuggables") end, "Debuggables")
            map("n", "<leader>re", function() vim.cmd.RustLsp("expandMacro") end, "Expand Macro")
            map("n", "<leader>rm", function() vim.cmd.RustLsp("parentModule") end, "Parent Module")
          end,
          default_settings = {
            ["rust-analyzer"] = {
              cargo = {
                allFeatures = true,
                loadOutDirsFromCheck = true,
                buildScripts = { enable = true },
              },
              checkOnSave = true,
              check = {
                command = "clippy",
              },
              procMacro = {
                enable = true,
              },
              inlayHints = {
                bindingModeHints = { enable = false },
                chainingHints = { enable = true },
                closingBraceHints = { enable = true, minLines = 25 },
                closureReturnTypeHints = { enable = "with_block" },
                lifetimeElisionHints = { enable = "skip_trivial", useParameterNames = true },
                maxLength = 25,
                parameterHints = { enable = true },
                reborrowHints = { enable = "skip_trivial" },
                renderColons = true,
                typeHints = {
                  enable = true,
                  hideClosureInitialization = false,
                  hideNamedConstructor = false,
                },
              },
            },
          },
        },
        dap = {},
      }
    end,
  },
  {
    "saecki/crates.nvim",
    event = { "BufRead Cargo.toml" },
    opts = {
      completion = {
        cmp = { enabled = true },
      },
      lsp = {
        enabled = true,
        actions = true,
        completion = true,
        hover = true,
      },
    },
  },
}
