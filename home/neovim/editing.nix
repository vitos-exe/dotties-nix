# Core editor behaviour: settings, keymaps, small editing plugins.
{ pkgs, lib, ... }:
let
  p = pkgs.vimPlugins;
  lua = import ./lua.nix;
in
{
  programs.neovim.plugins = [
    (lua p.auto-save-nvim "require('auto-save').setup()")
    (lua p.nvim-autopairs "require('nvim-autopairs').setup()")
    (lua p.conform-nvim "require('conform').setup({})")
    p.vim-sleuth
    p.vim-tmux-navigator
  ];

  programs.neovim.initLua = lib.mkMerge [
    # Must come before everything that reads the leader key.
    (lib.mkOrder 100 ''
      vim.g.mapleader = " "
      vim.g.maplocalleader = "\\"
    '')

    ''
      -- Settings
      vim.opt.number     = true
      vim.opt.wrap       = false
      vim.opt.clipboard  = "unnamed"
      vim.opt.foldmethod = "indent"
      vim.opt.foldlevel  = 99

      -- Splits and quit
      local opts = { noremap = true, silent = true }
      vim.keymap.set('n', '<C-S>', '<C-W>s', opts)
      vim.keymap.set('n', '<C-V>', '<C-W>v', opts)
      vim.keymap.set('n', '<C-Q>', '<C-W>q', opts)
    ''
  ];
}
