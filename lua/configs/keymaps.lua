vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

vim.keymap.set("n", "<leader>pv", vim.cmd.Ex)

vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

local function move_and_center(motion)
    local count = vim.v.count
    local keys = count == 0 and "g" .. motion or count .. motion
    vim.cmd.normal({ args = { keys }, bang = true })

    local middle_row = math.ceil(vim.api.nvim_win_get_height(0) / 2)
    local screen_delta = vim.fn.winline() - middle_row
    if screen_delta ~= 0 then
        local scroll = vim.keycode(screen_delta > 0 and "<C-e>" or "<C-y>")
        vim.cmd.normal({ args = { math.abs(screen_delta) .. scroll }, bang = true })
    end
end

local center_motions = {
    j = "j",
    k = "k",
    ["<Down>"] = "j",
    ["<Up>"] = "k",
}

for key, motion in pairs(center_motions) do
    vim.keymap.set({ "n", "x" }, key, function()
        move_and_center(motion)
    end, { silent = true })
end

vim.keymap.set({ "n", "x" }, "G", "Gzz", { silent = true })
vim.keymap.set("n", "n", "nzzzv", { silent = true })
vim.keymap.set("n", "N", "Nzzzv", { silent = true })
vim.keymap.set("n", "*", "*zzzv", { silent = true })
vim.keymap.set("n", "#", "#zzzv", { silent = true })

vim.keymap.set("c", "<CR>", function()
    local cmd_type = vim.fn.getcmdtype()
    if cmd_type == "/" or cmd_type == "?" then
        return "<CR><Cmd>normal! zzzv<CR>"
    end
    if cmd_type == ":" and vim.fn.getcmdline():match("^%s*%d+%s*$") then
        return "<CR><Cmd>normal! zz<CR>"
    end
    return "<CR>"
end, { expr = true })

vim.keymap.set({ "n", "x" }, "<C-d>", "<C-d>zz", { silent = true })
vim.keymap.set({ "n", "x" }, "<C-u>", "<C-u>zz", { silent = true })

vim.keymap.set("x", "<", "<gv")
vim.keymap.set("x", ">", ">gv")
vim.keymap.set("x", "J", ":m '>+1<CR>gv")
vim.keymap.set("x", "K", ":m '<-2<CR>gv")

local function goto_enclosing(types)
    local node = vim.treesitter.get_node()

    while node do
        if types[node:type()] then
            local row, col = node:range()
            vim.cmd("normal! m'")
            vim.api.nvim_win_set_cursor(0, { row + 1, col })
            vim.cmd("normal! zz")
            return
        end
        node = node:parent()
    end

    vim.notify("No enclosing definition found")
end

vim.keymap.set("n", "<leader>fh", function()
    goto_enclosing({ function_definition = true })
end)

vim.keymap.set("n", "<leader>ch", function()
    goto_enclosing({
        class_definition = true,
        class_specifier = true,
        struct_specifier = true,
    })
end)
