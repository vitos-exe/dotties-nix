# System-level configuration (nix-darwin): Nix itself, Homebrew casks, fonts.
{ config, pkgs, inputs, user, ... }:
{
  imports = [ ./macos.nix ./aerospace.nix ./services.nix ./security.nix ];

  system.stateVersion = 6;
  system.primaryUser = user;

  nixpkgs.config.allowUnfree = true;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.optimise.automatic = true;
  # Weekly cleanup of old generations and unused store paths.
  nix.gc = {
    automatic = true;
    interval = { Weekday = 0; Hour = 3; Minute = 0; };
    options = "--delete-older-than 30d";
  };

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
      "driceroland/homebrew-tap" = inputs.homebrew-search;
    };
    # Homebrew requires explicit trust for non-official taps.
    trust.taps = [ "driceroland/tap" ];
  };

  # nix-homebrew's setup step runs `brew trust` under `sudo`, which drops the
  # environment, so a plain env var would not reach it. Homebrew also reads this file.
  environment.etc."homebrew/brew.env".text = ''
    HOMEBREW_GIT_PATH=${pkgs.git}/bin/git
  '';

  homebrew = {
    enable = true;
    taps = builtins.attrNames config.nix-homebrew.taps;
    casks = [
      "ghostty@tip"
      "spotify"
      "ungoogled-chromium"
      "driceroland/tap/search"
    ];
    onActivation = {
      autoUpdate = false;
      upgrade = false;
      # Remove casks that are no longer listed (never `zap`, so app data survives).
      cleanup = "uninstall";
    };
  };
}
