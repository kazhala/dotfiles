-- Global statusline: mode, file, LSP servers, diagnostics on the left; git, position and
-- filetype on the right. Read fresh on every redraw, which costs about 1 ms.
local M = {}

-- statusline group -> group its colour comes from
local colors = {
  Normal = 'String',
  Insert = 'Statement',
  Visual = 'DiagnosticWarn',
  Replace = 'DiagnosticError',
  Muted = 'NonText',
  File = 'Directory',
  Lsp = 'Special',
  Error = 'DiagnosticError',
  Warning = 'DiagnosticWarn',
  Hint = 'DiagnosticHint',
  Information = 'DiagnosticInfo',
  Git = 'Statement',
  Branch = 'Statement',
  Added = 'GitSignsAdd',
  Removed = 'GitSignsDelete',
  Changed = 'GitSignsChange',
}

local modes = {
  i = 'Insert',
  t = 'Insert',
  v = 'Visual',
  V = 'Visual',
  ['\22'] = 'Visual',
  s = 'Visual',
  S = 'Visual',
  ['\19'] = 'Visual',
  R = 'Replace',
  c = 'Muted',
}

local icon_groups = {} -- icon colour -> group name
local servers = {} -- client id -> { ready, tokens still in progress, timer }
local quiet_time = 2000 -- ms without progress before a server counts as ready. lua_ls first reports after about 1 s

local function statusline_bg()
  return vim.api.nvim_get_hl(0, { name = 'StatusLine', link = false }).bg
end

local function set_colors()
  local bg = statusline_bg()
  for name, source in pairs(colors) do
    local fg = vim.api.nvim_get_hl(0, { name = source, link = false }).fg
    vim.api.nvim_set_hl(0, 'Status' .. name, { fg = fg, bg = bg, bold = name == 'Branch' })
  end
  icon_groups = {}
end

local function hl(name, text)
  return '%#Status' .. name .. '#' .. text
end

local function escape(text)
  return (text:gsub('%%', '%%%%'))
end

local function file_icon(name)
  local icon, color =
    require('nvim-web-devicons').get_icon_color(name, vim.fn.fnamemodify(name, ':e'), { default = true })
  if not icon_groups[color] then
    icon_groups[color] = 'StatusIcon' .. color:sub(2)
    vim.api.nvim_set_hl(0, icon_groups[color], { fg = color, bg = statusline_bg() })
  end
  return '%#' .. icon_groups[color] .. '#' .. icon .. ' '
end

local function file_name(name)
  if vim.bo.filetype == 'fff_input' then
    return 'fff'
  elseif vim.bo.buftype == 'terminal' then
    return 'terminal'
  elseif vim.startswith(name, 'oil://') then
    return 'oil'
  elseif vim.startswith(name, 'codediff://') then
    return vim.fs.basename(name) .. ' (old)'
  elseif name == '' then
    return '[No Name]'
  end
  local path = vim.fn.fnamemodify(name, ':.')
  return #path > vim.o.columns / 4 and vim.fn.pathshorten(path) or path
end

local function flags()
  local text = vim.bo.modified and '%#StatusLine# [+]' or ''
  if not vim.bo.modifiable or vim.bo.readonly then
    text = text .. hl('Warning', ' ')
  end
  return text
end

local function lsp()
  local names = {}
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
    local ready = servers[client.id] and servers[client.id].ready
    table.insert(names, hl(ready and 'Lsp' or 'Muted', client.name))
  end
  return #names > 0 and hl('Lsp', '  ' .. table.concat(names, ' ')) or ''
end

local function diagnostics()
  local counts = vim.diagnostic.count(0)
  local text = ''
  for _, item in ipairs({ { 'ERROR', 'Error' }, { 'WARN', 'Warning' }, { 'HINT', 'Hint' }, { 'INFO', 'Information' } }) do
    local count = counts[vim.diagnostic.severity[item[1]]]
    if count then
      text = text .. hl(item[2], ' ' .. vim.g.diagnostic_icons[item[2]] .. ' ' .. count)
    end
  end
  return text
end

local function git()
  local status = vim.b.gitsigns_status_dict
  if not status then
    return ''
  end
  local changes = ''
  for _, item in ipairs({ { 'Added', '+' }, { 'Removed', '-' }, { 'Changed', '~' } }) do
    local count = status[item[1]:lower()] or 0
    if count > 0 then
      changes = changes .. hl(item[1], item[2] .. count)
    end
  end
  if changes ~= '' then
    changes = hl('Git', '(') .. changes .. hl('Git', ')')
  end
  return hl('Branch', ' ' .. escape(status.head or '')) .. changes
end

function M.render()
  local name = vim.api.nvim_buf_get_name(0)
  local mode = hl(modes[vim.fn.mode():sub(1, 1)] or 'Normal', '█')
  local filetype = vim.bo.filetype ~= '' and vim.bo.filetype .. ' ' or ''
  return table.concat({
    mode,
    '%#StatusLine# ',
    file_icon(name),
    hl('File', escape(file_name(name))),
    flags(),
    '%<',
    lsp(),
    diagnostics(),
    '%#StatusLine#%=',
    git(),
    hl('Muted', ' 󱁐 %l/%L ' .. filetype),
    mode,
  })
end

-- A server is grey until it has been quiet for a while, counted from when it attaches or from
-- the end of its last progress report. After that it stays ready.
local function track_server(event)
  local id, params = event.data.client_id, event.data.params
  local server = servers[id] or { tokens = {} }
  servers[id] = server
  if server.ready then
    return
  end
  if params then
    server.tokens[params.token] = params.value.kind ~= 'end' or nil
  end
  if server.timer then
    server.timer:stop()
  end
  if next(server.tokens) == nil then
    server.timer = vim.defer_fn(function()
      server.ready = true
      vim.cmd.redrawstatus()
    end, quiet_time)
  end
end

function M.setup()
  local group = vim.api.nvim_create_augroup('StatusLine', { clear = true })
  vim.api.nvim_create_autocmd('ColorScheme', { group = group, callback = set_colors })
  vim.api.nvim_create_autocmd({ 'LspAttach', 'LspProgress' }, { group = group, callback = track_server })
  -- Neovim does not redraw the statusline for these by itself. scheduled because LspDetach
  -- fires just before the server is gone
  vim.api.nvim_create_autocmd({ 'ModeChanged', 'LspAttach', 'LspDetach', 'DiagnosticChanged' }, {
    group = group,
    callback = vim.schedule_wrap(function()
      vim.cmd.redrawstatus()
    end),
  })
  set_colors()
  vim.o.statusline = "%{%v:lua.require'lib.statusline'.render()%}"
end

return M
