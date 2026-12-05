#!/bin/bash
# install.sh - Automated Howdy PAM installation for CachyOS/Arch Linux
# This script installs PAM configs for facial recognition across all system services

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PAM_DIR="$SCRIPT_DIR/pam"
BACKUP_DIR="/etc/pam.d/backup-$(date +%Y%m%d-%H%M%S)"

echo "🔐 Howdy PAM Installation Script"
echo "================================"
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo "❌ Please run this script with sudo"
    exit 1
fi

# Verify pam_howdy.so exists
PAM_MODULE="/lib/security/pam_howdy.so"
if [ ! -f "$PAM_MODULE" ]; then
    # Try alternate locations
    PAM_MODULE="/usr/lib/security/pam_howdy.so"
fi
if [ ! -f "$PAM_MODULE" ]; then
    echo "❌ pam_howdy.so not found at:"
    echo "   /lib/security/pam_howdy.so"
    echo "   /usr/lib/security/pam_howdy.so"
    echo ""
    echo "Please install Howdy first:"
    echo "   sudo pacman -S howdy"
    echo "   sudo howdy add"
    exit 1
fi

echo "✅ Found pam_howdy.so at: $PAM_MODULE"
echo ""

# Create backup directory
mkdir -p "$BACKUP_DIR"
echo "📦 Creating backup at: $BACKUP_DIR"

# Function to safely copy PAM config
install_pam_config() {
    local source="$1"
    local target="$2"
    local description="$3"
    
    if [ -f "$target" ]; then
        cp "$target" "$BACKUP_DIR/$(basename $target)"
        echo "  📋 Backed up $(basename $target)"
    fi
    
    cp "$source" "$target"
    echo "  ✅ Installed $description"
}

# Ask user which setup to perform
echo ""
echo "Choose setup mode:"
echo "  1) Full System (system-auth - affects ALL services)"
echo "  2) Service-by-Service (select specific services)"
echo "  3) Lockscreen Only (hyprlock/noctalia)"
echo ""
read -p "Enter choice (1-3): " choice

case $choice in
    1)
        echo ""
        echo "🔧 Installing system-auth (full system coverage)..."
        echo ""
        install_pam_config "$PAM_DIR/system-auth" "/etc/pam.d/system-auth" "system-auth"
        echo ""
        echo "✅ Full system coverage enabled!"
        echo ""
        echo "What this enables:"
        echo "  ✅ sudo commands (terminals)"
        echo "  ✅ su commands"
        echo "  ✅ TTY login"
        echo "  ✅ GUI admin prompts (polkit)"
        echo "  ✅ Docker commands"
        echo "  ✅ SSH login (if configured)"
        ;;
    2)
        echo ""
        echo "Select services to install:"
        echo "  [ ] sudo - Terminal sudo commands"
        echo "  [ ] su - Switch user"
        echo "  [ ] login - TTY/console login"
        echo "  [ ] polkit-1 - GUI admin prompts"
        echo "  [ ] docker - Docker commands"
        echo "  [ ] system-auth - All services"
        echo ""
        read -p "Enter service names (comma-separated, e.g., sudo,polkit-1): " services
        IFS=',' read -ra SERVICE_LIST <<< "$services"
        
        for service in "${SERVICE_LIST[@]}"; do
            service=$(echo "$service" | xargs)  # trim whitespace
            pam_file="$PAM_DIR/$service"
            
            if [ -f "$pam_file" ]; then
                install_pam_config "$pam_file" "/etc/pam.d/$service" "$service"
            else
                echo "  ⚠️  $pam_file not found, skipping $service"
            fi
        done
        ;;
    3)
        echo ""
        echo "🔒 Installing lockscreen PAM configs..."
        echo ""
        
        read -p "Using hyprlock? (y/n): " use_hyprlock
        if [[ "$use_hyprlock" == "y" || "$use_hyprlock" == "Y" ]]; then
            install_pam_config "$PAM_DIR/hyprlock" "/etc/pam.d/hyprlock" "hyprlock"
            echo ""
            echo "📝 Copy hyprlock config:"
            echo "   cp examples/hyprlock/hyprlock.conf ~/.config/hypr/"
        fi
        
        read -p "Using noctalia? (y/n): " use_noctalia
        if [[ "$use_noctalia" == "y" || "$use_noctalia" == "Y" ]]; then
            install_pam_config "$PAM_DIR/noctalia" "/etc/pam.d/noctalia" "noctalia"
        fi
        ;;
    *)
        echo "❌ Invalid choice"
        exit 1
        ;;
esac

echo ""
echo "================================"
echo "✅ Installation complete!"
echo ""
echo "Backup saved to: $BACKUP_DIR"
echo ""
echo "To revert:"
echo "   sudo cp ${BACKUP_DIR}/* /etc/pam.d/"
echo ""
echo "Next steps:"
echo "  1. Test face auth: sudo -i"
echo "  2. Check logs: journalctl -b | grep howdy"
echo "  3. Configure howdy: sudo howdy config"
echo ""
