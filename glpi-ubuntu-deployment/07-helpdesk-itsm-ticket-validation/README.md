# 07 - Validation du Workflow ITSM Helpdesk et Liaison CMDB

## Objectif
Valider l'intégration entre la gestion de parc (CMDB) et le module d'assistance (Helpdesk) de **GLPI 12.0.2** à travers le cycle de vie complet d'un ticket d'incident : création, rattachement à un équipement inventorié automatiquement, suivi technicien, résolution, approbation et clôture.

---

## 1. Ouverture du ticket et rattachement à la machine `ubuntu`

### Pourquoi ?
Associer chaque incident à l'actif matériel concerné permet de tracer l'historique des pannes par machine, d'analyser les récurrences et d'accélérer le diagnostic des techniciens.

### Comment ?
1. Ouvrir **Assistance > Créer un ticket**.
2. Renseigner les paramètres de l'incident :
   * **Entité :** `Entité racine`
   * **Type :** `Incident`
   * **Titre :** `Test inventaire - Lenteur réseau sur la VM ubuntu`
   * **Description :** `Vérification du rattachement matériel et du traitement de ticket dans GLPI 12.0.2.`
   * **Urgence / Impact / Priorité :** `Moyenne`
3. Dans la section **Éléments**, sélectionner **Ordinateur**, rechercher **`ubuntu`** (`VMware-56 4d 7e dd ...`) et cliquer sur **+ Ajouter** (le compteur passe à `Éléments : 1`).
4. Cliquer sur **+ Ajouter** en bas du formulaire pour publier le ticket.

![Formulaire de création du ticket d'incident](../assets/46-helpdesk-create-incident-ticket.png)

![Rattachement de l'ordinateur ubuntu dans la section Éléments](../assets/47-helpdesk-link-ubuntu-asset-to-ticket.png)

---

## 2. Traitement, résolution, approbation et clôture du ticket

### Cycle de vie exécuté sur le Ticket ID 2
1. **Ajout d'un suivi technicien (`Répondre`) :**
   `Diagnostic effectué sur la VM Ubuntu 25.04, interface réseau opérationnelle`
2. **Proposition de solution (`Solution`) :**
   `interface réseau opérationnelle.`
3. **Validation et clôture :**
   Approbation de la solution, faisant passer automatiquement le statut du ticket à **Clos** avec horodatage complet des dates d'ouverture, de résolution et de fermeture.

![Cycle complet du ticket résolu et clos dans GLPI](../assets/48-helpdesk-ticket-resolved-and-closed.png)

---

## 3. Contrôle de la traçabilité sur la fiche de l'actif (`Parc > Ordinateurs > ubuntu`)

En ouvrant l'onglet **Tickets** directement depuis la fiche de la machine **`ubuntu` (ID 2)**, le ticket clôturé apparaît dans la section **1 TICKET LIÉ(S)**, confirmant le fonctionnement bidirectionnel entre l'inventaire automatisé et le Helpdesk GLPI.

![Historique des tickets liés directement visible sur la fiche de la VM ubuntu](../assets/49-ubuntu-asset-linked-tickets-history.png)
