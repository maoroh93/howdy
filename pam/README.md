# PAM Configuration Files for Howdy with Hyprland

These PAM configuration files integrate Howdy facial recognition with Hyprland's lockscreen (hyprlock) and other desktop lock tools.

## Quick Setup

1. Copy the appropriate PAM file to `/etc/pam.d/`:
   ```bash
   sudo cp pam/hyprlock /etc/pam.d/hyprlock
   sudo cp pam/noctalia /etc/pam.d/noctalia
   ```

2. For hyprlock (recommended), add to `~/.config/hypr/hyprland.conf`:
   ```
   bind = $mainMod, L, exec, hyprlock
   ```

3. Copy the hyprlock configuration:
   ```bash
   mkdir -p ~/.config/hypr
   cp examples/hyprlock/hyprlock.conf ~/.config/hypr/
   ```

4. Restart your session for changes to take effect.

## How It Works

- `pam_howdy.so` is set as `sufficient` — face auth succeeds immediately
- If face auth fails or is skipped, falls back to `pam_unix` (password)
- Both hyprlock and noctalia lockscreen support face auth on every lock/unlock cycle

## PAM Files

- `hyprlock` — For use with hyprlock standalone lockscreen
- `noctalia` — For use with noctalia's built-in lockscreen
