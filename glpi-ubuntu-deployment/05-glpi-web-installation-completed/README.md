# 05 - Finalisation de l'Assistant Web GLPI 12.0.2

## Objectif
Exécuter l'assistant d'installation web à l'adresse `http://192.168.139.133/install/install.php`, initialiser la base MariaDB `glpi` et valider la fin du déploiement.

---

## 1. Licence et choix d'installation

1. Acceptation de la licence GNU GPL v3 (`Continuer`).
2. Sélection de **Installer** pour une nouvelle installation propre de GLPI 12.0.2.

![Acceptation de la licence GLPI](../assets/15-web-install-license.png)

![Choix Installer ou Mettre à jour](../assets/16-web-install-start.png)

---

## 2. Étape 0 : Vérification des prérequis de l'environnement

Lors du premier contrôle, GLPI a signalé l'absence de `php8.5-bcmath` (bloquant le bouton *Continuer*). Après installation de `php8.5-bcmath` et redémarrage d'Apache, l'ensemble des tests requis et suggérés sont passés au vert.

![Diagnostic extension bcmath manquante](../assets/18-web-install-bcmath-missing.png)

![Prérequis validés et bouton Continuer actif](../assets/20-web-install-step0-ok-continue.png)

---

## 3. Étapes 1 et 2 : Connexion et sélection de la base MariaDB

| Paramètre | Valeur renseignée |
| :--- | :--- |
| **Serveur SQL (MariaDB ou MySQL)** | `localhost` |
| **Utilisateur SQL** | `glpi_user` |
| **Mot de passe SQL** | `Base7006` |
| **Base existante sélectionnée** | `glpi` |

![Configuration connexion SQL localhost](../assets/22-web-install-step1-localhost.png)

![Test de connexion réussi et sélection de la base glpi](../assets/23-web-install-step2-select-db.png)

---

## 4. Étapes 3 à 6 : Initialisation à 100 % et fin de l'installation

* **Étape 3 :** Création de la structure de la base, import des données par défaut, génération des clés de sécurité (**100 %**).
* **Étape 4 :** Configuration de la télémétrie d'usage.
* **Étape 5 :** Informations de support GLPI-Network.
* **Étape 6 :** **Installation terminée** avec création des comptes par défaut.

![Initialisation de la base terminée à 100 %](../assets/24-web-install-step3-init-100.png)

![Installation de GLPI 12.0.2 terminée](../assets/27-web-install-step6-completed.png)

---

## 5. Comptes par défaut et actions de sécurisation immédiate

| Rôle | Identifiant | Mot de passe initial | Action recommandée |
| :--- | :--- | :--- | :--- |
| **Administrateur** | `glpi` | `glpi` | Changer immédiatement le mot de passe |
| **Technicien** | `tech` | `tech` | Changer le mot de passe ou désactiver |
| **Utilisateur normal** | `normal` | `normal` | Changer le mot de passe ou désactiver |
| **Post-only** | `post-only` | `postonly` | Changer le mot de passe ou désactiver |
