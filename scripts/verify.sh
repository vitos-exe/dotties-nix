#!/bin/bash
# Checks that this machine matches the config. Run after `darwin-rebuild switch`.
# Every check runs in a fresh login zsh, like a new terminal window would.
#   ./scripts/verify.sh
set -u
pass=0; fail=0
ok()  { printf '  \033[32mok\033[0m   %s\n' "$1"; pass=$((pass+1)); }
bad() { printf '  \033[31mFAIL\033[0m %s\n' "$1"; fail=$((fail+1)); }
check() { # check <description> <command...>   (command runs in a login zsh)
  local desc=$1; shift
  if env -i HOME="$HOME" USER="$USER" TERM=xterm-256color /bin/zsh -lic "$*" >/tmp/verify.out 2>&1; then ok "$desc"
  else bad "$desc"; sed 's/^/         /' /tmp/verify.out | head -5; fi
}
section() { printf '\n\033[1m%s\033[0m\n' "$1"; }

section "Executables resolve in a login zsh"
for t in bash bat brew chafa colima difft docker eza fd ffmpeg fish fzf gh git git-lfs glow \
         lazygit nvim node rg ruby tmux uv weave weave-driver; do
  check "$t" "command -v $t"
done
check "nix"            "command -v nix"
check "darwin-rebuild" "command -v darwin-rebuild"

section "Dotfiles are in place"
for f in .tmux.conf .docker/config.json \
         "Library/Application Support/com.mitchellh.ghostty/config" \
         "Library/Application Support/lazygit/config.yml" \
         .config/git/config .zshrc .zshenv; do
  [ -e "$HOME/$f" ] && ok "~/$f" || bad "~/$f missing"
done
for d in .config/fish; do
  t=$(readlink -f "$HOME/$d" || true)
  case "$t" in */.config/dotties-nix/dotfiles/*) ok "~/$d -> repo checkout (live)";; *) bad "~/$d should link into the checkout (is: ${t:-not a symlink})";; esac
done

section "zsh"
check "login shell is zsh"                   '[ "$(dscl . -read /Users/$USER UserShell | awk "{print \$2}")" = /bin/zsh ]'
check "oh-my-zsh loaded"                     '[ -n "$ZSH" ] && [ -d "$ZSH" ]'
check "pure prompt active"                   'prompt -c 2>&1 | grep -qi "pure"'
check "git plugin alias (gst)"               'alias gst'
check "forgit plugin"                        'typeset -f forgit::log >/dev/null || alias | grep -q forgit || [ -n "$FORGIT" ]'
check "autosuggestions"                      'typeset -f _zsh_autosuggest_start >/dev/null'
check "syntax highlighting"                  '[ -n "$ZSH_HIGHLIGHT_VERSION" ]'
check "history-substring-search"             'typeset -f history-substring-search-up >/dev/null'
check "aliases (ls=eza, vi=nvim, gg=lazygit)" '[ "$(alias ls)" = "ls=eza" ] && [ "$(alias vi)" = "vi=nvim" ] && [ "$(alias gg)" = "gg=lazygit" ]'
check "EDITOR=nvim, NVIM_THEME=vscode"        '[ "$EDITOR" = nvim ] && [ "$NVIM_THEME" = vscode ]'
check "~/.local/bin on PATH"                  'echo $PATH | tr : "\n" | grep -qx "$HOME/.local/bin"'

section "Tool configuration"
check "docker compose plugin"   'docker compose version'
check "docker buildx plugin"    'docker buildx version'
check "git: difftastic external diff" '[ "$(git config diff.external)" = "difft --color=always" ]'
check "git: weave merge driver exists" 'test -x "$(git config merge.weave.driver | cut -d" " -f1)"'
check "git: lfs"                'git lfs version'
check "git: push.autoSetupRemote" '[ "$(git config push.autoSetupRemote)" = true ]'
check "tmux parses ~/.tmux.conf" 'tmux -f ~/.tmux.conf -L verify new-session -d "sleep 2" && tmux -L verify kill-server'
# fisher-init.fish asks "install Fisher? (y/n)" on first start; skip that prompt here.
check "fish starts and reads config" 'FISHER_BEING_INSTALLED=1 fish -c "echo fish-ok" </dev/null | grep -q fish-ok'
check "nvim starts headless"    'perl -e "alarm 60; exec @ARGV" nvim --headless "+lua io.stdout:write(vim.version().major)" +qa </dev/null 2>&1 | grep -q "[0-9]"'
check "nvim plugins load, language servers on PATH" 'perl -e "alarm 60; exec @ARGV" nvim --headless "+luafile $HOME/.config/dotties-nix/scripts/verify-nvim.lua" +qa </dev/null 2>&1 | grep -q "^ALL-OK$"'
check "nvim has no startup errors" '[ -z "$(perl -e "alarm 60; exec @ARGV" nvim --headless +qa </dev/null 2>&1)" ]'

section "Homebrew (GUI apps)"
check "brew works"              'brew --version'
for a in Ghostty Spotify Chromium Search; do
  [ -d "/Applications/$a.app" ] && ok "$a.app installed" || bad "$a.app missing"
done
find "/Library/Fonts/Nix Fonts" -iname 'HackNerdFont-Regular.ttf' 2>/dev/null | grep -q . && ok "Hack Nerd Font installed" || bad "Hack Nerd Font missing"

section "Services"
check "aerospace is installed"  'command -v aerospace'
check "aerospace launchd agent" 'launchctl print gui/$(id -u)/org.nixos.aerospace >/dev/null 2>&1 || ls /Library/LaunchAgents/org.nixos.aerospace.plist'
check "tailscale cli"           'tailscale version'
check "tailscaled is running"   'pgrep -x tailscaled'
check "sudo accepts Touch ID (pam_tid)" 'grep -q pam_tid /etc/pam.d/sudo_local'
check "sudo still works"        'sudo -k; sudo -n true'
check "nix gc is scheduled"     'ls /Library/LaunchDaemons | grep -q nix-gc'


printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
