# System-level configuration (nix-darwin): Nix itself, Homebrew casks, fonts.
{ config, pkgs, inputs, user, ... }:
{
  system.stateVersion = 6;
  system.primaryUser = user;

  nixpkgs.config.allowUnfree = true;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.optimise.automatic = true;

  users.users.${user}.home = "/Users/${user}";

  # Manages /etc/zshrc so nix-provided tools are on PATH in every zsh.
  # Per-user zsh config lives in ./home/zsh.nix.
  programs.zsh.enable = true;

  fonts.packages = [ pkgs.nerd-fonts.hack ];

  # ---- Homebrew: only for GUI apps that nixpkgs doesn't ship for darwin -----
  nix-homebrew = {
    enable = true;
    inherit user;
    # Adopt a Homebrew that was installed some other way instead of failing.
    autoMigrate = true;
    mutableTaps = false;
    taps = {
      "nikitabobko/homebrew-tap" = inputs.homebrew-aerospace;
      "driceroland/homebrew-tap" = inputs.homebrew-search;
    };
    # Homebrew requires explicit trust for non-official taps.
    trust.taps = [ "nikitabobko/tap" "driceroland/tap" ];
  };

  homebrew = {
    enable = true;
    taps = builtins.attrNames config.nix-homebrew.taps;
    casks = [
      "ghostty@tip"
      "spotify"
      "ungoogled-chromium"
      "nikitabobko/tap/aerospace"
      "driceroland/tap/search"
    ];
    onActivation = {
      # Use Nix's git instead of letting Homebrew install its own git formula
      # (it does that whenever there are no Xcode Command Line Tools).
      extraEnv.HOMEBREW_GIT_PATH = "${pkgs.git}/bin/git";
      autoUpdate = false;
      upgrade = false;
      # Remove casks that are no longer listed (never `zap`, so app data survives).
      cleanup = "uninstall";
    };
  };
}
