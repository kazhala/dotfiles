return {
  'romgrk/barbar.nvim',
  event = { 'BufReadPre', 'BufNewFile', 'BufWritePre' },
  dependencies = { 'nvim-tree/nvim-web-devicons' },
  config = function()
    require('barbar').setup({
      exclude_ft = { 'qf' },
      icons = {
        button = false,
        diagnostics = {
          [vim.diagnostic.severity.ERROR] = { enabled = true },
          [vim.diagnostic.severity.WARN] = { enabled = true },
          [vim.diagnostic.severity.INFO] = { enabled = false },
          [vim.diagnostic.severity.HINT] = { enabled = false },
        },
      },
    })

    vim.keymap.set('n', '<S-l>', '<CMD>BufferNext<CR>', { silent = true, desc = 'Next buffer' })
    vim.keymap.set('n', '<S-h>', '<CMD>BufferPrevious<CR>', { silent = true, desc = 'Prev buffer' })
    vim.keymap.set('n', ']b', '<CMD>BufferMoveNext<CR>', { silent = true, desc = 'Move buffer right' })
    vim.keymap.set('n', '[b', '<CMD>BufferMovePrevious<CR>', { silent = true, desc = 'Move buffer left' })
    vim.keymap.set('n', '<C-s>', '<CMD>BufferPick<CR>', { silent = true, desc = 'Pick buffer to open' })
    vim.keymap.set('n', '<leader>ts', '<CMD>BufferPickDelete<CR>', { silent = true, desc = 'Pick buffer to close' })
    vim.keymap.set(
      'n',
      '<leader>to',
      '<CMD>BufferCloseAllButCurrent<CR>',
      { silent = true, desc = 'Close other buffers' }
    )
    vim.keymap.set('n', '<leader>tc', '<CMD>BufferClose<CR>', { silent = true, desc = 'Close buffer' })
    vim.keymap.set(
      'n',
      '<leader>th',
      '<CMD>BufferCloseAllButVisible<CR>',
      { silent = true, desc = 'Close hidden buffers' }
    )
    vim.keymap.set('n', 'gs', '<CMD>BufferOrderByDirectory<CR>', { silent = true, desc = 'Sort buffers by directory' })
  end,
}
