# Fiche de Dépannage (Troubleshooting) - Déploiement GLPI 12.0.2

Ce document recense l'ensemble des erreurs rencontrées lors du déploiement du serveur GLPI et leur résolution.

---

## 1. `ERROR 1007 (HY000): Can't create database 'glpi'; database exists`
* **Cause :** La base `glpi` existait déjà.
* **Solution :** Utiliser `CREATE DATABASE IF NOT EXISTS glpi ...`.

---

## 2. `ERROR 1396 (HY000): Operation CREATE USER failed for 'glpi_user'@'localhost'`
* **Cause :** L'utilisateur `'glpi_user'@'localhost'` existait déjà dans MariaDB.
* **Solution :** Réinitialiser le mot de passe via `ALTER USER 'glpi_user'@'localhost' IDENTIFIED BY 'Base7006';` puis `GRANT ALL PRIVILEGES ON glpi.* TO 'glpi_user'@'localhost'; FLUSH PRIVILEGES;`.

---

## 3. `get-date: command not found`
* **Cause :** `get-date` est une commande PowerShell Windows.
* **Solution :** Utiliser la commande Linux `date`.

---

## 4. `ERROR 1046 (3D000) at line 14: No database selected` lors de l'import des timezones
* **Cause :** `mariadb-tzinfo-to-sql` ne sélectionne pas la base système `mysql`.
* **Solution :** Passer `mysql` en cible :
  ```bash
  sudo mariadb-tzinfo-to-sql /usr/share/zoneinfo | sudo mariadb -u root mysql
  ```

---

## 5. `-bash: syntax error near unexpected token '('` lors du `wget`/`curl`
* **Cause :** Collage d'un lien au format Markdown `[url](url)` au lieu de l'URL brute.
* **Solution :** Utiliser uniquement l'URL directe :
  ```bash
  wget https://github.com/glpi-project/glpi/releases/download/12.0.2/glpi-12.0.2.tgz
  ```

---

## 6. Prérequis bloquant à l'Étape 0 : `L'extension bcmath est absente`
* **Cause :** GLPI 12.0.2 exige l'extension PHP `bcmath` (pour la génération des QR codes), non incluse dans le lot initial.
* **Solution :** Installer `php8.5-bcmath`, redémarrer Apache et cliquer sur **Réessayer** :
  ```bash
  sudo apt install -y php8.5-bcmath && sudo systemctl restart apache2
  ```

---

## 7. Échec de connexion à l'Étape 1 avec `Mariadb` comme Serveur SQL
* **Cause :** L'instance MariaDB tourne en local sur le même serveur Ubuntu (`'glpi_user'@'localhost'`), et non sur un conteneur nommé `Mariadb`.
* **Solution :** Renseigner **`localhost`** dans le champ *Serveur SQL*.

---

## 8. `Parc > Ordinateurs` reste vide (`Aucun résultat trouvé`) après `glpi-agent --force`
* **Cause :** La réception d'inventaire natif n'était pas encore activée dans **Administration > Inventaire** (`Inventaire activé` désactivé par défaut).
* **Solution :** Activer **Inventaire activé**, définir l'authentification des agents (ex. `Aucun (non recommandé)` en lab), sauvegarder, puis relancer `glpi-agent --force` (ou **Force an inventory** sur `http://localhost:62354`).
