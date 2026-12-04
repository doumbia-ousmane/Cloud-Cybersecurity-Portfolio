# 04 - Téléchargement de GLPI 12.0.2 et Configuration d'Apache2

## Objectif
Télécharger l'archive officielle `glpi-12.0.2.tgz` en ligne de commande, l'extraire dans `/var/www/glpi` avec les permissions `www-data:www-data` et configurer Apache2 avec `DocumentRoot /var/www/glpi/public`.

---

## 1. Téléchargement et extraction de GLPI 12.0.2

### Comment ?
```bash
cd /tmp
wget https://github.com/glpi-project/glpi/releases/download/12.0.2/glpi-12.0.2.tgz
sudo mkdir -p /var/www/glpi
sudo tar -xzf /tmp/glpi-12.0.2.tgz --strip-components=1 -C /var/www/glpi
sudo chown -R www-data:www-data /var/www/glpi
```

![Page GitHub Releases GLPI 12.0.2](../assets/10-github-release-glpi-12-0-2.png)

![Téléchargement et extraction dans /var/www/glpi](../assets/12-wget-extract-glpi-var-www.png)

---

## 2. Création du VirtualHost Apache (`/etc/apache2/sites-available/glpi.conf`)

### Pourquoi ?
Depuis GLPI 10.0.7+, le `DocumentRoot` doit pointer impérativement vers `/var/www/glpi/public` afin d'empêcher tout accès web direct aux dossiers sensibles (`config/`, `files/`, `src/`).

### Comment ?
```bash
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
```

![Configuration glpi.conf](../assets/13-apache-vhost-glpi-conf.png)

---

## 3. Activation et validation d'Apache2

```bash
sudo a2enmod rewrite
sudo a2ensite glpi.conf
sudo a2dissite 000-default.conf
sudo apache2ctl configtest
sudo systemctl reload apache2
```

![Validation apache2ctl configtest Syntax OK](../assets/14-apache-configtest-syntax-ok.png)
