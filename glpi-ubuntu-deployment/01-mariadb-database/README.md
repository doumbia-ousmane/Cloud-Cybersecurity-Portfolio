# 01 - Configuration de la Base de Données MariaDB pour GLPI

## Objectif
Préparer la base de données `glpi` et le compte applicatif `'glpi_user'@'localhost'` avec les privilèges requis pour l'installation de GLPI.

---

## 1. Création de la base et de l'utilisateur

### Pourquoi ?
GLPI nécessite une base de données dédiée encodée en `utf8mb4` (pour supporter l'ensemble des caractères Unicode) ainsi qu'un utilisateur SQL dédié isolé du compte `root`.

### Quand ?
Dès que le service MariaDB est installé et actif sur le serveur Ubuntu.

### Comment ?
```bash
sudo mariadb -e "CREATE DATABASE IF NOT EXISTS glpi CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
sudo mariadb -e "CREATE USER IF NOT EXISTS 'glpi_user'@'localhost' IDENTIFIED BY 'Base7006';"
sudo mariadb -e "GRANT ALL PRIVILEGES ON glpi.* TO 'glpi_user'@'localhost'; FLUSH PRIVILEGES;"
```

---

## 2. Gestion d'un compte ou d'une base déjà existants

Si la base `glpi` et l'utilisateur `'glpi_user'@'localhost'` ont déjà été créés lors d'une tentative précédente :

* Mettre à jour le mot de passe de l'utilisateur existant :
  ```bash
  sudo mariadb -e "ALTER USER 'glpi_user'@'localhost' IDENTIFIED BY 'Base7006';"
  ```
* Appliquer et recharger les privilèges sur `glpi.*` :
  ```bash
  sudo mariadb -e "GRANT ALL PRIVILEGES ON glpi.* TO 'glpi_user'@'localhost'; FLUSH PRIVILEGES;"
  ```

---

## 3. Validation de la connexion applicative

### Comment ?
Tester l'authentification directe avec le compte `glpi_user` et vérifier la sélection de la base `glpi` :

```bash
mariadb -u glpi_user -pBase7006 -D glpi -e "SELECT DATABASE();"
```

### Résultat attendu
```text
+------------+
| DATABASE() |
+------------+
| glpi       |
+------------+
```

![Création de l'utilisateur MariaDB et test de connexion](../assets/01-mariadb-db-user-creation.png)

![Attribution des privilèges GRANT ALL PRIVILEGES](../assets/02-mariadb-grants-and-date.png)
