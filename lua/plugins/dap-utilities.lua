return {
    "mfussenegger/nvim-dap",
    -- "mfussenegger/nvim-dap-python",
    -- NOTE: And you can specify dependencies as well
    dependencies = {
        -- Creates a beautiful debugger UI
        "rcarriga/nvim-dap-ui",

        -- Required dependency for nvim-dap-ui
        "nvim-neotest/nvim-nio",

        -- Installs the debug adapters for you
        "mason-org/mason.nvim",
        "jay-babu/mason-nvim-dap.nvim",

        -- Add your own debuggers here
    },
    keys = {
        -- Basic debugging keymaps, feel free to change to your liking!
        {
            "<F5>",
            function()
                require("dap").continue()
            end,
            desc = "Debug: Start/Continue",
        },
        {
            "<F6>",
            function()
                require("dap").terminate()
            end,
            desc = "Debug: Stop",
        },
        {
            "<F1>",
            function()
                require("dap").step_into()
            end,
            desc = "Debug: Step Into",
        },
        {
            "<F2>",
            function()
                require("dap").step_over()
            end,
            desc = "Debug: Step Over",
        },
        {
            "<F3>",
            function()
                require("dap").step_out()
            end,
            desc = "Debug: Step Out",
        },
        {
            "<leader>b",
            function()
                require("persistent-breakpoints.api").toggle_breakpoint()
            end,
            desc = "Debug: Toggle Breakpoint",
        },
        {
            "<leader>B",
            function()
                require("persistent-breakpoints.api").set_conditional_breakpoint()
            end,
            desc = "Debug: Set Breakpoint",
        },
        {
            "<leader>bl",
            function()
                require("dap").list_breakpoints()
                vim.cmd.copen()
            end,
            desc = "Debug: List breakpoints",
        },
        {
            "<leader>bc",
            function()
                require("dap").clear_all_breakpoints()
            end,
            desc = "Debug: Clear all breakpoints",
        },
        -- Toggle to see last session result. Without this, you can"t see session output in case of unhandled exception.
        {
            "<F7>",
            function()
                require("dapui").toggle()
            end,
            desc = "Debug: See last session result.",
        },
        {
            "<F4>",
            function()
                require("dap").run_to_cursor()
            end,
            desc = "Debug: Run to cursor.",
        },
        {
            "<F9>",
            function()
                require("dap").up()
            end,
            desc = "Debug: Go up in the stack.",
        },
        {
            "<F10>",
            function()
                require("dap").down()
            end,
            desc = "Debug: Go down in the stack.",
        },
        {
            "<leader>wa",
            function()
                require("dapui").elements.watches.add()
            end,
            mode = { "n", "v" },
            desc = "Debug: Add expression under cursor (or selection) to watches.",
        },
        {
            "<leader>wp",
            function()
                require("dapui").eval()
            end,
            mode = { "n", "v" },
            desc = "Debug: Show value of expression under cursor (or selection) in a floating window.",
        },
    },
    config = function()
        local dap = require("dap")
        local dapui = require("dapui")

        require("mason-nvim-dap").setup {
            -- Makes a best effort to setup the various debuggers with
            -- reasonable debug configurations
            automatic_installation = true,

            -- You can provide additional configuration to the handlers,
            -- see mason-nvim-dap README for more information
            handlers = {},

            ensure_installed = {
                -- Update this to ensure that you have the debuggers for the langs you want
                "codelldb", "gdb"
            },
        }

        -- 2. Configure the Adapter (codelldb)
        -- This tells nvim-dap how to talk to the debugger
        dap.adapters.codelldb = {
            type = "server",
            port = "${port}",
            executable = {
                -- POINT THIS TO YOUR MASO INSTALL PATH
                -- usually: ~/.local/share/nvim/mason/bin/codelldb
                command = vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "bin", "codelldb"),
                args = { "--port", "${port}" },
            },
        }

        dap.adapters.gdb = {
            type = "executable",
            command = "gdb",
            args = { "--interpreter=dap", "--eval-command", "set print pretty on" },
        }

        -- 3. Configure the Launch Configurations
        -- This tells nvim-dap how to launch your specific C++ executable
        dap.configurations.cpp = {
            {
                name = "Launch with codelldb",
                type = "codelldb",
                request = "launch",
                program = function()
                    -- Ask for the executable path (defaults to current file name without extension)
                    return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
                end,
                cwd = "${workspaceFolder}",
                stopOnEntry = false,
            },
            {
              name = "Launch with GDB",
              type = "gdb",
              request = "launch",
              program = function()
                return vim.fn.input('Path to executable: ', vim.fn.getcwd() .. '/', 'file')
              end,
              args = {}, -- provide arguments if needed
              cwd = "${workspaceFolder}",
              stopAtBeginningOfMainSubprogram = false,
            },
        }

        -- Reuse the C++ config for C and Rust
        dap.configurations.c = dap.configurations.cpp
        -- dap.configurations.rust = dap.configurations.cpp

        -- 4. Setup the UI
        -- Same layouts as the dap-ui defaults, with the sizes kept in variables so the auto-resize below can restore them
        local sidebar_width = 40
        local tray_height = 10

        dapui.setup {
            layouts = {
                {
                    elements = {
                        { id = "scopes", size = 0.25 },
                        { id = "breakpoints", size = 0.25 },
                        { id = "stacks", size = 0.25 },
                        { id = "watches", size = 0.25 },
                    },
                    size = sidebar_width,
                    position = "left",
                },
                {
                    elements = { "repl", "console" },
                    size = tray_height,
                    position = "bottom",
                },
            },
        }

        -- Enlarge the dap-ui windows while the cursor is in them (up to half the screen),
        -- and restore their original size when the cursor goes back to the code
        local sidebar_filetypes = {
            dapui_scopes = true,
            dapui_breakpoints = true,
            dapui_stacks = true,
            dapui_watches = true,
        }
        local tray_filetypes = {
            ["dap-repl"] = true,
            dapui_console = true,
        }

        -- Returns a window of the current tab whose buffer has one of the given filetypes
        local function find_window(filetypes)
            for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
                if filetypes[vim.bo[vim.api.nvim_win_get_buf(win)].filetype] then
                    return win
                end
            end

            return nil
        end

        -- The sidebar windows are stacked in one column, so setting the width of one sets the whole column
        local function resize_sidebar(width)
            local win = find_window(sidebar_filetypes)

            if win then
                vim.api.nvim_win_set_width(win, width)
            end
        end

        -- The tray windows sit side by side in one row, so setting the height of one sets the whole row
        local function resize_tray(height)
            local win = find_window(tray_filetypes)

            if win then
                vim.api.nvim_win_set_height(win, height)
            end
        end

        vim.api.nvim_create_autocmd("WinEnter", {
            group = vim.api.nvim_create_augroup("DapUiAutoResize", { clear = true }),
            callback = function()
                -- Leave the sizes alone for floating windows, e.g. the one opened by dapui.eval()
                if vim.api.nvim_win_get_config(0).relative ~= "" then
                    return
                end

                local filetype = vim.bo.filetype

                if sidebar_filetypes[filetype] then
                    resize_tray(tray_height)
                    resize_sidebar(math.floor(vim.o.columns / 2))
                elseif tray_filetypes[filetype] then
                    resize_sidebar(sidebar_width)
                    resize_tray(math.floor(vim.o.lines / 2))
                else
                    resize_sidebar(sidebar_width)
                    resize_tray(tray_height)
                end
            end,
        })

        -- Auto-open/close the UI when debugging starts/ends
        dap.listeners.before.attach.dapui_config = function()
            dapui.open()
        end
        dap.listeners.before.launch.dapui_config = function()
            dapui.open()
        end
        dap.listeners.before.event_terminated.dapui_config = function()
            dapui.close()
        end
        dap.listeners.before.event_exited.dapui_config = function()
            dapui.close()
        end

        -- Dap UI setup
        -- For more information, see |:help nvim-dap-ui|

        -- Change breakpoint icons
        -- vim.api.nvim_set_hl(0, "DapBreak", { fg = "#e51400" })
        -- vim.api.nvim_set_hl(0, "DapStop", { fg = "#ffcc00" })
        -- local breakpoint_icons = vim.g.have_nerd_font
        --     and { Breakpoint = "", BreakpointCondition = "", BreakpointRejected = "", LogPoint = "", Stopped = "" }
        --   or { Breakpoint = "●", BreakpointCondition = "⊜", BreakpointRejected = "⊘", LogPoint = "◆", Stopped = "⭔" }
        -- for type, icon in pairs(breakpoint_icons) do
        --   local tp = "Dap" .. type
        --   local hl = (type == "Stopped") and "DapStop" or "DapBreak"
        --   vim.fn.sign_define(tp, { text = icon, texthl = hl, numhl = hl })
        -- end

        dap.listeners.after.event_initialized["dapui_config"] = dapui.open
        dap.listeners.before.event_terminated["dapui_config"] = dapui.close
        dap.listeners.before.event_exited["dapui_config"] = dapui.close
    end,
}

