return {
  {
    'mason-org/mason.nvim',
    cmd = 'Mason',
    build = ':MasonUpdate',
    dependencies = { 'mason-org/mason-lspconfig.nvim' },
    config = function()
      require('mason').setup({
        ui = { border = vim.g.floating_window_border },
      })
    end,
  },

  {
    'WhoIsSethDaniel/mason-tool-installer.nvim',
    -- formatters do not install by themselves: run :MasonToolsInstall on a new machine
    cmd = { 'MasonToolsInstall', 'MasonToolsUpdate' },
    dependencies = { 'mason-org/mason.nvim' },
    config = function()
      require('mason-tool-installer').setup({
        ensure_installed = {
          'stylua',
          'shfmt',
          'prettier',
          'goimports',
          'gci',
          'google-java-format',
        },
      })
    end,
  },
}
