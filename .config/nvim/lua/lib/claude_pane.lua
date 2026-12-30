-- Paste text into the tmux pane of the Claude Code session connected to this Neovim (/ide)
local M = {}

local timeout = 3000

-- Raises an error when the program is missing or hangs. Returns nil when it just fails.
local function run(cmd, stdin)
  local ok, process = pcall(vim.system, cmd, { stdin = stdin, text = true })
  if not ok then
    error(cmd[1] .. ' is not installed', 0)
  end
  local result = process:wait(timeout)
  if result.code == 124 then
    error(cmd[1] .. ' timed out', 0)
  end
  return result.code == 0 and vim.trim(result.stdout or '') or nil
end

-- The connected session holds a connection to claudecode.nvim's port: port -> pid -> tty -> pane
local function connected_panes()
  local port = require('claudecode').state.port
  if not port then
    error('claudecode.nvim is not running', 0)
  elseif not vim.env.TMUX then
    error('Neovim is not running in tmux', 0)
  end

  local ttys = {}
  local pids = run({ 'lsof', '-nP', '-iTCP:' .. port, '-sTCP:ESTABLISHED', '-t' }) or ''
  for pid in pids:gmatch('%d+') do
    if tonumber(pid) ~= vim.fn.getpid() then
      ttys['/dev/' .. (run({ 'ps', '-o', 'tty=', '-p', pid }) or '')] = true
    end
  end
  if next(ttys) == nil then
    error('no session connected, run /ide in Claude', 0)
  end

  local panes = {}
  local format = '#{pane_tty} #{pane_id} #{session_name}:#{window_index}.#{pane_index}'
  for tty, id, name in (run({ 'tmux', 'list-panes', '-a', '-F', format }) or ''):gmatch('(%S+) (%S+) ([^\n]+)') do
    if ttys[tty] then
      table.insert(panes, { id = id, name = name })
    end
  end
  if #panes == 0 then
    error('the connected session is not in this tmux', 0)
  end
  return panes
end

local function paste(pane, text)
  -- -p: a bracketed paste, so line breaks do not submit the prompt
  if
    not run({ 'tmux', 'load-buffer', '-b', 'nvim-claude', '-' }, text)
    or not run({ 'tmux', 'paste-buffer', '-d', '-p', '-b', 'nvim-claude', '-t', pane.id })
  then
    error('could not paste into tmux pane ' .. pane.name, 0)
  end
end

-- Run fn and show its error in the command line. Returns nil after an error.
local function try(fn, ...)
  local ok, result = pcall(fn, ...)
  if not ok then
    vim.notify('Not sent to Claude (copied only): ' .. result, vim.log.levels.ERROR)
    return nil
  end
  return result or true
end

---Paste text into the connected session's prompt without submitting it
---@param text string already in the clipboard, which the error message relies on
---@param on_sent fun() called once the text is in the prompt
function M.send(text, on_sent)
  local panes = try(connected_panes)
  if not panes then
    return
  end

  local function send(pane)
    if pane and try(paste, pane, text) then
      on_sent()
    end
  end

  if #panes == 1 then
    send(panes[1])
  else
    vim.ui.select(panes, {
      prompt = 'Send to which Claude?',
      format_item = function(pane)
        return pane.name
      end,
    }, send)
  end
end

return M
