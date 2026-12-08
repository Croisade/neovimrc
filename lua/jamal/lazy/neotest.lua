return {
    "nvim-neotest/neotest",
    dependencies = {
        "nvim-neotest/nvim-nio",
        "nvim-lua/plenary.nvim",
        "nvim-treesitter/nvim-treesitter",
        "nvim-neotest/neotest-python",
    },
    keys = {
        { "<leader>tt", function() require("neotest").run.run() end, desc = "Test: nearest" },
        { "<leader>tf", function() require("neotest").run.run(vim.fn.expand("%")) end, desc = "Test: file" },
        { "<leader>ts", function() require("neotest").summary.toggle() end, desc = "Test: summary" },
        { "<leader>to", function() require("neotest").output.open({ enter = true }) end, desc = "Test: output" },
    },
    config = function()
        local python = require("neotest-python")({
            runner = "pytest",
            -- The adapter looks for bin/python, which doesn't exist on Windows,
            -- so point it at the project's .venv directly.
            python = function()
                local venv = vim.fn.getcwd() .. "/.venv/Scripts/python.exe"
                if vim.fn.executable(venv) == 1 then
                    return venv
                end
                return "python"
            end,
        })
        -- The adapter only treats a folder as a project if it has pyproject.toml,
        -- setup.cfg, pytest.ini, etc. Small projects often have none of those.
        python.root = require("neotest.lib").files.match_root_pattern(
            "pyproject.toml", "setup.cfg", "pytest.ini", "setup.py", "requirements.txt", ".git"
        )

        require("neotest").setup({ adapters = { python } })
    end,
}
