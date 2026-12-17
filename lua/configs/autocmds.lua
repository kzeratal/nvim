-- kernel C: enforce tab-based indentation per Documentation/process/coding-style.rst
vim.api.nvim_create_autocmd("FileType", {
    pattern = { "c", "cpp" },
    callback = function()
        vim.opt_local.tabstop = 8
        vim.opt_local.shiftwidth = 8
        vim.opt_local.expandtab = false
    end,
})
vim.api.nvim_create_autocmd("FileType", {
    pattern = "netrw",
    callback = function(args)
        vim.opt_local.scrolloff = 0
        vim.keymap.set("n", "-", function()
            local up = vim.keycode("<Plug>NetrwBrowseUpDir")
            local center = vim.keycode("<Cmd>normal! zz<CR>")

            vim.api.nvim_feedkeys(up .. center, "m", false)
        end, { buffer = args.buf, silent = true })
    end,
})

local function center_cursor()
    -- Center the cursor's screen row, not the whole wrapped line like zz.
    local middle_row = math.ceil(vim.api.nvim_win_get_height(0) / 2)
    local screen_delta = vim.fn.winline() - middle_row
    if screen_delta ~= 0 then
        local scroll = vim.keycode(screen_delta > 0 and "<C-e>" or "<C-y>")
        vim.cmd.normal({ args = { math.abs(screen_delta) .. scroll }, bang = true })
    end
end

vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
    desc = "Center the cursor in editing windows and netrw",
    callback = function(args)
        if vim.bo.buftype ~= "" and vim.bo.filetype ~= "netrw" then
            return
        end
        if vim.wo.previewwindow or vim.wo.scrollbind or vim.api.nvim_win_get_config(0).relative ~= "" then
            return
        end

        if vim.fn.foldclosed(".") == -1 then
            center_cursor()
            return
        end

        -- Search mappings run zv after CursorMoved, changing the visible rows.
        local win = vim.api.nvim_get_current_win()
        vim.schedule(function()
            if vim.api.nvim_get_current_win() == win and vim.api.nvim_get_current_buf() == args.buf then
                center_cursor()
            end
        end)
    end,
})

vim.api.nvim_create_autocmd("TextYankPost", {
    desc = "Center the cursor after yanking",
    callback = function()
        if vim.v.event.operator == "y" then
            vim.cmd("normal! zz")
        end
    end,
})
