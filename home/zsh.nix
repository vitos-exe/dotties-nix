# zsh with oh-my-zsh, the pure prompt and the plugins from the old ~/.zshrc.
{ config, pkgs, lib, ... }:
{
  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    historySubstringSearch.enable = true;

    oh-my-zsh = {
      enable = true;
      plugins = [ "git" "docker" "docker-compose" "aliases" "vi-mode" "z" ];
    };

    plugins = [
      {
        name = "forgit";
        src = pkgs.zsh-forgit;
        file = "share/zsh/zsh-forgit/forgit.plugin.zsh";
      }
    ];

    shellAliases = {
      rm = "rm -rf";
      vi = "nvim";
      ls = "eza";
      gg = "lazygit";
    };

    initContent = lib.mkAfter ''
      # pure prompt
      fpath+=(${pkgs.pure-prompt}/share/zsh/site-functions)
      autoload -U promptinit; promptinit
      prompt pure

      bindkey -M viins '^N' autosuggest-accept

      bindkey -M vicmd 'k' history-substring-search-up
      bindkey -M vicmd 'j' history-substring-search-down
    '';
  };
}
