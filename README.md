# dotties-nix

My macOS setup as a [nix-darwin](https://github.com/nix-darwin/nix-darwin) flake with
[home-manager](https://github.com/nix-community/home-manager) and
[nix-homebrew](https://github.com/zhaofengli/nix-homebrew). It replaces the mise-based
`vitos-exe/dotties`.

## Applying on a new machine (Apple silicon)

```sh
# 1. Install Nix (the Lix installer comes with an uninstaller)
curl -sSf -L https://install.lix.systems/lix | sh -s -- install --no-confirm
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh   # or open a new terminal

# 2. Get this repo. It has to live at ~/.config/dotties-nix (see "Notes").
#    `nix shell` provides git, so no Xcode Command Line Tools are needed.
nix shell nixpkgs#git -c git clone git@github.com:vitos-exe/dotties-nix.git ~/.config/dotties-nix

# 3. Build and activate. Pick the host: `macbook` (vitalii.chernysh) or `tart` (the test VM, user admin).
cd ~/.config/dotties-nix
sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake .#macbook
```

Afterwards `darwin-rebuild switch --flake ~/.config/dotties-nix#macbook` (as root via `sudo`)
applies changes, and `./scripts/verify.sh` checks the machine against the config.

If step 3 stops with `Unexpected files in /etc`, move the named file aside
(`sudo mv /etc/<file> /etc/<file>.before-nix-darwin`) and run it again.

### After the first switch (by hand)

- **AeroSpace:** grant it Accessibility access. It starts at login, and the prompt appears on its
  first start, or open the pane with
  `open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"`.
  macOS keeps this permission out of reach of Nix. If the app is updated and stops working,
  grant it again.
- **Tailscale:** the daemon runs after the switch. Log in once with `sudo tailscale up`.
- **Touch ID for `sudo`:** nothing to do. Touch ID doesn't work with the lid closed, or over ssh;
  `sudo` asks for the password there.
- A Homebrew cask that has a login item can make macOS ask whether the terminal may control
  "System Events" the first time it is installed or removed. Click Allow, or the switch waits.

## Layout

| Path | What |
| --- | --- |
| `flake.nix` | inputs and the two hosts (`macbook`, `tart`) |
| `darwin/` | system level: Nix settings and garbage collection, fonts, Homebrew casks and taps; `macos.nix` (Dock, Finder, trackpad, keyboard), `aerospace.nix`, `services.nix` (Tailscale), `security.nix` (Touch ID for sudo) |
| `home/` | user level: CLI packages, git, zsh (oh-my-zsh + pure), neovim (`home/neovim/`, no dotfiles), dotfile links |
| `dotfiles/` | raw config files linked into `$HOME` (fish, ghostty, lazygit, tmux) |
| `scripts/verify.sh` | post-install checks (`verify-nvim.lua` is its helper inside nvim) |

## Notes

- **mise is gone.** The `brew:` packages are Nix packages (`home/default.nix`); only GUI apps
  that nixpkgs lacks for macOS stay on Homebrew, as casks (`darwin/default.nix`). Homebrew itself
  is installed and pinned by nix-homebrew, including the third-party tap (`driceroland/tap`).
- **neovim has no dotfiles.** Plugins and language servers come from nixpkgs, and the Lua config
  is embedded in `home/neovim/` (split into `editing`, `completion`, `ui` and `lsp`). There is no
  lazy.nvim or mason. Any change needs a `switch`. To add a plugin, add it to the `plugins` list
  in the matching module; to add a language server, add it to `extraPackages` in `lsp.nix`.
  Debug bundles for Java (`init_options.bundles`) are empty, they used to come from mason.
- **Services.** AeroSpace (`services.aerospace`, config converted from the old TOML) and
  Tailscale (`services.tailscale`) are launchd jobs. `nix.gc` runs every Sunday at 03:00 and
  deletes generations older than 30 days.
- **macOS settings** (`darwin/macos.nix`) are only the keys that were set explicitly on the Mac.
  Some (Dock, Finder) take effect after those apps restart.
- **Live link.** `~/.config/fish` points into the checkout, because fisher writes into it. Everything else is a read-only link into the Nix store,
  so edit those files here and re-run `darwin-rebuild switch`.
- **`~/.docker/config.json`** is read-only for the same reason, so `docker login` can't store
  credentials in it. Use a credential helper, or drop the file from `home/default.nix`.
- **Homebrew cleanup.** `homebrew.onActivation.cleanup = "uninstall"` removes any formula or cask
  that isn't listed in `darwin/default.nix`. App data is kept (it never zaps).
- fish asks "Install Fisher? (y/n)" on its first start (`fisher-init.fish`) and then pulls its plugins.
- tmux fetches its plugins with tpm on first start.
