# 02 - Chargement des Fuseaux Horaires (Timezones) dans MariaDB

## Objectif
Importer les définitions de fuseaux horaires du système Linux (`/usr/share/zoneinfo`) dans la base système `mysql` de MariaDB afin de satisfaire les prérequis de GLPI.

---

## 1. Injection des tables de fuseaux horaires

### Pourquoi ?
GLPI s'appuie sur les tables de fuseaux horaires internes de MariaDB (`time_zone`, `time_zone_name`, etc.) pour convertir et afficher correctement les dates selon le fuseau horaire de chaque utilisateur ou entité.

### Quand ?
Après la création de la base `glpi` et avant de lancer l'assistant d'installation web.

### Comment ?
```bash
sudo mariadb-tzinfo-to-sql /usr/share/zoneinfo | sudo mariadb -u root mysql
```

> **Point critique :** Il est indispensable de spécifier le nom de la base système **`mysql`** à la fin de la commande (`sudo mariadb -u root mysql`). Sans ce paramètre, MariaDB renvoie `ERROR 1046 (3D000): No database selected`.

![Erreur 1046 sans base cible](../assets/04-mariadb-tzinfo-error-1046.png)

![Injection réussie des timezones dans la base mysql](../assets/07-mariadb-tzinfo-success-php-audit.png)

---

## 2. Autorisation d'accès pour l'utilisateur GLPI (Recommandé)

Accorder le droit de lecture (`SELECT`) sur `mysql.time_zone_name` à `'glpi_user'@'localhost'` :

```bash
sudo mariadb -e "GRANT SELECT ON mysql.time_zone_name TO 'glpi_user'@'localhost'; FLUSH PRIVILEGES;"
```
