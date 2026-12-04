# 06 - Activation de l'Inventaire et Déploiement Multi-OS de GLPI-Agent 1.21

## Objectif
Activer la réception d'inventaire natif dans **GLPI 12.0.2** et déployer **GLPI-Agent 1.21** sur deux environnements clients distincts (**Windows 11** et **Ubuntu 25.04**) afin de remonter automatiquement le matériel, les volumes, les interfaces réseau et les logiciels dans la CMDB.

---

## 1. Activation de la réception d'inventaire dans GLPI

### Pourquoi ?
Par défaut, la réception d'inventaire automatique est désactivée dans GLPI. Tant qu'elle n'est pas activée dans **Administration > Inventaire**, les requêtes envoyées par les agents ne créent aucune fiche dans **Parc > Ordinateurs**.

### Quand ?
Immédiatement après la fin de l'assistant d'installation web, avant de forcer les premiers inventaires clients.

### Comment ?
1. Ouvrir **Administration > Inventaire** (`http://192.168.139.133/Inventory/Configuration`).
2. Activer l'interrupteur **Inventaire activé**.
3. Sélectionner **Aucun (non recommandé)** pour l'**Authentification des agents** dans le cadre du laboratoire interne (ou configurer OAuth / Authentification basique en production).
4. Cliquer sur **Sauvegarder**.

![Liste des ordinateurs vide avant activation](../assets/33-glpi-computers-empty-before-activation.png)

![Activation de l'inventaire dans Administration](../assets/34-glpi-admin-inventory-activation.png)

---

## 2. Déploiement du client Windows 11 (`PC_OUSMANE`)

### Comment ?
1. Exécuter l'installateur **GLPI Agent 1.21 Setup** (`.msi`), choisir le profil **Typical**.
2. Dans **Remote Targets**, renseigner l'URL du serveur GLPI :
   ```text
   http://192.168.139.133
   ```
3. Forcer la première remontée depuis PowerShell (Administrateur) :
   ```powershell
   & "C:\Program Files\GLPI-Agent\glpi-agent.bat" --force
   ```
4. Contrôler l'interface locale de l'agent sur `http://localhost:62354` (`The current status is waiting`).

![Choix du type d'installation Typical](../assets/28-win-glpi-agent-setup-type.png)

![Configuration de la cible distante GLPI](../assets/30-win-glpi-agent-remote-target-url.png)

![Exécution forcée de l'agent sous PowerShell](../assets/31-win-glpi-agent-force-powershell.png)

![Interface web locale de GLPI-Agent sur le port 62354](../assets/32-win-glpi-agent-localhost-62354.png)

![Poste Windows PC_OUSMANE remonté dans GLPI](../assets/35-glpi-computers-pc-ousmane-inventoried.png)

---

## 3. Déploiement du client Linux Ubuntu 25.04 (`ubuntu`)

### Comment ?
1. Installer le paquet Snap **GLPI-Agent 1.21** sur la VM Ubuntu 25.04 :
   ```bash
   sudo snap install --classic --dangerous glpi-agent_1.21_amd64.snap
   ```
2. Configurer l'adresse du serveur GLPI cible et forcer l'inventaire :
   ```bash
   sudo snap set glpi-agent server=http://192.168.139.133/
   sudo glpi-agent --force
   ```
3. Vérifier que le démon tourne en arrière-plan (`enabled` / `active`) et répond sur le port `62354` :
   ```bash
   snap services glpi-agent
   curl -s http://localhost:62354/ | grep -i "GLPI Agent"
   ```

![Installation Snap et remontée forcée sous Ubuntu 25.04](../assets/36-ubuntu-snap-install-glpi-agent-force.png)

![Vérification du service glpi-agent.daemon et du endpoint HTTP local](../assets/45-ubuntu-snap-service-active-curl-check.png)

---

## 4. Audit complet du parc multi-OS dans GLPI 12.0.2

Les deux postes (**`PC_OUSMANE`** sous Windows 11 Famille et **`ubuntu`** sous Ubuntu 25.04) apparaissent dans **Parc > Ordinateurs** avec leurs fiches CMDB détaillées :
* **Général :** Fabricant (`VMware, Inc.`), modèle (`VMware Virtual Platform`), UUID et numéro de série.
* **Composants :** 54 composants matériels détectés (CPU `AMD Ryzen 7 5700U`, BIOS Phoenix, carte graphique VMware SVGA II).
* **Volumes & Réseau :** Partitions montées (`/`, `/target` 68.35 Gio ext4) et interfaces réseau (`lo`, `ens33` à 1 Gbps).
* **Logiciels & Agent :** 1 864 paquets inventoriés et dernier contact confirmé par `GLPI-Agent_v1.21`.

![Vue globale du parc multi-OS Windows et Ubuntu](../assets/37-glpi-computers-multi-os-win-ubuntu.png)

![Fiche générale de l'ordinateur ubuntu (ID 2)](../assets/38-ubuntu-asset-general-details.png)

![Composants matériels inventoriés](../assets/39-ubuntu-asset-hardware-components.png)

![Volumes et partitions détectés](../assets/40-ubuntu-asset-volumes-partitions.png)

![Ports réseau et interface ens33](../assets/41-ubuntu-asset-network-ports.png)

![Logiciels et paquets Ubuntu remontés](../assets/42-ubuntu-asset-installed-software.png)

![Informations d'inventaire et agent GLPI-Agent_v1.21](../assets/43-ubuntu-asset-inventory-agent-info.png)
