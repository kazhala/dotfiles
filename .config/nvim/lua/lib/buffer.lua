local M = {}

---Whether this is an untouched, unnamed buffer with no text, like the one `nvim` starts with
---@param buf integer
---@return boolean
function M.is_empty(buf)
  return vim.bo[buf].buftype == ''
    and not vim.bo[buf].modified
    and vim.api.nvim_buf_get_name(buf) == ''
    and vim.api.nvim_buf_line_count(buf) <= 1
    and (vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] or '') == ''
end

return M
