local M = {}

function M.toggle_qf()
  if vim.fn.getqflist({ winid = 0 }).winid ~= 0 then
    vim.cmd('cclose')
  elseif not vim.tbl_isempty(vim.fn.getqflist()) then
    vim.cmd('copen')
  end
end

return M
