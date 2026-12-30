return {
  'lewis6991/gitsigns.nvim',
  event = { 'BufReadPre', 'BufNewFile', 'BufWritePre' },
  config = function()
    local gs = require('gitsigns')

    gs.setup({
      signs = {
        add = { text = '┃' },
        change = { text = '┃' },
        delete = { text = '┃' },
        topdelete = { text = '┃' },
        changedelete = { text = '┃' },
      },
      preview_config = {
        border = vim.g.floating_window_border,
      },
    })

    vim.keymap.set('n', ']h', function()
      if vim.wo.diff then
        vim.cmd.normal({ ']c', bang = true })
      else
        gs.nav_hunk('next')
      end
    end, { desc = 'Next change' })
    vim.keymap.set('n', '[h', function()
      if vim.wo.diff then
        vim.cmd.normal({ '[c', bang = true })
      else
        gs.nav_hunk('prev')
      end
    end, { desc = 'Previous change' })

    vim.keymap.set({ 'n', 'x' }, '<leader>hs', ':Gitsigns stage_hunk<CR>', { desc = 'Stage or unstage change' })
    vim.keymap.set({ 'n', 'x' }, '<leader>hr', ':Gitsigns reset_hunk<CR>', { desc = 'Reset change' })
    vim.keymap.set('n', '<leader>hR', gs.reset_buffer, { desc = 'Reset file' })
    vim.keymap.set('n', '<leader>hp', gs.preview_hunk, { desc = 'Preview change' })
    vim.keymap.set('n', '<leader>hh', gs.refresh, { desc = 'Refresh change marks' })

    vim.keymap.set({ 'o', 'x' }, 'ih', ':<C-U>Gitsigns select_hunk<CR>', { desc = 'Change' })
  end,
}
