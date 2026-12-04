#!/usr/bin/env bash
# Script automatisé de déploiement de GLPI 12.0.2 et configuration Apache2
set -euo pipefail

GLPI_VERSION="12.0.2"
GLPI_URL="https://github.com/glpi-project/glpi/releases/download/${GLPI_VERSION}/glpi-${GLPI_VERSION}.tgz"

echo "[1/4] Téléchargement de GLPI ${GLPI_VERSION}..."
cd /tmp
wget -q "$GLPI_URL" -O "glpi-${GLPI_VERSION}.tgz"

echo "[2/4] Extraction dans /var/www/glpi et application des droits www-data..."
sudo mkdir -p /var/www/glpi
sudo tar -xzf "/tmp/glpi-${GLPI_VERSION}.tgz" --strip-components=1 -C /var/www/glpi
sudo chown -R www-data:www-data /var/www/glpi

echo "[3/4] Création du VirtualHost Apache (/etc/apache2/sites-available/glpi.conf)..."
sudo tee /etc/apache2/sites-available/glpi.conf >/dev/null <<'EOF'
<VirtualHost *:80>
    ServerName glpi.localhost
    DocumentRoot /var/www/glpi/public

    <Directory /var/www/glpi/public>
        Require all granted
        RewriteEngine On

        RewriteCond %{HTTP:Authorization} ^(.+)$
        RewriteRule .* - [E=HTTP_AUTHORIZATION:%{HTTP:Authorization}]

        RewriteCond %{REQUEST_FILENAME} !-f
        RewriteRule ^(.*)$ index.php [QSA,L]
    </Directory>
</VirtualHost>
EOF

echo "[4/4] Activation et validation d'Apache2..."
sudo a2enmod rewrite
sudo a2ensite glpi.conf
sudo a2dissite 000-default.conf || true
sudo apache2ctl configtest
sudo systemctl reload apache2
echo "Déploiement GLPI ${GLPI_VERSION} prêt pour l'assistant web."
