-- contains plugins and their configuration

local M = {}

if vim.env.NEOVIM_NO_PLUGINS then
    return M
end

local plugins = {
    {
        src = "https://github.com/lewis6991/gitsigns.nvim",
        version = "a462f416e2ce4744531c6256252dee99a7d34a83", -- v2.1.0
        data = {
            signs = {
                add          = { text = '+' },
                change       = { text = '~' },
                changedelete = { text = '~' },
                delete       = { text = '-' },
                topdelete    = { text = '=' },
                untracked    = { text = 'u' },
            },

            init = function(data)
                local gitsigns = require("gitsigns")
                local cmd = vim.api.nvim_create_user_command
                local map = vim.keymap.set

                gitsigns.setup {
                    signs = data.signs,
                    signs_staged = data.signs,
                    on_attach = data.on_attach,
                }

                cmd("GitResetBuffer", gitsigns.reset_buffer, { desc = "Git reset buffer" })
                cmd("GitStageBuffer", gitsigns.stage_buffer, { desc = "Git stage all hunks in buffer" })
                cmd("GitDiff", gitsigns.diffthis, { desc = "Git diffthis but gitsigns" }) -- TODO argument for revision
            end,

            on_attach = function(bufnr)
                local gitsigns = require("gitsigns")

                local function map(mode, l, r, opts)
                    opts = opts or {}
                    opts.buffer = bufnr
                    vim.keymap.set(mode, l, r, opts)
                end

                map("n", '<leader>tgd', gitsigns.toggle_deleted, { desc = "Git toggle deleted preview" })
                map('n', '<leader>tgw', gitsigns.toggle_word_diff, { desc = "Git toggle word diff" })
                map("n", '<leader>tgD', gitsigns.detach, { desc = "Git disable for current buffer" })

                -- Navigation
                map('n', ']c', function()
                    if vim.wo.diff then
                        vim.cmd.normal({ vim.v.count1 .. ']c', bang = true })
                    else
                        gitsigns.nav_hunk('next')
                    end
                end)

                map('n', '[c', function()
                    if vim.wo.diff then
                        vim.cmd.normal({ vim.v.count1 .. '[c', bang = true })
                    else
                        gitsigns.nav_hunk('prev')
                    end
                end)

                -- Actions
                map('n', '<leader>hs', gitsigns.stage_hunk, { desc = "Git stage hunk" })
                map('v', '<leader>hs', function()
                    gitsigns.stage_hunk({ vim.fn.line('.'), vim.fn.line('v') })
                end, { desc = "Git stage hunk(s)" })

                map('n', '<leader>hu', gitsigns.undo_stage_hunk, { desc = "Git undo stage hunk" })
                map('v', '<leader>hu', function()
                    gitsigns.undo_stage_hunk({ vim.fn.line('.'), vim.fn.line('v') })
                end, { desc = "Git undo stage hunk(s)" })

                -- TODO reset hunk does not work on multiple hunks but `gitsigns reset_hunk` does??
                -- reset is potentionally dangerous so capital Rrrr
                map('n', '<leader>hR', gitsigns.reset_hunk, { desc = "Git reset hunk" })
                map('v', '<leader>hR', function()
                    gitsigns.reset_hunk({ vim.fn.line('.'), vim.fn.line('v') })
                end, { desc = "Git reset hunk(s)" })

                map('n', '<leader>hp', gitsigns.preview_hunk)
                map('n', '<leader>hi', gitsigns.preview_hunk_inline)

                map('n', '<leader>hb', function() gitsigns.blame_line({ full = true }) end)

                map({'o', 'x'}, 'ih', gitsigns.select_hunk)
            end,
        },
    },
}

-- filter out disabled plugins
vim.pack.add(vim.tbl_filter(function(x)
    return (x["data"] or {}).disabled ~= true
end, plugins))

-- TODO pcall the init so if it fails other things still run?
-- automatically call init function for each plugin
for _, plugin in ipairs(vim.pack.get()) do
    local data = plugin.spec.data or {}

    if data.disabled ~= true then
        if data.init then
            data.init(data)
        end
    end
end

return M
