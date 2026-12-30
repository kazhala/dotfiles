return {
  {
    'nvim-treesitter/nvim-treesitter',
    lazy = false,
    build = ':TSUpdate',
    config = function()
      require('nvim-treesitter').install({
        'lua',
        'vim',
        'vimdoc',
        'c',
        'python',
        'go',
        'gomod',
        'yaml',
        'json',
        'toml',
        'hcl',
        'terraform',
        'jsonnet',
        'bash',
        'comment',
        'java',
        'kotlin',
        'starlark',
        'proto',
        'typescript',
        'tsx',
        'javascript',
        'html',
        'css',
        'sql',
        'xml',
        'properties',
        'dockerfile',
        'diff',
      })

      -- Enable treesitter highlighting for any filetype that has a parser and highlight
      -- queries. without queries, starting it only turns the regex highlighting off
      local function start()
        local lang = vim.treesitter.language.get_lang(vim.bo.filetype)
        local ok, query = pcall(vim.treesitter.query.get, lang or '', 'highlights')
        if ok and query then
          pcall(vim.treesitter.start)
        end
        -- treesitter turns regex syntax off, but vim-python-pep8-indent needs it to
        -- recognise strings and comments, so keep both on for python. scheduled because
        -- the syntax system is not running yet for files opened from the command line
        if vim.bo.filetype == 'python' then
          local buf = vim.api.nvim_get_current_buf()
          vim.schedule(function()
            if vim.api.nvim_buf_is_valid(buf) then
              vim.bo[buf].syntax = 'on'
            end
          end)
        end
      end
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('TreesitterStart', { clear = true }),
        callback = start,
      })

      -- Apply to the initial buffer since its FileType already fired before this autocmd was registered
      start()
    end,
  },

  {
    'nvim-treesitter/nvim-treesitter-textobjects',
    lazy = false,
    dependencies = { 'nvim-treesitter/nvim-treesitter' },
    config = function()
      require('nvim-treesitter-textobjects').setup({
        select = { lookahead = true },
        move = { set_jumps = true },
      })

      local map = vim.keymap.set
      local sel = require('nvim-treesitter-textobjects.select')
      local mov = require('nvim-treesitter-textobjects.move')
      local swp = require('nvim-treesitter-textobjects.swap')

      -- Select
      map({ 'x', 'o' }, 'af', function()
        sel.select_textobject('@function.outer', 'textobjects')
      end, { desc = 'Around function' })
      map({ 'x', 'o' }, 'if', function()
        sel.select_textobject('@function.inner', 'textobjects')
      end, { desc = 'Inside function' })
      map({ 'x', 'o' }, 'ac', function()
        sel.select_textobject('@class.outer', 'textobjects')
      end, { desc = 'Around class' })
      map({ 'x', 'o' }, 'ic', function()
        sel.select_textobject('@class.inner', 'textobjects')
      end, { desc = 'Inside class' })

      -- Move
      map({ 'n', 'x', 'o' }, ']m', function()
        mov.goto_next_start('@function.outer', 'textobjects')
      end, { desc = 'Next function start' })
      map({ 'n', 'x', 'o' }, ']]', function()
        mov.goto_next_start('@class.outer', 'textobjects')
      end, { desc = 'Next class start' })
      map({ 'n', 'x', 'o' }, ']M', function()
        mov.goto_next_end('@function.outer', 'textobjects')
      end, { desc = 'Next function end' })
      map({ 'n', 'x', 'o' }, '][', function()
        mov.goto_next_end('@class.outer', 'textobjects')
      end, { desc = 'Next class end' })
      map({ 'n', 'x', 'o' }, '[m', function()
        mov.goto_previous_start('@function.outer', 'textobjects')
      end, { desc = 'Previous function start' })
      map({ 'n', 'x', 'o' }, '[[', function()
        mov.goto_previous_start('@class.outer', 'textobjects')
      end, { desc = 'Previous class start' })
      map({ 'n', 'x', 'o' }, '[M', function()
        mov.goto_previous_end('@function.outer', 'textobjects')
      end, { desc = 'Previous function end' })
      map({ 'n', 'x', 'o' }, '[]', function()
        mov.goto_previous_end('@class.outer', 'textobjects')
      end, { desc = 'Previous class end' })

      -- Swap parameters
      map('n', ']a', function()
        swp.swap_next('@parameter.inner')
      end, { desc = 'Swap with next parameter' })
      map('n', '[a', function()
        swp.swap_previous('@parameter.inner')
      end, { desc = 'Swap with previous parameter' })
    end,
  },
}
