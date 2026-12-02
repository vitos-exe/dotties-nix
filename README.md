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

## Layout

| Path | What |
| --- | --- |
| `flake.nix` | inputs and the two hosts (`macbook`, `tart`) |
| `darwin/` | system level: Nix settings, fonts, Homebrew casks and taps |
| `home/` | user level: CLI packages, git, zsh (oh-my-zsh + pure), dotfile links |
| `dotfiles/` | raw config files linked into `$HOME` (nvim, fish, ghostty, lazygit, tmux, aerospace) |
| `scripts/verify.sh` | post-install checks |

## Notes

- **mise is gone.** The `brew:` packages are Nix packages (`home/default.nix`); only GUI apps
  that nixpkgs lacks for macOS stay on Homebrew, as casks (`darwin/default.nix`). Homebrew itself
  is installed and pinned by nix-homebrew, including the two third-party taps.
- **Live links.** `~/.config/nvim` and `~/.config/fish` point into the checkout, because
  lazy.nvim and fisher write into them. Everything else is a read-only link into the Nix store,
  so edit those files here and re-run `darwin-rebuild switch`.
- **`~/.docker/config.json`** is read-only for the same reason, so `docker login` can't store
  credentials in it. Use a credential helper, or drop the file from `home/default.nix`.
- **Homebrew cleanup.** `homebrew.onActivation.cleanup = "uninstall"` removes any formula or cask
  that isn't listed in `darwin/default.nix`. App data is kept (it never zaps).
- fish asks "Install Fisher? (y/n)" on its first start (`fisher-init.fish`) and then pulls its plugins.
- tmux fetches its plugins with tpm on first start.
