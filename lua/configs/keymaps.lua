vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

vim.keymap.set("n", "<leader>pv", vim.cmd.Ex)

vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

local vertical_motions = {
    j = "j",
    k = "k",
    ["<Down>"] = "j",
    ["<Up>"] = "k",
}

for key, motion in pairs(vertical_motions) do
    vim.keymap.set({ "n", "x" }, key, function()
        return vim.v.count == 0 and "g" .. motion or motion
    end, { expr = true, silent = true })
end

vim.keymap.set("n", "n", "nzv", { silent = true })
vim.keymap.set("n", "N", "Nzv", { silent = true })
vim.keymap.set("n", "*", "*zv", { silent = true })
vim.keymap.set("n", "#", "#zv", { silent = true })

vim.keymap.set("c", "<CR>", function()
    local cmd_type = vim.fn.getcmdtype()
    if cmd_type == "/" or cmd_type == "?" then
        return "<CR><Cmd>normal! zv<CR>"
    end
    return "<CR>"
end, { expr = true })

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
