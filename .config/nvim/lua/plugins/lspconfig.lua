return {
  'neovim/nvim-lspconfig',
  dependencies = {
    'mason-org/mason.nvim',
    'mason-org/mason-lspconfig.nvim',
  },
  event = { 'BufReadPre', 'BufNewFile', 'BufWritePre' },
  config = function()
    vim.lsp.log.set_level('error')

    -- Diagnostic signs in the gutter
    local icons = vim.g.diagnostic_icons
    vim.diagnostic.config({
      virtual_text = false,
      update_in_insert = false,
      signs = {
        text = {
          [vim.diagnostic.severity.ERROR] = icons.Error,
          [vim.diagnostic.severity.WARN] = icons.Warning,
          [vim.diagnostic.severity.INFO] = icons.Information,
          [vim.diagnostic.severity.HINT] = icons.Hint,
        },
        numhl = {
          [vim.diagnostic.severity.ERROR] = 'DiagnosticSignError',
          [vim.diagnostic.severity.WARN] = 'DiagnosticSignWarn',
          [vim.diagnostic.severity.INFO] = 'DiagnosticSignInfo',
          [vim.diagnostic.severity.HINT] = 'DiagnosticSignHint',
        },
      },
      float = {
        focusable = false,
        border = vim.g.floating_window_border,
        source = 'if_many',
      },
    })

    -- Server configs
    vim.lsp.config('ruff', {
      on_attach = function(client)
        client.server_capabilities.hoverProvider = false
      end,
    })

    vim.lsp.config('lua_ls', {
      settings = {
        Lua = {
          runtime = { version = 'LuaJIT' },
          workspace = {
            checkThirdParty = false,
            library = {
              vim.env.VIMRUNTIME,
              '${3rd}/luv/library',
            },
          },
          diagnostics = { disable = { 'different-requires', 'duplicate-set-field' } },
        },
      },
    })

    -- terraform-ls logs every request to stderr, which floods the lsp log
    vim.lsp.config('terraformls', {
      cmd = { 'terraform-ls', 'serve', '-log-file=/dev/null' },
    })

    -- Installs these, and enables every server mason has installed, including ones not listed
    require('mason-lspconfig').setup({
      ensure_installed = {
        'ty',
        'ruff',
        'lua_ls',
        'terraformls',
        'gopls',
        'yamlls',
      },
    })
  end,
}
