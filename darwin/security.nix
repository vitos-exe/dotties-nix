# Security settings.
{ ... }:
{
  # Touch ID for sudo. Writes /etc/pam.d/sudo_local, which survives macOS updates.
  security.pam.services.sudo_local = {
    touchIdAuth = true;
    # Lets Touch ID work inside tmux.
    reattach = true;
  };
}
