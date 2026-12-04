# Déploiement Complet de GLPI 12.0.2 sous Ubuntu Server, Inventaire Multi-OS & Validation ITSM

Ce dépôt documente l'intégralité du déploiement de **GLPI 12.0.2** (Gestionnaire Libre de Parc Informatique) sur un serveur **Ubuntu Server** sous VMware Workstation, l'intégration d'agents d'inventaire multi-OS (**GLPI-Agent 1.21** sur **Windows 11** et **Ubuntu 25.04**) ainsi que la validation complète du cycle de vie d'un ticket Helpdesk lié à la CMDB.

Chaque dossier suit une approche opérationnelle structurée (**Pourquoi, Quand et Comment**) accompagnée de commandes vérifiées, de captures d'écran chronologiques et de fiches de dépannage.

---

## Architecture et Environnement du Laboratoire

| Composant | Détail |
| :--- | :--- |
| **Hyperviseur** | VMware Workstation Pro |
| **Serveur GLPI** | `Ubuntu 64-bit iksd glpi` (`192.168.139.133`, utilisateur : `ousmane`) |
| **Serveur Web & Base** | Apache2 (`DocumentRoot /var/www/glpi/public`), MariaDB (`glpi` / `glpi_user`), PHP 8.5.4 |
| **Version GLPI** | **GLPI 12.0.2** (`glpi-12.0.2.tgz`) |
| **Client 1 (Windows)** | `PC_OUSMANE` — Windows 11 Famille (`GLPI-Agent 1.21` MSI) |
| **Client 2 (Linux)** | `ubuntu` (`192.168.139.134`) — Ubuntu 25.04 (`GLPI-Agent 1.21` Snap) |
| **Statut** | **Production Lab validée de bout en bout (Parc CMDB + Helpdesk ITSM)** |

---

## Arborescence du Projet

```text
glpi-ubuntu-deployment/
├── README.md
├── 00-lab-setup/
│   └── README.md
├── 01-mariadb-database/
│   └── README.md
├── 02-timezones-mariadb/
│   └── README.md
├── 03-php-extensions/
│   └── README.md
├── 04-glpi-apache-deployment/
│   └── README.md
├── 05-glpi-web-installation-completed/
│   └── README.md
├── 06-glpi-agent-multi-os-inventory/
│   └── README.md
├── 07-helpdesk-itsm-ticket-validation/
│   └── README.md
├── scripts/
│   ├── deploy_glpi_apache.sh
│   ├── install_glpi_agent_ubuntu.sh
│   ├── install_php_extensions.sh
│   └── prepare_mariadb_glpi.sql
├── docs/
│   └── troubleshooting-errors.md
└── assets/
    ├── 09-ubuntu-apt-update-apache.png
    ├── ...
    └── 49-ubuntu-asset-linked-tickets-history.png
```

---

## Parcours Complet du Projet

1. **[00-lab-setup](./00-lab-setup/README.md)** : Vérification de la VM Ubuntu, contrôle de l'horloge système (`date`) et gestion propre de l'alimentation (`sudo poweroff`).
2. **[01-mariadb-database](./01-mariadb-database/README.md)** : Création de la base `glpi` (`utf8mb4`), gestion de l'utilisateur `'glpi_user'@'localhost'` et test de connexion SQL.
3. **[02-timezones-mariadb](./02-timezones-mariadb/README.md)** : Injection des fuseaux horaires système (`/usr/share/zoneinfo`) dans la base `mysql` de MariaDB.
4. **[03-php-extensions](./03-php-extensions/README.md)** : Audit des modules PHP 8.5.4 et installation complète des extensions requises (incluant `php8.5-bcmath`).
5. **[04-glpi-apache-deployment](./04-glpi-apache-deployment/README.md)** : Téléchargement de `glpi-12.0.2.tgz`, extraction dans `/var/www/glpi`, permissions `www-data` et VirtualHost Apache vers `/var/www/glpi/public`.
6. **[05-glpi-web-installation-completed](./05-glpi-web-installation-completed/README.md)** : Parcours complet des étapes 0 à 6 de l'assistant web GLPI 12.0.2 et sécurisation post-installation.
7. **[06-glpi-agent-multi-os-inventory](./06-glpi-agent-multi-os-inventory/README.md)** : Activation de l'inventaire natif dans GLPI, déploiement de **GLPI-Agent 1.21** sur Windows 11 (`PC_OUSMANE`) et Ubuntu 25.04 (`ubuntu`), et audit complet de la CMDB.
8. **[07-helpdesk-itsm-ticket-validation](./07-helpdesk-itsm-ticket-validation/README.md)** : Création d'un ticket d'incident lié à l'actif `ubuntu`, diagnostic, résolution, approbation et vérification de l'historique sur la fiche matériel.
9. **[scripts](./scripts/)** : Scripts SQL et Bash automatisés pour reproduire le déploiement serveur et client.
10. **[docs](./docs/troubleshooting-errors.md)** : Fiche complète de dépannage des 8 erreurs rencontrées et résolues durant le projet.
