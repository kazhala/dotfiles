vim.g.mapleader = ' '
vim.g.maplocalleader = '\\'

local window = require('lib.window')
local visual_star = require('lib.visual_star')
local codelink = require('lib.codelink')
local qf = require('lib.qf')
local snippets = require('lib.snippets')

vim.keymap.set('n', 'Q', 'q', { noremap = true })

vim.keymap.set('x', 'Y', '"*y')
vim.keymap.set('n', 'n', 'nzz')
vim.keymap.set('n', '<leader>n', '<CMD>noh<CR>', { silent = true, desc = 'Clear search highlight' })
vim.keymap.set('n', '<C-]>', '<C-^>')
vim.keymap.set('n', 'gV', '`[v`]', { desc = 'Select last changed text' })
vim.keymap.set('x', 'J', ":m '>+1<CR>gv=gv", { silent = true })
vim.keymap.set('x', 'K', ":m '<-2<CR>gv=gv", { silent = true })
vim.keymap.set('n', '<C-e>', '3<C-e>')
vim.keymap.set('n', '<C-y>', '3<C-y>')

-- visual star search
vim.keymap.set('x', '*', function()
  visual_star.star()
  vim.fn.feedkeys('\27/' .. vim.fn.getreg('/') .. '\r', 'n')
end)
vim.keymap.set('x', '<leader>rs', function()
  visual_star.star()
  vim.fn.feedkeys('\27/' .. vim.fn.getreg('/') .. '\rNcgn', 'n')
end, { desc = 'Replace selection, . repeats' })
vim.keymap.set('n', '<leader>rs', '*Ncgn', { desc = 'Replace word, . repeats' })

-- jump large counts to jumplist
vim.keymap.set('n', 'k', [[(v:count > 1 ? "m'" . v:count : '') . 'k']], { expr = true })
vim.keymap.set('n', 'j', [[(v:count > 1 ? "m'" . v:count : '') . 'j']], { expr = true })

-- window resize
vim.keymap.set('n', '<M-k>', function()
  window.resize('up', 2)
end)
vim.keymap.set('n', '<M-j>', function()
  window.resize('down', 2)
end)
vim.keymap.set('n', '<M-l>', function()
  window.resize('right', 2)
end)
vim.keymap.set('n', '<M-h>', function()
  window.resize('left', 2)
end)

-- codelink
vim.keymap.set('n', '<leader>go', function()
  codelink.open({ platform = 'github', line = true })
end, { desc = 'Open on GitHub' })
vim.keymap.set('n', '<leader>gb', function()
  codelink.open({ platform = 'github', branch = vim.fn.input('Branch: ', '') })
end, { desc = 'Open on GitHub, pick branch' })
vim.keymap.set('n', '<leader>gs', function()
  codelink.open({ platform = 'sourcegraph', line = true })
end, { desc = 'Open on Sourcegraph' })
vim.keymap.set('n', '<leader>gc', codelink.copy_relative_path, { desc = 'Copy relative path' })

-- LSP
vim.keymap.set('n', 'K', function()
  vim.lsp.buf.hover({ border = vim.g.floating_window_border })
end, { silent = true, desc = 'Hover' })
vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { silent = true, desc = 'Go to definition' })
vim.keymap.set({ 'n', 'x' }, '<leader>fa', vim.lsp.buf.code_action, { silent = true, desc = 'Code actions' })
vim.keymap.set('n', '<leader>fb', vim.diagnostic.setloclist, { silent = true, desc = 'Buffer diagnostics' })
vim.keymap.set('n', '<leader>fn', vim.diagnostic.setqflist, { silent = true, desc = 'All diagnostics' })
vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, { silent = true, desc = 'Rename' })
vim.keymap.set('n', '<leader>ce', '<cmd>lsp restart<cr>', { silent = true, desc = 'Restart LSP' })
vim.keymap.set('n', ']g', function()
  vim.diagnostic.jump({ count = 1 })
end, { silent = true, desc = 'Next diagnostic' })
vim.keymap.set('n', '[g', function()
  vim.diagnostic.jump({ count = -1 })
end, { silent = true, desc = 'Prev diagnostic' })

-- snippets
vim.keymap.set({ 'i', 's' }, '<C-l>', snippets.expand_or_jump, { desc = 'Expand snippet or jump forward' })
vim.keymap.set({ 'i', 's' }, '<C-h>', snippets.jump_back, { desc = 'Jump back in snippet' })

-- quickfix
vim.keymap.set('n', '<leader>dd', qf.toggle_qf, { silent = true, desc = 'Toggle quickfix' })
