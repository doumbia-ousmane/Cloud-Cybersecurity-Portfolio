# 03 - Vérification et Installation des Extensions PHP (PHP 8.5.4)

## Objectif
Auditer les modules PHP actifs sur le serveur Ubuntu et installer toutes les extensions requises par GLPI 12.0.2.

---

## 1. Audit de la version et des modules installés

```bash
php -v && php -m
```

![Audit initial des modules PHP 8.5.4](../assets/07-mariadb-tzinfo-success-php-audit.png)

---

## 2. Installation des extensions PHP requises (incluant `bcmath`)

### Pourquoi ?
Chaque module remplit un rôle indispensable dans GLPI 12.0.2 :
* **`mysqli`** : Connexion et requêtes vers MariaDB.
* **`curl`** : Communications HTTP/HTTPS sortantes (API, marketplace).
* **`gd`** : Génération et manipulation d'images (graphiques, logos).
* **`intl`** : Internationalisation, dates, nombres et devises.
* **`mbstring`** : Chaînes multi-octets UTF-8.
* **`xml`** : Analyse et génération XML.
* **`zip` / `bz2`** : Gestion d'archives et paquets.
* **`ldap`** : Authentification Active Directory / OpenLDAP.
* **`bcmath`** : Arithmétique de précision arbitraire requise par GLPI 12 pour la génération des QR codes.

### Comment ?
```bash
sudo apt update
sudo apt install -y php8.5-mysqli php8.5-curl php8.5-gd php8.5-intl php8.5-mbstring php8.5-xml php8.5-zip php8.5-bz2 php8.5-ldap php8.5-bcmath
sudo systemctl restart apache2
```

---

## 3. Contrôle après installation

```bash
php -m | grep -iE "mysqli|curl|gd|intl|mbstring|xml|zip|ldap|bcmath"
```

![Modules PHP chargés après installation](../assets/08-php-extensions-installed.png)
