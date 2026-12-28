#!/bin/bash
# Fast installer for WAIncognito DNF / RPM repository
set -e

echo "Configuring WAIncognito DNF/RPM repository..."

# Install unsigned repo configuration
sudo curl -fsSL "https://moodynooby.github.io/whatsapp-web-incognito/rpm/waincognito.repo" -o /etc/yum.repos.d/waincognito.repo
sudo chmod 644 /etc/yum.repos.d/waincognito.repo


echo ""
echo "WAIncognito RPM repository successfully configured!"
echo "Run: sudo dnf install waincognito"
