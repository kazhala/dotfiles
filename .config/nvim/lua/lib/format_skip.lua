-- Repos that format with dprint list the files they leave alone in dprint.json.
-- Read that list so format on save leaves them alone too. dprint itself is not run.
local M = {}

local cache = {} -- path of dprint.json -> { mtime, rules }

local function load_rules(path)
  local stat = vim.uv.fs_stat(path)
  local mtime = stat and stat.mtime.sec
  if cache[path] and cache[path].mtime == mtime then
    return cache[path].rules
  end

  local rules = {}
  local ok, config = pcall(function()
    return vim.json.decode(table.concat(vim.fn.readfile(path), '\n'), { skip_comments = true })
  end)
  if ok then
    -- a leading ! flips the meaning, and the last matching pattern wins
    local function add(patterns, formats)
      for _, pattern in ipairs(patterns or {}) do
        local negated = pattern:sub(1, 1) == '!'
        local valid, glob = pcall(vim.glob.to_lpeg, negated and pattern:sub(2) or pattern)
        if valid then
          table.insert(rules, { glob = glob, formats = formats ~= negated })
        end
      end
    end
    add(config.includes, true)
    add(config.excludes, false)
  end

  cache[path] = { mtime = mtime, rules = rules }
  return rules
end

---Whether the repo's dprint.json leaves this buffer's file unformatted
---@param buf integer
---@return boolean
function M.skipped(buf)
  local root = vim.fs.root(buf, 'dprint.json')
  if not root then
    return false
  end
  local rules = load_rules(vim.fs.joinpath(root, 'dprint.json'))
  if #rules == 0 then
    return false
  end
  local file = vim.fs.relpath(root, vim.api.nvim_buf_get_name(buf))
  if not file then
    return false
  end
  local formats = false
  for _, rule in ipairs(rules) do
    if rule.formats ~= formats and rule.glob:match(file) then
      formats = rule.formats
    end
  end
  return not formats
end

return M
