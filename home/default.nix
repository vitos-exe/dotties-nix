# User-level configuration (home-manager): CLI tools and dotfiles.
{ config, pkgs, lib, user, repoPath, ... }:
let
  # Live symlink into the repo checkout, for files that tools write to at runtime.
  live = path: config.lib.file.mkOutOfStoreSymlink "${repoPath}/${path}";
in
{
  imports = [ ./zsh.nix ];

  home.stateVersion = "26.05";
  home.username = user;
  home.homeDirectory = "/Users/${user}";

  # Everything that used to be a `brew:` package in mise's config.macos.toml.
  home.packages = with pkgs; [
    bash
    bat
    chafa
    colima
    difftastic
    docker
    docker-buildx
    docker-compose
    eza
    fd
    ffmpeg
    fzf
    gh
    glow
    lazygit
    neovim
    nodejs
    ripgrep
    ruby
    tmux
    uv
    weave
    fish
  ];

  home.sessionPath = [ "$HOME/.local/bin" ];
  home.sessionVariables = {
    EDITOR = "nvim";
    NVIM_THEME = "vscode";
    LS_COLORS = "";
    HOMEBREW_NO_ENV_HINTS = "1";
  };

  # ---- git (was dotfiles/.gitconfig) ---------------------------------------
  programs.git = {
    enable = true;
    lfs.enable = true;
    settings = {
      diff = {
        external = "difft --color=always";
        tool = "difft";
      };
      push.autoSetupRemote = true;
      merge.weave = {
        name = "Entity-level semantic merge";
        driver = "${pkgs.weave}/bin/weave-driver %O %A %B %L %P";
      };
    };
  };

  # ---- dotfiles ------------------------------------------------------------
  # Read-only (store) links: nothing writes to these at runtime.
  home.file = {
    ".tmux.conf".source = ../dotfiles/.tmux.conf;
    ".aerospace.toml".source = ../dotfiles/.aerospace.toml;
    "Library/Application Support/com.mitchellh.ghostty/config".source = ../dotfiles/ghostty/config;
    # Only config.yml: lazygit writes state.yml etc. next to it.
    "Library/Application Support/lazygit/config.yml".source = ../dotfiles/lazygit/config.yml;
    # The Docker CLI finds the compose/buildx plugins in the Nix store.
    ".docker/config.json".text = builtins.toJSON {
      cliPluginsExtraDirs = [
        "${pkgs.docker-compose}/libexec/docker/cli-plugins"
        "${pkgs.docker-buildx}/libexec/docker/cli-plugins"
      ];
    };
  };

  # Live links into the checkout: lazy.nvim and fisher write into these dirs.
  xdg.configFile = {
    "nvim".source = live "dotfiles/.config/nvim";
    "fish".source = live "dotfiles/.config/fish";
  };
}
