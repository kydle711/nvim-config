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
      local virtual_text = require("nvim-dap-virtual-text")

      -- ---------------------------------------------------------------------
      -- Helpers
      -- ---------------------------------------------------------------------
      local function project_root()
        return vim.fs.root(0, { ".venv", "pyproject.toml", ".git" }) or vim.fn.getcwd()
      end

      local function project_python()
        local root = project_root()

        if vim.fn.has("win32") == 1 then
          local py = root .. "\\.venv\\Scripts\\python.exe"
          if vim.fn.executable(py) == 1 then
            return py
          end
          return "python"
        end

        local py = root .. "/.venv/bin/python"
        if vim.fn.executable(py) == 1 then
          return py
        end

        return "python3"
      end

      -- ---------------------------------------------------------------------
      -- Virtual text
      -- ---------------------------------------------------------------------
      virtual_text.setup({
        enabled = true,
        enabled_commands = true,
        highlight_changed_variables = true,
        show_stop_reason = true,
        virt_text_pos = "eol",
        display_callback = function(variable)
          local value = variable.value
          if value == nil then
            return ""
          end

          if type(value) ~= "string" then
            value = tostring(value)
          end

          if #value > 200 then
            value = value:sub(1, 200) .. "…"
          end

          return value
        end,
      })

      -- ---------------------------------------------------------------------
      -- Python / debugpy (uv .venv preferred)
      -- ---------------------------------------------------------------------
      dap_python.setup(project_python())
      dap_python.test_runner = "pytest"

      -- ---------------------------------------------------------------------
      -- Launch configurations
      -- ---------------------------------------------------------------------
      dap.configurations.python = {
        {
          type = "python",
          request = "launch",
          name = "Launch file (interactive)",
          program = "${file}",
          cwd = function()
            return project_root()
          end,
          console = "integratedTerminal",
          justMyCode = true,
          pythonPath = function()
            return project_python()
          end,
        },
        {
          type = "python",
          request = "launch",
          name = "Launch file (external terminal)",
          program = "${file}",
          cwd = function()
            return project_root()
          end,
          console = "externalTerminal",
          justMyCode = true,
          pythonPath = function()
            return project_python()
          end,
        },
      }

      -- ---------------------------------------------------------------------
      -- DAP UI
      -- ---------------------------------------------------------------------
      dapui.setup()

      dap.listeners.after.event_initialized["dapui_config"] = function()
        dapui.open()
      end

      dap.listeners.before.event_terminated["dapui_config"] = function()
        dapui.close()
      end

      dap.listeners.before.event_exited["dapui_config"] = function()
        dapui.close()
      end

      -- ---------------------------------------------------------------------
      -- Signs
      -- ---------------------------------------------------------------------
      vim.fn.sign_define("DapBreakpoint", { text = "🐞" })
      vim.fn.sign_define("DapBreakpointCondition", { text = "◆" })
      vim.fn.sign_define("DapLogPoint", { text = "📋" })
      vim.fn.sign_define("DapStopped", { text = "🚦" })

      -- ---------------------------------------------------------------------
      -- Keymaps
      -- ---------------------------------------------------------------------
      local map = vim.keymap.set
      local opts = { noremap = true, silent = true }

      -- Start / stop
      map("n", "<leader>dc", dap.continue, vim.tbl_extend("force", opts, { desc = "DAP Continue/Start" }))
      map("n", "<leader>dq", dap.terminate, vim.tbl_extend("force", opts, { desc = "DAP Terminate" }))

      if type(dap.restart) == "function" then
        map("n", "<leader>dr", dap.restart, vim.tbl_extend("force", opts, { desc = "DAP Restart" }))
      end

      -- Alternate continue key (fixed notation)
      map("n", "<C-c>", dap.continue, vim.tbl_extend("force", opts, { desc = "DAP Continue/Start" }))

      -- Stepping (Alt bindings may depend on terminal support)
      map("n", "<M-1>", dap.step_into, vim.tbl_extend("force", opts, { desc = "DAP Step Into" }))
      map("n", "<M-2>", dap.step_over, vim.tbl_extend("force", opts, { desc = "DAP Step Over" }))
      map("n", "<M-3>", dap.step_out, vim.tbl_extend("force", opts, { desc = "DAP Step Out" }))

      -- Breakpoints
      map("n", "<M-5>", dap.toggle_breakpoint, vim.tbl_extend("force", opts, { desc = "DAP Toggle Breakpoint" }))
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
        dapui.eval()
      end, vim.tbl_extend("force", opts, { desc = "DAP Eval" }))

      -- Python test helpers
      map("n", "<leader>dtm", function()
        dap_python.test_method()
      end, vim.tbl_extend("force", opts, { desc = "DAP Test Method" }))
      map("n", "<leader>dtc", function()
        dap_python.test_class()
      end, vim.tbl_extend("force", opts, { desc = "DAP Test Class" }))
    end,
  },
}
