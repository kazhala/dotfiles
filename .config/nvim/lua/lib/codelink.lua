local M = {}

-- run git in the current file's directory; returns nil and notifies on failure
local function git(...)
  local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(0))
  local ok, res = pcall(function(...)
    return vim.system({ 'git', '-C', dir, ... }, { text = true }):wait()
  end, ...)
  if not ok or res.code ~= 0 then
    vim.notify('git: ' .. vim.trim(ok and res.stderr or tostring(res)), vim.log.levels.WARN)
    return nil
  end
  return (res.stdout:gsub('\n$', ''))
end

local function relative_filename()
  local prefix = git('rev-parse', '--show-prefix')
  return prefix and prefix .. vim.fs.basename(vim.api.nvim_buf_get_name(0))
end

-- percent-encode everything except unreserved characters and '/'
local function encode(path)
  return (path:gsub('[^%w%-._~/]', function(c)
    return ('%%%02X'):format(c:byte())
  end))
end

-- branch name, or the commit hash when HEAD is detached
local function current_ref()
  local branch = git('branch', '--show-current')
  return branch == '' and git('rev-parse', 'HEAD') or branch
end

local function parse_repo(remote)
  -- host-agnostic: takes the trailing org/repo from SSH (git@host:org/repo.git),
  -- HTTPS (https://host/org/repo.git), or the internal gateway (https://git.example.com/org/repo.git)
  -- ponytail: assumes every remote mirrors github.com under the same org/repo path
  return remote:match('[:/]([^/:]+/[^/:]+)%.git$') or remote:match('[:/]([^/:]+/[^/:]+)$')
end

function M.copy_relative_path()
  local name = relative_filename()
  if name then
    vim.fn.setreg('*', name)
    vim.notify('Copied: ' .. name)
  end
end

function M.open(opts)
  opts = opts or {}
  if opts.branch == '' then -- branch prompt cancelled
    return
  end
  local platform = opts.platform or 'github'
  local line = opts.line and vim.api.nvim_win_get_cursor(0)[1] or nil
  local remote = git('remote', 'get-url', 'origin')
  if not remote then
    return
  end
  local repo = parse_repo(remote)

  if not repo then
    vim.notify('Could not parse remote URL: ' .. remote, vim.log.levels.WARN)
    return
  end

  local file = relative_filename()
  local branch = platform == 'github' and (opts.branch or current_ref())
  if not file or branch == nil then
    return
  end
  file = encode(file)
  local url

  if platform == 'github' then
    url = 'https://github.com/' .. repo .. '/blob/' .. encode(branch) .. '/' .. file
    if line then
      url = url .. '#L' .. line
    end
  elseif platform == 'sourcegraph' then
    -- set vim.g.sourcegraph_url for a private instance, outside this repo (see AGENTS.md)
    url = (vim.g.sourcegraph_url or 'https://sourcegraph.com') .. '/github.com/' .. repo .. '/-/blob/' .. file
    if line then
      url = url .. '?L' .. line
    end
  end

  vim.ui.open(url)
end

return M
