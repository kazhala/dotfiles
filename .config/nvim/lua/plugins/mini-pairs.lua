return {
  'nvim-mini/mini.pairs',
  event = 'InsertEnter',
  config = function()
    -- neigh_pattern is matched against the characters left and right of the cursor.
    -- left: no pair after a backslash, or after the same quote (so """ and ``` stay as typed)
    -- right: no pair in front of a word
    require('mini.pairs').setup({
      mappings = {
        ['('] = { action = 'open', pair = '()', neigh_pattern = '[^\\][^%w_]' },
        ['['] = { action = 'open', pair = '[]', neigh_pattern = '[^\\][^%w_]' },
        ['{'] = { action = 'open', pair = '{}', neigh_pattern = '[^\\][^%w_]' },
        ['"'] = { action = 'closeopen', pair = '""', neigh_pattern = '[^\\"][^%w_]', register = { cr = false } },
        ["'"] = { action = 'closeopen', pair = "''", neigh_pattern = "[^%a\\'][^%w_]", register = { cr = false } },
        ['`'] = { action = 'closeopen', pair = '``', neigh_pattern = '[^\\`][^%w_]', register = { cr = false } },
      },
    })
  end,
}
