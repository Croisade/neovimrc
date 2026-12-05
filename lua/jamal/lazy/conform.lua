return {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    config = function ()
         require("conform").setup({
            format_on_save = function(bufnr)
                -- C/C++: don't format code that doesn't compile. Formatting a missing `;` joins
                -- the broken line onto the next one, which hides the mistake instead of making you
                -- fix it. Fix the errors, save again, and it formats.
                local ft = vim.bo[bufnr].filetype
                if ft == "cpp" or ft == "c" then
                    local errors = vim.diagnostic.get(bufnr, { severity = vim.diagnostic.severity.ERROR })
                    if #errors > 0 then
                        vim.notify("Not formatted: fix the errors first (]d to jump)", vim.log.levels.WARN)
                        return nil
                    end
                end
                return { timeout_ms = 1000, lsp_fallback = true }
            end,
            formatters_by_ft = {
                typescript = { "prettier", "eslint_d" },
                typescriptreact = { "prettier", "eslint_d" },
                javascript = { "prettier", "eslint_d" },
                javascriptreact = { "prettier", "eslint_d" },
                json = { "prettier" },
                markdown = { "prettier" },
                python = { "ruff_format" },
                -- c/cpp: no entry on purpose; lsp_fallback uses clangd, which reads .clang-format
            },
        })
    end

}
