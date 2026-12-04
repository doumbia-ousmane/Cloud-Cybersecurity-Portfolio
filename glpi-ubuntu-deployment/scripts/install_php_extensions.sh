#!/usr/bin/env bash
# Script d'installation complète des extensions PHP 8.5 requises pour GLPI 12.0.2
set -euo pipefail

echo "[1/3] Mise à jour des dépôts APT..."
sudo apt update

echo "[2/3] Installation des extensions PHP 8.5 pour GLPI 12.0.2..."
sudo apt install -y   php8.5-mysqli   php8.5-curl   php8.5-gd   php8.5-intl   php8.5-mbstring   php8.5-xml   php8.5-zip   php8.5-bz2   php8.5-ldap   php8.5-bcmath

echo "[3/3] Redémarrage d'Apache et vérification des modules..."
sudo systemctl restart apache2
php -m | grep -iE "mysqli|curl|gd|intl|mbstring|xml|zip|ldap|bcmath"
echo "Installation des extensions PHP terminée avec succès."
