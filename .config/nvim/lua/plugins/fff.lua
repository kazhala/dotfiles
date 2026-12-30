-- until the content index is ready, a search with no matches reads every file and
-- freezes the ui (42 s in a repo with 240k files), so cap searches until then. the cap
-- can hide rare matches, so it is off once indexed.
local function grep_opts()
  local ready = require('fff.file_picker').get_scan_progress().is_index_ready
  if not ready then
    vim.notify('fff: still indexing, rare matches may be missing. reopen in a moment')
  end
  return { grep = { enforce_time_budget = not ready } }
end

-- runs right before fff opens the selected file. fff creates the file's buffer first,
-- so :edit does not reuse an empty unnamed buffer. let that one buffer go when replaced
local function select_window(buf, action)
  if action ~= 'edit' then
    return nil
  end
  local bo = vim.bo[buf]
  if bo.buftype ~= '' or not bo.modifiable or vim.wo.winfixbuf then
    return require('fff.utils').find_suitable_window() -- same as fff's default
  end
  if require('lib.buffer').is_empty(buf) and #vim.fn.win_findbuf(buf) == 1 then
    bo.bufhidden = 'wipe'
  end
end

-- index right after startup instead of on the first search, but only for a plain `nvim` in a
-- git repo. a very large repo costs 20 s of cpu, too much for a quick edit or commit message
local function index_early()
  if vim.fn.argc() == 0 and require('lib.buffer').is_empty(0) and vim.fs.root(vim.fn.getcwd(), '.git') then
    require('fff.file_picker').setup() -- loading fff starts the scan, this lets it report progress
  end
end

return {
  'dmtrKovalenko/fff',
  version = '0.*', -- stable releases. not '*': old commit-hash tags like 3307099 parse as a huge version
  build = function()
    require('fff.download').download_or_build_binary()
  end,
  init = function()
    vim.api.nvim_create_autocmd('User', { pattern = 'VeryLazy', once = true, callback = index_early })
  end,
  keys = {
    {
      '<C-p>',
      function()
        require('fff').find_files()
      end,
      desc = 'Find files',
    },
    {
      '<C-g>',
      function()
        local opts = grep_opts()
        opts.grep.modes = { 'fuzzy', 'plain', 'regex', 'definition_only' } -- first is the default, <S-Tab> cycles
        require('fff').live_grep(opts)
      end,
      desc = 'Live grep',
    },
    {
      '<leader>fw',
      function()
        require('fff').live_grep_under_cursor(grep_opts())
      end,
      mode = { 'n', 'x' },
      desc = 'Grep word under cursor or selection',
    },
    {
      '<leader>fp',
      function()
        require('fff').resume()
      end,
      desc = 'Resume last picker',
    },
  },
  opts = {
    layout = {
      border = 'rounded', -- fff takes a preset name, this matches vim.g.floating_window_border
      prompt_position = 'top',
      flex = { size = 150, wrap = 'bottom' }, -- preview below the list on narrow screens
      show_scrollbar = false,
    },
    wrap_around = true,
    select = { select_window = select_window },
    keymaps = {
      move_up = { '<Up>', '<C-p>', '<C-k>' },
      move_down = { '<Down>', '<C-n>', '<C-j>' },
    },
  },
}
