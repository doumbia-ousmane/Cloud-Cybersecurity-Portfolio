# 00 - Préparation du Laboratoire et Vérifications Système

## Objectif
Vérifier l'état initial de la machine virtuelle Ubuntu (`Ubuntu 64-bit iksd glpi`) sous VMware Workstation, contrôler la synchronisation de la date/heure système et maîtriser l'arrêt propre du serveur en ligne de commande.

---

## 1. Vérification de la date et de l'heure système

### Pourquoi ?
Un décalage d'horloge sur un serveur ITSM comme GLPI fausse l'horodatage des tickets, les journaux d'audit, les tâches planifiées (cron) et la validation des certificats TLS.

### Quand ?
Avant toute installation de base de données ou de service applicatif.

### Comment ?
```bash
date
```

*Remarque : La commande `get-date` est propre à PowerShell (Windows) ; sous Linux/Ubuntu, la commande standard est `date`.*

### Résultat attendu
```text
lun. 30 nov. 2026 16:25:18 UTC
```

![Vérification de la date système et des privilèges](../assets/02-mariadb-grants-and-date.png)

---

## 2. Vérification de l'arborescence cible GLPI

Avant de déployer l'archive web, vérifier si le répertoire `/var/www/glpi` existe déjà :

```bash
ls -ld /var/www/glpi /var/www/glpi/public /var/www/glpi/files /var/www/glpi/config
```

Si l'archive n'a pas encore été téléchargée ni extraite, le système retourne `Aucun fichier ou répertoire de ce type`, confirmant que l'espace est vierge.

![Vérification du répertoire GLPI et authentification sudo](../assets/03-check-glpi-dir-and-sudo.png)

---

## 3. Extinction et redémarrage propres du serveur

### Pourquoi ?
Éteindre proprement la VM arrête les démons en cours (MariaDB, Apache), vide les tampons d'écriture disque et évite toute corruption de la base de données.

### Comment ?
* **Éteindre immédiatement le serveur :**
  ```bash
  sudo poweroff
  ```
  *(Alternative équivalente : `sudo shutdown -h now`)*
* **Redémarrer le serveur :**
  ```bash
  sudo reboot
  ```
