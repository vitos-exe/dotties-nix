# AeroSpace (tiling window manager), run as a launchd agent by nix-darwin.
# Converted from the old ~/.aerospace.toml; the TOML file is generated from this.
# Needs Accessibility permission (System Settings > Privacy & Security) on first start.
{ ... }:
{
  services.aerospace = {
    enable = true;
    settings = {
      accordion-padding = 30;
      after-startup-command = [ ];
      auto-reload-config = false;
      automatically-unhide-macos-hidden-apps = false;
      config-version = 2;
      default-root-container-layout = "tiles";
      default-root-container-orientation = "auto";
      enable-normalization-flatten-containers = true;
      enable-normalization-opposite-orientation-for-nested-containers = true;
      focus-follows-mouse = {
        enabled = false;
      };
      gaps = {
        inner = {
          horizontal = 0;
          vertical = 0;
        };
        outer = {
          bottom = 0;
          left = 0;
          right = 0;
          top = 0;
        };
      };
      key-mapping = {
        preset = "qwerty";
      };
      mode = {
        main = {
          binding = {
            alt-1 = "workspace 1";
            alt-2 = "workspace 2";
            alt-3 = "workspace 3";
            alt-4 = "workspace 4";
            alt-5 = "workspace 5";
            alt-6 = "workspace 6";
            alt-7 = "workspace 7";
            alt-8 = "workspace 8";
            alt-9 = "workspace 9";
            alt-a = "workspace A";
            alt-b = "workspace B";
            alt-c = ''
              exec-and-forget osascript -e '
              	tell application "Google Chrome"
              	    make new window
              	    activate
              	end tell'
              	'';
            alt-comma = "layout accordion horizontal vertical";
            alt-ctrl-c = "workspace C";
            alt-ctrl-g = "workspace G";
            alt-ctrl-h = [
              "join-with left"
            ];
            alt-ctrl-j = [
              "join-with down"
            ];
            alt-ctrl-k = [
              "join-with up"
            ];
            alt-ctrl-l = [
              "join-with right"
            ];
            alt-ctrl-s = "workspace S";
            alt-d = "workspace D";
            alt-e = "workspace E";
            alt-equal = "resize smart +50";
            alt-f = "fullscreen";
            alt-g = ''
              exec-and-forget osascript -e '
                  tell application "Ghostty"
              	new window
                  end tell'
                  '';
            alt-h = "focus left";
            alt-i = "workspace I";
            alt-j = "focus down";
            alt-k = "focus up";
            alt-l = "focus right";
            alt-m = "workspace M";
            alt-minus = "resize smart -50";
            alt-n = "workspace N";
            alt-o = "workspace O";
            alt-p = "workspace P";
            alt-q = "workspace Q";
            alt-r = "workspace R";
            alt-s = ''
              exec-and-forget
              	ws=$(aerospace list-workspaces --focused)
              	ids() { aerospace list-windows --monitor all --app-bundle-id com.officecommun.search --format "%{window-id}"; }
              	before=$(ids)
              	osascript -e '
              	use framework "AppKit"
              	use scripting additions
              	if application "Search" is running then
              	    tell application "Search" to set windowCount to count windows
              	else
              	    set windowCount to 0
              	end if
              	tell application "Search" to activate
              	if windowCount > 0 then
              	    tell application "System Events"
              		repeat until frontmost of process "Search"
              		    delay 0.05
              		end repeat
              		-- keystroke adds physically held modifiers: wait for alt (from alt-s)
              		-- and ctrl to be released, or Search gets Cmd-Alt-N and opens a split.
              		repeat while ((modifierFlags() of NSEvent of current application) div 262144) mod 4 > 0
              		    delay 0.02
              		end repeat
              		keystroke "n" using command down
              	    end tell
              	end if'
              	for _ in $(seq 40); do
              	    new=$(ids | grep -vxF -e "$before" -e "" | head -n 1)
              	    [ -n "$new" ] && break
              	    sleep 0.05
              	done
              	if [ -n "$new" ]; then
              	    aerospace move-node-to-workspace --window-id "$new" "$ws"
              	    aerospace workspace "$ws"
              	    aerospace focus --window-id "$new"
              	fi
              	'';
            alt-shift-1 = "move-node-to-workspace 1";
            alt-shift-2 = "move-node-to-workspace 2";
            alt-shift-3 = "move-node-to-workspace 3";
            alt-shift-4 = "move-node-to-workspace 4";
            alt-shift-5 = "move-node-to-workspace 5";
            alt-shift-6 = "move-node-to-workspace 6";
            alt-shift-7 = "move-node-to-workspace 7";
            alt-shift-8 = "move-node-to-workspace 8";
            alt-shift-9 = "move-node-to-workspace 9";
            alt-shift-a = "move-node-to-workspace A";
            alt-shift-b = "move-node-to-workspace B";
            alt-shift-c = "move-node-to-workspace C";
            alt-shift-d = "move-node-to-workspace D";
            alt-shift-e = "move-node-to-workspace E";
            alt-shift-f = "layout floating tiling";
            alt-shift-g = "move-node-to-workspace G";
            alt-shift-h = "move left";
            alt-shift-i = "move-node-to-workspace I";
            alt-shift-j = "move down";
            alt-shift-k = "move up";
            alt-shift-l = "move right";
            alt-shift-m = "move-node-to-workspace M";
            alt-shift-n = "move-node-to-workspace N";
            alt-shift-o = "move-node-to-workspace O";
            alt-shift-p = "move-node-to-workspace P";
            alt-shift-q = "move-node-to-workspace Q";
            alt-shift-r = "move-node-to-workspace R";
            alt-shift-s = "move-node-to-workspace S";
            alt-shift-semicolon = "mode service";
            alt-shift-t = "move-node-to-workspace T";
            alt-shift-tab = "move-workspace-to-monitor --wrap-around next";
            alt-shift-u = "move-node-to-workspace U";
            alt-shift-v = "move-node-to-workspace V";
            alt-shift-w = "move-node-to-workspace W";
            alt-shift-x = "move-node-to-workspace X";
            alt-shift-y = "move-node-to-workspace Y";
            alt-shift-z = "move-node-to-workspace Z";
            alt-slash = "layout tiles horizontal vertical";
            alt-t = "workspace T";
            alt-tab = "workspace-back-and-forth";
            alt-u = "workspace U";
            alt-v = "workspace V";
            alt-w = "workspace W";
            alt-x = "workspace X";
            alt-y = "workspace Y";
            alt-z = "workspace Z";
          };
        };
        service = {
          binding = {
            backspace = [
              "close-all-windows-but-current"
              "mode main"
            ];
            esc = [
              "reload-config"
              "mode main"
            ];
            f = [
              "layout floating tiling"
              "mode main"
            ];
            r = [
              "flatten-workspace-tree"
              "mode main"
            ];
          };
        };
      };
      on-focused-monitor-changed = [
        "move-mouse monitor-lazy-center"
      ];
      on-mode-changed = [ ];
      persistent-workspaces = [
        "1"
        "2"
        "3"
        "4"
        "5"
        "6"
        "7"
        "8"
        "9"
        "A"
        "B"
        "C"
        "D"
        "E"
        "F"
        "G"
        "I"
        "M"
        "N"
        "O"
        "P"
        "Q"
        "R"
        "S"
        "T"
        "U"
        "V"
        "W"
        "X"
        "Y"
        "Z"
      ];
      start-at-login = false;
    };
  };
}
