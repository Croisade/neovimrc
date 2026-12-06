return {
    "kevinhwang91/nvim-ufo",
    dependencies = {
        "kevinhwang91/promise-async",
        "nvim-treesitter/nvim-treesitter",
    },
    event = "BufReadPost",
    config = function()
        -- ufo only takes two providers, so with { "lsp", "treesitter" } a treesitter
        -- failure has nothing behind it and surfaces as UnhandledPromiseRejection.
        -- This chains lsp -> treesitter -> indent, and indent never fails.
        local function lsp_ts_indent(bufnr)
            local ufo = require("ufo")
            local function fallback_to(provider)
                return function(err)
                    if type(err) == "string" and err:match("UfoFallbackException") then
                        return ufo.getFolds(bufnr, provider)
                    end
                    return require("promise").reject(err)
                end
            end
            return ufo.getFolds(bufnr, "lsp")
                :catch(fallback_to("treesitter"))
                :catch(fallback_to("indent"))
        end

        require("ufo").setup({
            provider_selector = function(bufnr, filetype, buftype)
                -- Special/scratch buffers (e.g. harpoon's quick-menu popup, nofile,
                -- prompt, etc.) have no real content to fold and no LSP/TS parser
                -- attached; ufo's own providers throw UfoFallbackException here with
                -- no further fallback, surfacing as an unhandled promise rejection.
                -- Let vim's default folding handle these instead.
                if buftype ~= "" then
                    return ""
                end
                if filetype == "html" then
                    return { "indent" } -- skip TS for some filetypes if you want
                end
                -- Priority: LSP -> Treesitter -> indent
                return lsp_ts_indent
            end,
        })
    end,
}
