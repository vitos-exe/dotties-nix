# Looks and navigation: dashboard/picker/explorer (snacks), statusline, git signs,
# inline diagnostics and the colour schemes.
{ pkgs, ... }:
let
  p = pkgs.vimPlugins;
  lua = import ./lua.nix;
in
{
  programs.neovim.plugins = [
    (lua p.gitsigns-nvim "require('gitsigns').setup()")
    (lua p.lualine-nvim "require('lualine').setup()")
    p.nvim-web-devicons

    (lua p.tiny-inline-diagnostic-nvim ''
      require('tiny-inline-diagnostic').setup()
      vim.diagnostic.config({ virtual_text = false }) -- the plugin draws diagnostics instead
    '')

    (lua p.snacks-nvim ''
      require('snacks').setup({
        dashboard = {
          enabled = true,
          -- The default layout has a `startup` section that needs lazy.nvim (`lazy.stats`).
          sections = {
            { section = "header" },
            { section = "keys", gap = 1, padding = 1 },
          },
        },
        indent = { enabled = true },
        explorer = { enabled = true, replace_netrw = true },
      })
      local map = vim.keymap.set
      map("n", "<leader>gb", function() Snacks.git.blame_line() end, { desc = "Git Blame Line" })
      map("n", "<leader>gf", function() Snacks.lazygit.log_file() end, { desc = "Lazygit Current File History" })
      map("n", "-", function() Snacks.explorer.open() end, { desc = "Open Explorer" })
      map("n", "<leader>t", function() Snacks.terminal.open() end, { desc = "Open Terminal" })
      map("n", "<leader>ff", function() Snacks.picker.files() end, { desc = "Find Files" })
      map("n", "<leader>fb", function() Snacks.picker.buffers() end, { desc = "Buffers" })
      map("n", "<leader>fp", function() Snacks.picker.projects() end, { desc = "Projects" })
      map("n", "<leader>sg", function() Snacks.picker.grep() end, { desc = "Grep" })
      map("n", "grs", function() Snacks.picker.lsp_workspace_symbols() end, { desc = "LSP Workspace Symbols" })
    '')

    # Colour schemes: $NVIM_THEME picks one (see initLua below).
    p.catppuccin-nvim
    p.gruvbox-material
    p.kanagawa-nvim
    p.tokyonight-nvim
    p.vscode-nvim
  ];

  programs.neovim.initLua = ''
    -- Theme, chosen by $NVIM_THEME
    local themes = {
      ['catppuccin-latte'] = function() vim.cmd.colorscheme 'catppuccin-latte' end,
      ['gruvbox-material'] = function()
        vim.g.gruvbox_material_better_performance = 1
        vim.g.gruvbox_material_background = "dark"
        vim.cmd.colorscheme 'gruvbox-material'
      end,
      kanagawa = function()
        require('kanagawa').setup({ colors = { theme = { all = { ui = { bg_gutter = "none" } } } } })
        vim.cmd.colorscheme 'kanagawa'
      end,
      tokyonight = function() vim.cmd.colorscheme 'tokyonight-day' end,
      vscode = function() vim.cmd.colorscheme 'vscode' end,
    }
    local apply_theme = themes[os.getenv('NVIM_THEME') or ''']
    if apply_theme then apply_theme() end
  '';
}
