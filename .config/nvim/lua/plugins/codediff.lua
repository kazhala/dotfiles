-- The diff view behind review.nvim, see review.lua for the keys
return {
  'esmuellert/codediff.nvim',
  cmd = 'CodeDiff',
  config = function()
    require('codediff').setup({
      keymaps = {
        -- same keys as gitsigns, whose own ]h only finds uncommitted changes
        view = { next_hunk = { ']c', ']h' }, prev_hunk = { '[c', '[h' } },
      },
    })

    -- the diff opens in its own tabpage, so the empty buffer from a plain `nvim` stays behind
    -- it. hide that buffer from the bufferline
    vim.api.nvim_create_autocmd('User', {
      group = vim.api.nvim_create_augroup('CodeDiffEmptyBuffer', { clear = true }),
      pattern = 'CodeDiffOpen',
      callback = function()
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
          if vim.bo[buf].buflisted and require('lib.buffer').is_empty(buf) then
            vim.bo[buf].buflisted = false
          end
        end
      end,
    })
  end,
}
