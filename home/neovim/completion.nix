# Completion: blink.cmp (with snippets) and Copilot.
{ pkgs, ... }:
let
  p = pkgs.vimPlugins;
  lua = import ./lua.nix;
in
{
  programs.neovim.plugins = [
    p.friendly-snippets

    (lua p.blink-cmp ''
      require('blink.cmp').setup({
        keymap = {
          preset = 'none',
          ['<Tab>'] = { 'select_next', 'fallback' },
          ['<S-Tab>'] = { 'select_prev', 'fallback' },
          ['<C-e>'] = { 'hide', 'fallback' },
          ['<CR>'] = { 'accept', 'fallback' },
        },
        sources = {
          default = { 'lsp', 'path', 'buffer', 'snippets' },
          providers = {
            snippets = {
              opts = {
                friendly_snippets = true,
                extended_filetypes = {
                  htmlangular = { 'angular' },
                  typescript = { 'angular' },
                },
              },
            },
          },
        },
        completion = {
          list = { selection = { auto_insert = true } },
          documentation = { auto_show = true },
        },
      })
    '')

    (lua p.copilot-vim ''
      vim.g.copilot_no_tab_map = true
      vim.api.nvim_set_keymap("i", "<C-l>", 'copilot#Accept("<CR>")', { silent = true, expr = true })
    '')
  ];
}
