#!/bin/bash
# test_pam.sh - Test all new PAM configs before installing
set -e

PAM_DIR="/tmp/howdy-repo/pam"
BACKUP_DIR="/etc/pam.d/test-backup-$(date +%Y%m%d-%H%M%S)"
ERRORS=0

echo "🧪 Howdy PAM Configuration Test Suite"
echo "======================================="
echo ""

# Create backup
mkdir -p "$BACKUP_DIR"
echo "📦 Creating backup of current PAM configs..."

# Function to backup and test a PAM config
test_pam_config() {
    local name="$1"
    local source="$2"
    local target="/etc/pam.d/$name"
    
    if [ ! -f "$source" ]; then
        echo "❌ $name: Source file not found ($source)"
        ERRORS=$((ERRORS + 1))
        return 1
    fi
    
    # Backup current config
    if [ -f "$target" ]; then
        cp "$target" "$BACKUP_DIR/$name"
        echo "  📋 Backed up $name"
    fi
    
    # Copy test config
    cp "$source" "$target"
    echo "  ✅ Copied $name to /etc/pam.d/"
    
    # Check syntax (verify pam_howdy.so reference)
    if grep -q "pam_howdy.so" "$target"; then
        echo "  ✅ $name: Contains pam_howdy.so"
    else
        echo "  ⚠️  $name: Missing pam_howdy.so reference"
    fi
}

# Test 1: Verify pam_howdy.so exists
echo ""
echo "=== Test 1: Verify pam_howdy.so exists ==="
if [ -f "/lib/security/pam_howdy.so" ] || [ -f "/usr/lib/security/pam_howdy.so" ]; then
    echo "✅ pam_howdy.so found"
else
    echo "❌ pam_howdy.so not found!"
    exit 1
fi

# Test 2: Verify face models exist
echo ""
echo "=== Test 2: Verify face models exist ==="
if sudo howdy list 2>/dev/null | grep -q "Model"; then
    echo "✅ Face models found"
    sudo howdy list 2>/dev/null
else
    echo "⚠️  No face models found (run 'sudo howdy add' first)"
fi

# Test 3: Test camera access
echo ""
echo "=== Test 3: Test camera access ==="
if ls /dev/video* 2>/dev/null | head -1 > /dev/null; then
    echo "✅ Camera device found:"
    ls -la /dev/video* 2>/dev/null | head -5
else
    echo "⚠️  No camera device found"
fi

# Test 4: Test each PAM config syntax
echo ""
echo "=== Test 4: Test PAM config syntax ==="

# Test each new PAM config
test_pam_config "sudo" "$PAM_DIR/sudo"
test_pam_config "su" "$PAM_DIR/su"
test_pam_config "login" "$PAM_DIR/login"
test_pam_config "polkit-1" "$PAM_DIR/polkit-1"
test_pam_config "docker" "$PAM_DIR/docker"
test_pam_config "system-auth" "$PAM_DIR/system-auth"

# Test 5: Verify config structure
echo ""
echo "=== Test 5: Verify PAM structure ==="
for pam_file in sudo su login polkit-1 docker system-auth; do
    target="/etc/pam.d/$pam_file"
    if [ -f "$target" ]; then
        auth_lines=$(grep -c "^auth" "$target" 2>/dev/null || echo 0)
        if [ "$auth_lines" -gt 0 ]; then
            echo "  ✅ $pam_file: $auth_lines auth lines"
        else
            echo "  ⚠️  $pam_file: No auth lines found"
        fi
        
        # Check pam_howdy.so is sufficient
        if grep -q "sufficient.*pam_howdy.so" "$target"; then
            echo "  ✅ $pam_file: pam_howdy.so set as sufficient"
        else
            echo "  ⚠️  $pam_file: pam_howdy.so not set as sufficient"
        fi
    fi
done

# Test 6: Test sudo with new config
echo ""
echo "=== Test 6: Test sudo authentication ==="
echo "Current sudo PAM config:"
cat /etc/pam.d/sudo
echo ""
echo "Try 'sudo echo test' to verify authentication works..."
# This will prompt for password or face auth
if sudo -n echo "test" 2>/dev/null; then
    echo "✅ sudo works (no-password auth succeeded)"
else
    echo "⚠️  sudo requires password/face auth (normal - just means it's not set up)"
    echo "   Run: sudo -i  to test interactively"
fi

# Test 7: Check for common issues
echo ""
echo "=== Test 7: Check for common issues ==="

# Check if user is in wheel group
if groups | grep -q wheel; then
    echo "✅ User is in wheel group"
else
    echo "⚠️  User is NOT in wheel group (may need for su/sudo)"
fi

# Check if pam_faillock is configured
if grep -q "pam_faillock.so" /etc/pam.d/sudo 2>/dev/null; then
    echo "✅ pam_faillock configured in sudo"
else
    echo "⚠️  pam_faillock not in sudo"
fi

# Restore original configs
echo ""
echo "=== Test Complete ==="
echo "📋 Restoring original PAM configs..."
for file in "$BACKUP_DIR"/*; do
    if [ -f "$file" ]; then
        cp "$file" "/etc/pam.d/$(basename $file)"
        echo "  ✅ Restored $(basename $file)"
    fi
done

echo ""
echo "Backup saved at: $BACKUP_DIR"
echo ""
echo "To install the tested configs:"
echo "  sudo cp /tmp/howdy-repo/pam/system-auth /etc/pam.d/system-auth"
echo "  sudo cp /tmp/howdy-repo/pam/sudo /etc/pam.d/sudo"
echo "  sudo cp /tmp/howdy-repo/pam/polkit-1 /etc/pam.d/polkit-1"
echo "  sudo cp /tmp/howdy-repo/pam/docker /etc/pam.d/docker"
echo ""
echo "Or run: sudo bash /tmp/howdy-repo/install.sh"
