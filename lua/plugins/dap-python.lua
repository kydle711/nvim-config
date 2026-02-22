return {
  {
    "mfussenegger/nvim-dap-python",
    ft = "python",
    dependencies = {
      "mfussenegger/nvim-dap",
      { "rcarriga/nvim-dap-ui", dependencies = { "nvim-neotest/nvim-nio" } },
      "theHamsta/nvim-dap-virtual-text",
    },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")
      local dap_python = require("dap-python")
      local vt = require("nvim-dap-virtual-text")

      -- ----- Virtual text -----
      vt.setup({
        enabled = true,
        enabled_commands = true,
        highlight_changed_variables = true,
        show_stop_reason = true,
        virt_text_pos = "eol",
        display_callback = function(variable)
          local val = variable.value
          if val == nil then
            return ""
          end
          if type(val) ~= "string" then
            val = tostring(val)
          end
          if #val > 200 then
            val = val:sub(1, 200) .. "…"
          end
          return val
        end,
      })

      -- ----- Python interpreter (uv .venv) -----
      local root = vim.fs.root(0, { ".venv", "pyproject.toml", ".git" }) or vim.fn.getcwd()
      local py = root .. "/.venv/bin/python"
      if vim.fn.has("win32") == 1 then
        py = root .. "\\.venv\\Scripts\\python.exe"
      end
      dap_python.setup(py)
      dap_python.test_runner = "pytest"

      -- ----- Launch config (interactive) -----
      dap.configurations.python = {
        {
          type = "python",
          request = "launch",
          name = "Launch file (interactive)",
          program = "${file}",
          cwd = root,
          console = "integratedTerminal",
          justMyCode = true,
        },
      }

      -- ----- DAP UI -----
      dapui.setup()

      -- Signs
      vim.fn.sign_define("DapBreakpoint", { text = "🐞" })
      vim.fn.sign_define("DapBreakpointCondition", { text = "◆" })
      vim.fn.sign_define("DapLogPoint", { text = "📋" })
      vim.fn.sign_define("DapStopped", { text = "🚦" })

      -- Auto open/close UI
      dap.listeners.after.event_initialized["dapui_config"] = function()
        dapui.open()
      end
      dap.listeners.before.event_terminated["dapui_config"] = function()
        dapui.close()
      end
      dap.listeners.before.event_exited["dapui_config"] = function()
        dapui.close()
      end

      -- ----- Keybinds -----
      local map = vim.keymap.set
      local opts = { noremap = true, silent = true }

      -- Start/stop
      map("n", "<leader>dc", dap.continue, vim.tbl_extend("force", opts, { desc = "DAP Continue/Start" }))
      map("n", "<leader>dq", dap.terminate, vim.tbl_extend("force", opts, { desc = "DAP Terminate" }))
      map("n", "<leader>dr", dap.restart, vim.tbl_extend("force", opts, { desc = "DAP Restart" }))

      -- Stepping
      -- Start/Continue
      map("n", "<cc>", dap.continue, vim.tbl_extend("force", opts, { desc = "DAP Continue/Start" }))

      -- Step Over
      map("n", "<M-2>", dap.step_over, vim.tbl_extend("force", opts, { desc = "DAP Step Over" }))

      -- Step Into
      map("n", "<M-1>", dap.step_into, vim.tbl_extend("force", opts, { desc = "DAP Step Into" }))

      -- Step Out
      map("n", "<M-3>", dap.step_out, vim.tbl_extend("force", opts, { desc = "DAP Step Out" }))

      -- Toggle Breakpoint
      map("n", "<M-5>", dap.toggle_breakpoint, vim.tbl_extend("force", opts, { desc = "DAP Toggle Breakpoint" })) -- Breakpoints

      map("n", "<leader>db", dap.toggle_breakpoint, vim.tbl_extend("force", opts, { desc = "DAP Toggle Breakpoint" }))
      map("n", "<leader>dB", function()
        dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
      end, vim.tbl_extend("force", opts, { desc = "DAP Conditional Breakpoint" }))
      map("n", "<leader>dl", function()
        dap.set_breakpoint(nil, nil, vim.fn.input("Log point message: "))
      end, vim.tbl_extend("force", opts, { desc = "DAP Log Point" }))
      map("n", "<leader>dC", dap.clear_breakpoints, vim.tbl_extend("force", opts, { desc = "DAP Clear Breakpoints" }))

      -- UI / REPL
      map("n", "<leader>du", dapui.toggle, vim.tbl_extend("force", opts, { desc = "DAP UI Toggle" }))
      map("n", "<leader>dR", dap.repl.toggle, vim.tbl_extend("force", opts, { desc = "DAP REPL Toggle" }))
      map({ "n", "v" }, "<leader>de", function()
        require("dapui").eval()
      end, vim.tbl_extend("force", opts, { desc = "DAP Eval" }))

      -- Python test helpers (optional)
      map("n", "<leader>dtm", function()
        dap_python.test_method()
      end, vim.tbl_extend("force", opts, { desc = "DAP Test Method" }))
      map("n", "<leader>dtc", function()
        dap_python.test_class()
      end, vim.tbl_extend("force", opts, { desc = "DAP Test Class" }))
    end,
  },
}
