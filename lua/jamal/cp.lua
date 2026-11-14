-- Competitive programming: drive E:\projects\cp\cp.py from inside Neovim.
--   <leader>ct  save + test the current problem against its samples
--   <leader>cf  same, with the fast (-O2) build
--   <leader>cr  save + run it with your own input (Ctrl+Z then Enter to finish typing)
--   <leader>cs  stress test: compare sol.cpp with brute.cpp on random inputs from gen.py
--   <leader>cn  start a new problem (asks for the id) and open its sol.cpp
--   <leader>cd  tick the current problem off in the vault roadmap (asks solo/sketch/editorial)
-- Output opens in a split at the bottom; press q there to close it.

local CP_ROOT = "E:/projects/cp"
local CP_PY = CP_ROOT .. "/cp.py"

-- The problem id is the folder name when editing problems/<id>/sol.cpp; nil otherwise
-- (then cp.py falls back to the problem you edited most recently).
local function current_problem()
    local path = vim.fn.expand("%:p"):gsub("\\", "/")
    return path:match("/projects/cp/problems/([^/]+)/")
end

local term_buf = nil

local function run_in_split(args, interactive)
    if vim.bo.modified and vim.bo.buftype == "" then
        vim.cmd("write")
    end
    -- Reuse one output split instead of stacking them.
    if term_buf and vim.api.nvim_buf_is_valid(term_buf) then
        vim.api.nvim_buf_delete(term_buf, { force = true })
    end
    vim.cmd("botright 15split")
    vim.cmd("enew")
    term_buf = vim.api.nvim_get_current_buf()
    vim.fn.jobstart(vim.list_extend({ "py", CP_PY }, args), { term = true, cwd = CP_ROOT })
    vim.bo[term_buf].bufhidden = "wipe"
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = term_buf, desc = "Close CP output" })
    if interactive then
        vim.cmd("startinsert")       -- so you can type input straight away
    else
        vim.cmd("wincmd p")          -- stay in your code; the results show below
    end
end

local function with_problem(args)
    local id = current_problem()
    if id then table.insert(args, 2, id) end
    return args
end

vim.keymap.set("n", "<leader>ct", function()
    run_in_split(with_problem({ "test" }))
end, { desc = "CP: test against samples" })

vim.keymap.set("n", "<leader>cf", function()
    run_in_split(with_problem({ "test", "--fast" }))
end, { desc = "CP: test (fast build)" })

vim.keymap.set("n", "<leader>cr", function()
    run_in_split(with_problem({ "run" }), true)
end, { desc = "CP: run with your own input" })

vim.keymap.set("n", "<leader>cs", function()
    run_in_split(with_problem({ "stress" }))
end, { desc = "CP: stress test against brute.cpp" })

vim.keymap.set("n", "<leader>cn", function()
    vim.ui.input({ prompt = "Problem id (e.g. abc204_b): " }, function(id)
        if not id or id == "" then return end
        local out = vim.fn.system({ "py", CP_PY, "new", id })
        vim.notify((out:gsub("\27%[[%d;]*m", "")), vim.log.levels.INFO)   -- strip colour codes
        vim.cmd("edit " .. CP_ROOT .. "/problems/" .. id .. "/sol.cpp")
    end)
end, { desc = "CP: new problem" })

vim.keymap.set("n", "<leader>cd", function()
    local id = current_problem()
    if not id then
        vim.notify("Open a problem's sol.cpp first", vim.log.levels.WARN)
        return
    end
    vim.ui.select({ "solo", "sketch", "editorial" }, { prompt = "How did you solve " .. id .. "?" },
        function(how)
            if how then run_in_split({ "done", id, how }) end
        end)
end, { desc = "CP: tick problem in the roadmap" })
