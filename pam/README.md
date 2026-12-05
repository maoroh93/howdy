# PAM Configuration Files for Howdy with Hyprland

These PAM configuration files integrate Howdy facial recognition with Hyprland's lockscreen (hyprlock), other desktop lock tools, and all system authentication prompts.

## 🎯 Coverage

| Service | PAM File | Description |
|---------|----------|-------------|
| **hyprlock** | `pam/hyprlock` | Lockscreen unlock |
| **noctalia** | `pam/noctalia` | Noctalia lockscreen |
| **sudo** | `pam/sudo` | Terminal sudo commands |
| **su** | `pam/su` | Switch user commands |
| **login** | `pam/login` | TTY/console login |
| **polkit-1** | `pam/polkit-1` | GUI admin prompts (file managers, settings) |
| **docker** | `pam/docker` | Docker commands (non-root users) |
| **system-auth** | `pam/system-auth` | Arch Linux master config (affects ALL services) |

## ⚠️ Disclaimer

This fork was **generated entirely by AI** during an automated setup session. The configuration files in this repo are **untested on any system other than the author's**:

- **Distro:** CachyOS (Arch-based)
- **Desktop:** Hyprland
- **Display Manager:** greetd + tuigreet
- **Lockscreen:** hyprlock (or noctalia built-in)

These configs have **not** been validated on other distros, DEs, or lockscreen tools. Use them at your own risk and verify they work on your setup before relying on them for authentication.

## Quick Setup

### Step 1: Install Howdy PAM Module

```bash
sudo howdy config
# Make sure pam_howdy.so is installed at /lib/security/pam_howdy.so
# or wherever your system stores PAM modules
```

### Step 2: Choose Your Setup

#### Option A: Full System (Recommended) — Apply system-auth

```bash
# Backup existing system-auth
sudo cp /etc/pam.d/system-auth /etc/pam.d/system-auth.bak

# Install the new system-auth
sudo cp pam/system-auth /etc/pam.d/system-auth

# Verify
sudo systemctl restart systemd-logind
```

This enables face auth for **ALL** PAM services (sudo, su, login, polkit, docker, etc.)

#### Option B: Service-by-Service

```bash
# Copy only the services you need:
sudo cp pam/sudo /etc/pam.d/sudo
sudo cp pam/su /etc/pam.d/su
sudo cp pam/login /etc/pam.d/login
sudo cp pam/polkit-1 /etc/pam.d/polkit-1
sudo cp pam/docker /etc/pam.d/docker
```

### Step 3: Set Up hyprlock (Lockscreen)

```bash
# Copy the PAM config for hyprlock
sudo cp pam/hyprlock /etc/pam.d/hyprlock

# Copy the hyprlock config
cp examples/hyprlock/hyprlock.conf ~/.config/hypr/
```

## How It Works

- `pam_howdy.so` is set as `sufficient` — face auth succeeds immediately
- If face auth fails or is skipped, falls back to `pam_unix` (password)
- Both hyprlock and noctalia lockscreen support face auth on every lock/unlock cycle
- All system prompts (sudo, su, GUI dialogs) also support face auth

## PAM Files

| File | Use Case |
|------|----------|
| `hyprlock` | For use with hyprlock standalone lockscreen |
| `noctalia` | For use with noctalia's built-in lockscreen |
| `sudo` | For terminal sudo commands |
| `su` | For switch-user commands |
| `login` | For TTY/console login |
| `polkit-1` | For GUI admin prompts (polkit) |
| `docker` | For Docker daemon commands |
| `system-auth` | Arch Linux common auth (affects all services) |

## Troubleshooting

### Face auth works but sudo still asks for password

Check your sudo PAM config:
```bash
cat /etc/pam.d/sudo
```
Make sure `pam_howdy.so` is listed as `sufficient` **before** `pam_unix.so`.

### Howdy not detected at TTY login

TTY login may not have access to the camera. You can:
1. Configure howdy with a timeout that falls back to password
2. Use `pam_howdy.so` with the `camera=0` option to specify your camera
3. Fall back to password at TTY, use face auth in GUI

### GUI prompts still show password dialog

Polkit may need its own config. Check:
```bash
cat /etc/pam.d/polkit-1
```
Ensure it includes `pam_howdy.so` as `sufficient`.

### Check logs for errors
```bash
journalctl -b | grep howdy
cat /var/log/auth.log | grep howdy
```
