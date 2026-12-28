#!/bin/bash
# Fast, deb822-compliant installer for WAIncognito APT repository
set -e

echo "Configuring WAIncognito APT repository..."

# Clean up legacy one-line entry to prevent duplicate target warnings
if [ -f "/etc/apt/sources.list.d/waincognito.list" ]; then
    sudo rm -f "/etc/apt/sources.list.d/waincognito.list"
fi

# Install unsigned deb822 sources file (without empty Signed-By field)
SOURCES_FILE="/etc/apt/sources.list.d/waincognito.sources"
sudo tee "$SOURCES_FILE" > /dev/null << 'EOF'
Types: deb
URIs: https://moodynooby.github.io/whatsapp-web-incognito/apt/
Suites: stable
Components: main
Architectures: amd64 arm64
Trusted: yes
EOF
sudo chmod 644 "$SOURCES_FILE"


echo "Updating package list for WAIncognito..."
sudo apt-get update -o Dir::Etc::sourcelist="sources.list.d/waincognito.sources" -o Dir::Etc::sourceparts="-" -o APT::Get::List-Cleanup="0" 2>/dev/null || sudo apt-get update

echo ""
echo "WAIncognito repository successfully configured with deb822 format!"
echo "Run: sudo apt install waincognito"
