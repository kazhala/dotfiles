return {
  'nvim-mini/mini.clue',
  -- has to be ready before the first key is pressed
  event = 'VeryLazy',
  config = function()
    local clue = require('mini.clue')

    clue.setup({
      -- keys that open the popup after a pause
      triggers = {
        { mode = { 'n', 'x' }, keys = '<Leader>' },
        { mode = { 'n', 'x' }, keys = '[' },
        { mode = { 'n', 'x' }, keys = ']' },
        { mode = { 'n', 'x' }, keys = 'g' },
        { mode = { 'n', 'x' }, keys = 'z' },
        { mode = 'n', keys = '<C-w>' },
        -- marks
        { mode = { 'n', 'x' }, keys = "'" },
        { mode = { 'n', 'x' }, keys = '`' },
        -- registers
        { mode = { 'n', 'x' }, keys = '"' },
        { mode = { 'i', 'c' }, keys = '<C-r>' },
      },
      clues = {
        -- names for groups of keys. single keys take theirs from desc in vim.keymap.set
        { mode = 'n', keys = '<Leader>a', desc = '+claude' },
        { mode = 'n', keys = '<Leader>c', desc = '+code' },
        { mode = 'n', keys = '<Leader>d', desc = '+quickfix' },
        { mode = 'n', keys = '<Leader>f', desc = '+find / diagnostics' },
        { mode = 'n', keys = '<Leader>g', desc = '+links' },
        { mode = 'n', keys = '<Leader>h', desc = '+git changes' },
        { mode = 'n', keys = '<Leader>r', desc = '+review / rename' },
        { mode = 'n', keys = '<Leader>t', desc = '+tabs' },
        -- built in, but without a description
        { mode = 'n', keys = '[%', desc = 'Previous unmatched bracket' },
        { mode = 'n', keys = ']%', desc = 'Next unmatched bracket' },
        { mode = 'n', keys = 'g%', desc = 'Matching pair, backwards' },
        clue.gen_clues.g(),
        clue.gen_clues.z(),
        clue.gen_clues.windows(),
        clue.gen_clues.marks(),
        clue.gen_clues.registers({ show_contents = true }),
      },
      window = {
        delay = 1000,
        config = { width = 'auto', border = vim.g.floating_window_border },
      },
    })
  end,
}
