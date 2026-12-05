#!/bin/bash
# Fix setuid permission on polkit-agent-helper-1
# This allows GUI authentication dialogs to trigger PAM (howdy face auth)

if [ -f /usr/lib/polkit-1/polkit-agent-helper-1 ]; then
    chmod +s /usr/lib/polkit-1/polkit-agent-helper-1
    echo "✅ Fixed setuid permission on polkit-agent-helper-1"
else
    echo "⚠️ polkit-agent-helper-1 not found at /usr/lib/polkit-1/"
    exit 1
fi
