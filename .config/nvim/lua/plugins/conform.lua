return {
  'stevearc/conform.nvim',
  dependencies = { 'mason-org/mason.nvim' }, -- puts the formatters on PATH
  event = 'BufWritePre',
  keys = {
    {
      '<leader>cf',
      function()
        require('conform').format({ async = true })
      end,
      desc = 'Format buffer',
    },
  },
  config = function()
    require('conform').setup({
      formatters_by_ft = {
        python = { 'ruff_organize_imports', 'ruff_format' },
        go = { 'goimports', 'gofmt', 'gci' },
        java = { 'google-java-format' },
        terraform = { 'terraform_fmt' },
        hcl = { 'terraform_fmt' },
        lua = { 'stylua' },
        sh = { 'shfmt' },
        bash = { 'shfmt' },
        json = { 'prettier' },
        jsonc = { 'prettier' },
        yaml = { 'prettier' },
        markdown = { 'prettier' },
      },
      formatters = {
        -- also removes unused imports
        ruff_organize_imports = {
          args = {
            'check',
            '--fix',
            '--force-exclude',
            '--select=I001,F401',
            '--exit-zero',
            '--no-cache',
            '--stdin-filename',
            '$FILENAME',
            '-',
          },
        },
        gofmt = { args = { '-s' } },
        -- import groups: standard library, third party, this module (needs go.mod's folder as cwd)
        gci = {
          args = { 'print', '-s', 'standard', '-s', 'default', '-s', 'localmodule', '/dev/stdin' },
          stdin = true,
          cwd = require('conform.util').root_file({ 'go.mod' }),
        },
        ['google-java-format'] = { args = { '--skip-javadoc-formatting', '-' } },
        shfmt = { args = { '-filename', '$FILENAME', '-i', '2', '-ci', '-sr' } },
      },
      -- <leader>cf still formats a skipped file
      format_on_save = function(buf)
        if require('lib.format_skip').skipped(buf) then
          return
        end
        return { timeout_ms = 3000, lsp_format = 'fallback' }
      end,
    })
  end,
}
