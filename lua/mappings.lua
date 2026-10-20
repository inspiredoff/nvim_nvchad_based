require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")
map("n", "q", ":close<CR>", { noremap = true, silent = true })
map("n", "<leader>ca", ":lua vim.lsp.buf.code_action()<CR>", { noremap = true, silent = true })

map("n", "<leader>tp", function()
  require("triforce").show_profile()
end)

map("i", "<C-P>", function()
  vim.lsp.buf.signature_help()
end, { noremap = true, silent = true })

map("n", "<leader>k", function()
  vim.lsp.buf.hover()
  vim.lsp.buf.document_highlight()
end)

--Neogit
map("n", "<leader>gr", "<Cmd>Neogit<CR>", { desc = " Neogit" })
map("n", "<leader>gN", "<Cmd>Neogit cwd=%:p:h<CR>", { desc = " Neogit (dir of current file)" })
map("n", "<leader>gD", "<Cmd>DiffviewFileHistory %<CR>", { desc = " file history (diffview)" })
map("n", "<leader>gm", "<Cmd>:lua require('gitlab').choose_merge_request()<CR>", { desc = " choose_merge_request" })

--Neotest
map("n", "<leader>Tm", "<Cmd>:!sh /home/inspiredoff/.config/nvim/lua/scripts.sh<CR>", { desc = "commit migration" })
map("n", "<leader>Tr", "<Cmd>:lua require('neotest').run.run(vim.fn.expand('%'))<CR>", { desc = "Run Test" })
map("n", "<leader>Ts", "<Cmd>:lua require('neotest').summary.toggle()<CR>", { desc = "run summary" })
map("n", "<leader>To", "<Cmd>:lua require('neotest').output_panel.open()<CR>", { desc = "run output_panel" })


-- You may want these if you use the opinionated `<C-a>` and `<C-x>` keymaps above — otherwise consider `<leader>o…` (and remove terminal mode from the `toggle` keymap)
map("n", "+", "<C-a>", { desc = "Increment under cursor", noremap = true })
map("n", "-", "<C-x>", { desc = "Decrement under cursor", noremap = true })

map("v", "gl", function() require("custom.python_logger").insert_python_log_variable() end, {desc = "logging"} )
map("n", "gl", function() require("custom.python_logger").log_variable_under_cursor() end, {desc = "logging"} )
map("n", "gL", function() require("custom.python_logger").reset_count() end, {desc = "reset log counter"} )

map("n", "<leader>gb", function() require("gitsigns").blame_line({ full = true }) end, { desc = "Git blame line" })
map("n", "<leader>gB", function() require("gitsigns").toggle_current_line_blame() end, { desc = "Git toggle virtual blame" })
map("n", "<leader>gp", function() require("gitsigns").preview_hunk() end, { desc = "Git preview hunk" })
map("n", "<leader>gR", function() require("gitsigns").reset_buffer() end, { desc = "Git reset buffer" })
map("n", "<leader>gs", function() require("gitsigns").stage_hunk() end, { desc = "Git stage hunk" })
map("n", "<leader>gS", function() require("gitsigns").stage_buffer() end, { desc = "Git stage buffer" })
map("n", "<leader>gu", function() require("gitsigns").undo_stage_hunk() end, { desc = "Git undo stage hunk" })
map("n", "<leader>gd", function() require("gitsigns").diffthis() end, { desc = "Git diff this" })
map("n", "]h", function() require("gitsigns").nav_hunk("next") end, { desc = "Next hunk" })
map("n", "[h", function() require("gitsigns").nav_hunk("prev") end, { desc = "Prev hunk" })

