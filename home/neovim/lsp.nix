# Language servers (these replace what mason.nvim downloaded) and their editor config.
{ pkgs, ... }:
let
  p = pkgs.vimPlugins;
in
{
  programs.neovim.plugins = [
    # Ships the `lsp/*.lua` server definitions that `vim.lsp.enable` uses below.
    p.nvim-lspconfig
    p.nvim-jdtls
  ];

  # On nvim's PATH only, not on yours.
  programs.neovim.extraPackages = with pkgs; [
    lua-language-server
    basedpyright
    typescript
    typescript-language-server
    vscode-langservers-extracted
    angular-language-server
    svelte-language-server
    jdt-language-server
  ];

  programs.neovim.initLua = ''
    -- LSP
    local opts = { noremap = true, silent = true }
    vim.keymap.set('n', 'grr', function() Snacks.picker.lsp_references({ layout = 'ivy' }) end, opts)
    vim.keymap.set('n', 'gri', function() Snacks.picker.lsp_implementations({ layout = 'ivy' }) end, opts)
    vim.keymap.set('n', 'grd', function() Snacks.picker.diagnostics_buffer({ layout = 'ivy_split' }) end, opts)
    vim.keymap.set('n', 'grs', function() Snacks.picker.lsp_symbols() end, opts)
    vim.keymap.set('n', 'gd', '<cmd>lua vim.lsp.buf.definition()<CR>', opts)
    vim.keymap.set('n', 'F', '<cmd>lua vim.lsp.buf.format()<CR>', opts)
    vim.lsp.enable({ 'angularls', 'basedpyright', 'cssls', 'html', 'lua_ls', 'ts_ls' })

    -- Java: jdtls is started per buffer by nvim-jdtls
    vim.api.nvim_create_autocmd('FileType', {
      pattern = 'java',
      callback = function()
        require('jdtls').start_or_attach({
          name = 'jdtls',
          cmd = { 'jdtls' },
          root_dir = vim.fs.root(0, { 'gradlew', '.git', 'mvnw' }),
          settings = { java = {} },
          -- Debug bundles (java-debug-adapter) used to come from mason; add them here if needed.
          init_options = { bundles = {} },
        })
      end,
    })
  '';
}
