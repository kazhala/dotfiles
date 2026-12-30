-- type a trigger, then <C-l> to expand it. <C-l> / <C-h> also jump between the gaps
local snippets = {
  python = {
    ds = '"""${1:Descriptions}.\n\n$0\n"""',
    df = '"""${1:Descriptions}."""',
    fc = 'def __init__(self$1) -> None:\n\t${2:pass}',
    ff = 'def ${1:function}($2)$3:\n\t${4:pass}',
  },
}

local M = {}

function M.expand_or_jump()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local trigger = vim.api.nvim_get_current_line():sub(1, col):match('[%w_]+$')
  local body = trigger and (snippets[vim.bo.filetype] or {})[trigger]
  if body and vim.fn.mode() == 'i' then
    vim.api.nvim_buf_set_text(0, row - 1, col - #trigger, row - 1, col, {})
    vim.snippet.expand(body)
  elseif vim.snippet.active({ direction = 1 }) then
    vim.snippet.jump(1)
  end
end

function M.jump_back()
  if vim.snippet.active({ direction = -1 }) then
    vim.snippet.jump(-1)
  end
end

return M
