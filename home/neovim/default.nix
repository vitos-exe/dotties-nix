# Neovim, entirely in Nix: plugins and language servers come from nixpkgs (pinned by
# flake.lock) and the Lua configuration is embedded in these modules. No dotfiles.
# Each module adds its own plugins, packages and Lua; the module system merges them.
{ ... }:
{
  imports = [
    ./editing.nix
    ./completion.nix
    ./ui.nix
    ./lsp.nix
  ];

  programs.neovim = {
    enable = true;
    withNodeJs = false;
    withPython3 = false;
    withRuby = false;
    # Load the generated init through the wrapper instead of writing ~/.config/nvim/init.lua.
    sideloadInitLua = true;
  };
}
