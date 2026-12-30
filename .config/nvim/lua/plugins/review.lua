local frames = { '⠋', '⠙', '⠹', '⠸', '⠼', '⠴', '⠦', '⠧', '⠇', '⠏' }

-- Show a spinner in the middle of the screen. Returns a function that removes it.
local function show_spinner(title)
  local buf = vim.api.nvim_create_buf(false, true)
  local width = vim.api.nvim_strwidth(title) + 8
  local win = vim.api.nvim_open_win(buf, false, {
    relative = 'editor',
    width = width,
    height = 3,
    row = math.floor((vim.o.lines - 5) / 2),
    col = math.floor((vim.o.columns - width) / 2),
    style = 'minimal',
    border = vim.g.floating_window_border,
    focusable = false,
    zindex = 200,
  })
  local frame = 0
  local function draw()
    frame = frame % #frames + 1
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, { '', '  ' .. frames[frame] .. ' ' .. title, '' })
    vim.cmd.redraw()
  end
  draw()
  local timer = assert(vim.uv.new_timer())
  timer:start(
    80,
    80,
    vim.schedule_wrap(function()
      if vim.api.nvim_buf_is_valid(buf) and not timer:is_closing() then
        draw()
      end
    end)
  )
  return function()
    timer:close()
    pcall(vim.api.nvim_win_close, win, true)
    pcall(vim.api.nvim_buf_delete, buf, { force = true })
  end
end

-- Open a codediff view, block until it is on screen and turn it into a review. <C-c> stops
-- waiting. :Review does the same but waits only 1.5 s, too short for a very large repo, so
-- this sets review.nvim's own review_active flag instead.
local function open(title, command)
  return function()
    local hide_spinner = show_spinner(title)
    local origin = vim.api.nvim_get_current_tabpage()
    local tab, message
    local autocmd = vim.api.nvim_create_autocmd('User', {
      pattern = 'CodeDiffOpen',
      callback = function(event)
        tab = event.data.tabpage
      end,
    })
    -- with nothing to show, or on an error, codediff only sends a message
    local notify = vim.notify
    vim.notify = function(...)
      if debug.getinfo(2, 'S').source:find('codediff.nvim', 1, true) then
        message = true
      end
      return notify(...)
    end

    local ok, err = pcall(function()
      require('review.store').load(true)
      vim.cmd(command)
      vim.wait(60000, function()
        return tab ~= nil or message
      end, 20)
    end)

    hide_spinner()
    vim.notify = notify
    vim.api.nvim_del_autocmd(autocmd)
    -- drop keys typed while waiting, so they do not run in the diff
    for _ = 1, 100 do
      if vim.fn.getchar(0) == 0 then
        break
      end
    end
    if not ok then
      vim.notify(tostring(err), vim.log.levels.ERROR)
    elseif tab and vim.api.nvim_tabpage_is_valid(tab) then
      vim.t[tab].review_active = true
      vim.api.nvim_exec_autocmds('User', { pattern = 'CodeDiffOpen', data = { tabpage = tab } })
      -- opened from inside a review: replace it
      if tab ~= origin and vim.t[origin].review_active then
        vim.cmd.tabclose(vim.api.nvim_tabpage_get_number(origin))
      end
    end
  end
end

-- Copy all comments, paste them into the connected Claude session, then offer to clear them:
-- once Claude starts editing, they no longer point at the right lines
local function send_to_claude()
  require('review.store').load(true)
  local markdown, count = require('review.export').deliver()
  if not markdown then
    vim.notify('No comments to send')
    return
  end
  require('lib.claude_pane').send(markdown, function()
    local question = ("%d comment(s) are in Claude's prompt. Clear them here?"):format(count)
    local clear = vim.fn.confirm(question, '&Yes\n&No', 1) == 1
    -- wipe the question first, or the next message ends in a "Press ENTER" prompt
    vim.cmd.redraw()
    if clear then
      vim.cmd('Review clear')
    end
  end)
end

return {
  'georgeguimaraes/review.nvim',
  version = '*',
  dependencies = { 'esmuellert/codediff.nvim', 'MunifTanjim/nui.nvim' },
  -- at startup rather than on a key, so saved comments show when a file is opened
  event = 'VeryLazy',
  keys = {
    { '<leader>rr', open('Review whole branch', 'CodeDiff origin/HEAD...'), desc = 'Review whole branch' },
    -- the option is the default, but a bare :CodeDiff closes the view when one is open
    {
      '<leader>rc',
      open('Review uncommitted changes', 'CodeDiff --side-by-side'),
      desc = 'Review uncommitted changes',
    },
    {
      '<leader>rl',
      open('Review branch commits', 'CodeDiff history origin/HEAD..HEAD'),
      desc = 'Review branch commits',
    },
    -- : and not <cmd>, so a visual selection is passed on as a range
    { '<leader>ra', ':Review note<cr>', mode = { 'n', 'x' }, silent = true, desc = 'Review: comment here' },
    { '<leader>re', '<cmd>Review edit<cr>', desc = 'Review: edit comment' },
    { '<leader>rd', '<cmd>Review delete<cr>', desc = 'Review: delete comment' },
    { '<leader>rD', '<cmd>Review clear<cr>', desc = 'Review: clear all comments' },
    { '<leader>rx', '<cmd>Review export<cr>', desc = 'Review: copy all comments and show them' },
    { '<leader>rX', send_to_claude, desc = 'Review: send all comments to Claude' },
  },
  opts = {},
}
