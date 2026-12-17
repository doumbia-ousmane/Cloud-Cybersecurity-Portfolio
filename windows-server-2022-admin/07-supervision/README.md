# Phase 07 : Supervision et journaux

## Objectif

Faire en sorte que les événements de sécurité importants de `SRV02` soient **copiés sur une autre machine** (`DC01`), pour qu'un attaquant qui compromettrait SRV02 ne puisse pas effacer toutes les preuves, et produire un **bilan de santé quotidien** du serveur.

## Statut de validation (à lire en premier)

| Élément | Statut | Preuve |
|---|---|---|
| Service collecteur activé sur DC01 | Validé | `Wecsvc` passe de `Stopped/Manual` à `Running/Automatic` |
| Droits de lecture du journal Sécurité par la collecte | Validé, après redémarrage des machines | des événements 4663 et 4625 de SRV02 sont présents dans `ForwardedEvents` |
| Abonnement actif | Validé | `RunTimeStatus: Active`, `LastError: 0` (abonnement et source) |
| Collecte d'un journal sans contrainte de droits (Système, événement 7036) | Validé | `numberOfLogRecords` passe de 1 à 4 |
| **Collecte en temps réel du journal Sécurité** | **Non validé** | un 4625 créé sur SRV02 le 18/11 à 22:10 n'est pas arrivé ; le nombre d'enregistrements reste à 350 sur 60 s |
| Effacement du journal Sécurité (événement 1102) retrouvé sur DC01 | Non testé | dépend du point précédent |
| Script de bilan de santé | Validé | rapport complet, voir plus bas |
| Tâche planifiée | Validée | `LastTaskResult 0` et nouveau rapport à 12:45 |

## Concepts

| Notion | Explication |
|---|---|
| **WEF** (*Windows Event Forwarding*) | Mécanisme intégré à Windows pour copier des événements d'une machine vers une autre, sans logiciel supplémentaire |
| **Collecteur / source** | Le collecteur (DC01) reçoit ; la source (SRV02) envoie |
| **Abonnement** | La consigne du collecteur : de quelle machine, quels événements, vers quel journal |
| **Initié par le collecteur / par la source** | Le collecteur va chercher les événements (simple pour peu de machines) ou les sources se déclarent par GPO (adapté à un grand parc) |
| **`ForwardedEvents`** | Le journal du collecteur qui ne contient que les événements reçus |
| **Marque-page** (*bookmark*) | Enregistrement technique (événement 111) qui note où en est la lecture ; ce n'est pas un événement de sécurité |
| **WinRM** | Gestion à distance Windows, qui porte le transfert |
| **Event Log Readers** | Groupe local autorisé à lire les journaux, sans les modifier |
| **`NETWORK SERVICE`** | Compte de service sous lequel tourne WinRM ; il doit pouvoir lire le journal Sécurité |
| **UTC et fuseau horaire** | Les horloges se comparent en UTC ; un fuseau différent ne casse pas l'authentification, mais complique la lecture des journaux |
| **Tâche planifiée sous SYSTEM** | S'exécute sans session ouverte et sans mot de passe stocké |

## Architecture et choix

- **DC01 est le collecteur, SRV02 la source.** Le lab n'a pas la mémoire pour une machine de plus, et un contrôleur de domaine est mieux protégé qu'un serveur de fichiers.
- **Abonnement initié par le collecteur** : le plus simple pour une seule source.
- Événements copiés (journal Sécurité) : **1102** (journal effacé), **4624** (ouverture de session), **4625** (échec), **4663** (accès à un objet), **4732** (ajout à un groupe local), **5140** (accès à un partage).

## Procédure

### 1. Activer le collecteur (sur DC01)

```powershell
Get-Service WinRM, Wecsvc | Select-Object Name, Status, StartType
wecutil qc /q
Get-Service Wecsvc | Select-Object Name, Status, StartType
```

![Collecteur activé](../assets/07-collecteur-wecsvc.png)

### 2. Autoriser la lecture des journaux (sur SRV02)

```powershell
Add-LocalGroupMember -SID S-1-5-32-573 -Member 'DOUMBIACORP\DC01$'

$ns = (New-Object System.Security.Principal.SecurityIdentifier "S-1-5-20").Translate([System.Security.Principal.NTAccount]).Value
Add-LocalGroupMember -SID S-1-5-32-573 -Member $ns
Get-LocalGroupMember -SID S-1-5-32-573 | Select-Object Name
```

Le groupe `Event Log Readers` (SID `S-1-5-32-573`) reçoit le compte machine de DC01 **et** `NETWORK SERVICE` (SID `S-1-5-20`). Le redémarrage du service WinRM seul n'a pas suffi : l'erreur 5004 a persisté jusqu'au **redémarrage des deux machines**. La cause exacte (groupe ajouté ou redémarrage) n'est pas isolée, les deux changements ayant été faits ensemble. Voir dépannage 021.

![DC01 dans Event Log Readers](../assets/07-event-log-readers-dc01.png)
![NETWORK SERVICE ajouté](../assets/07-network-service-event-log-readers.png)

### 3. Vérifier les horloges et les fuseaux

Comparer l'heure UTC des deux machines :

```powershell
Get-TimeZone | Select-Object Id, DisplayName
(Get-Date).ToUniversalTime().ToString("HH:mm:ss 'UTC'")
```

Constat : DC01 en `Greenwich Standard Time` (UTC+00:00), SRV02 en `Romance Standard Time` (UTC+01:00), mais heures UTC cohérentes. Pas de dérive d'horloge ; SRV02 se synchronise sur DC01 (`w32tm /query /status`, source `DC01.doumbiacorp.local`, couche 2). Correction : `Set-TimeZone -Id "Greenwich Standard Time"` sur SRV02. DC01 prend sa propre horloge pour référence (`Local CMOS Clock`, couche 1), faute de source NTP externe. Voir dépannage 020.

![Fuseau DC01](../assets/07-fuseau-dc01.png)
![Fuseau SRV02](../assets/07-fuseau-srv02.png)
![w32tm DC01](../assets/07-heure-w32tm-dc01.png)
![w32tm SRV02](../assets/07-heure-w32tm-srv02.png)

### 4. Créer l'abonnement (sur DC01, Observateur d'événements)

*Abonnements, Créer un abonnement* :

| Paramètre | Valeur |
|---|---|
| Nom | `DoumbiaCorp-SRV02-Securite` |
| Journal de destination | `ForwardedEvents` |
| Type | Initié par le collecteur |
| Ordinateur source | `SRV02` (bouton *Tester*) |
| Événements | journal Sécurité, identifiants `1102,4624,4625,4663,4732,5140` |
| Optimisation de la remise | Minimiser la latence |

Configuration relevée par `wecutil gs` : `SubscriptionType CollectorInitiated`, `ConfigurationMode MinLatency`, `DeliveryMode Push`, `DeliveryMaxLatencyTime 30000`, `HeartbeatInterval 3600000`, `ReadExistingEvents false`, `TransportName HTTP`, `ContentFormat RenderedText`, `Locale fr-FR`, `LogFile ForwardedEvents`.

**Attention** : la liste saisie à l'origine contenait `4626` à la place de `4625` (faute de saisie, repérée avec `wecutil gs`) ; elle a été corrigée dans l'interface, mais la configuration corrigée n'a pas été ré-exportée. Voir dépannage 022.

Le bouton *Tester* a d'abord échoué avec « L'heure et la date ne sont pas les mêmes entre le client et le serveur » (SRV02 venait de redémarrer ; cause non prouvée, probablement une horloge pas encore recalée). L'étape a été sautée et l'abonnement vérifié par `wecutil gr`.

![Erreur du test](../assets/07-erreur-test-abonnement-heure.png)
![Configuration de l'abonnement](../assets/07-abonnement-config.png)

### 5. Diagnostic de l'erreur 5004

`wecutil gr DoumbiaCorp-SRV02-Securite` : abonnement `Active`, mais source SRV02 en `Trying`, erreur **5004** (« la requête ne retourne pas de chaîne Active Channel »). Le journal `Microsoft-Windows-Forwarding/Operational` de SRV02 contient des erreurs 102 répétées et un avertissement 101 (« un ou plusieurs canaux dans la requête sont actuellement illisibles »).

Vérifications faites : le droit de lecture du journal Sécurité existe pour `Event Log Readers` (`(A;;0x1;;;S-1-5-32-573)` dans `wevtutil gl Security`) ; `DC01$` en est membre. Un **test avec le journal Système** (requête temporaire sur l'événement 7036, `Restart-Service W32Time` sur SRV02) a donné une source `Active` sans erreur et un nombre d'enregistrements passé de 1 à 4 : le mécanisme fonctionne, le blocage est propre au journal Sécurité. Hypothèse retenue : lecture sous `NETWORK SERVICE` ; correction : ajout au groupe puis redémarrage (étape 2).

![Abonnement en erreur 5004](../assets/07-abonnement-etat-5004.png)
![Droits du journal Sécurité](../assets/07-channelaccess-securite.png)
![Journal de transmission de SRV02](../assets/07-journal-transmission-erreurs-102.png)
![Test avec le journal Système](../assets/07-test-systeme-resultat.png)
![Erreur 5004 après redémarrage de WinRM seul](../assets/07-erreur-5004-apres-redemarrage-winrm.png)

### 6. Ce que contient `ForwardedEvents`

- Un enregistrement unique de type **111 (`SubscriptionBookmarkEvent`)** : un marque-page, pas un événement de sécurité. Il explique l'erreur de `Get-WinEvent` (« We do not have 18 variants... ») et l'échec de `wevtutil /f:text` (`Error=13`). Dépannage 023.
- Après redémarrage des machines : des événements **4663** du 13/11/2026 (10:46:33 puis 10:47:04) et des **4625** du 09/11 et du 13/11, soit des événements **anciens**, alors que l'abonnement était réglé sur `ReadExistingEvents false` (comportement non expliqué).
- Un 4625 créé le 18/11 à 22:10:25 sur SRV02 n'est **pas arrivé** sur DC01 ; `RecordCount` reste à **350** pendant 60 secondes, abonnement et source `Active`, `LastError 0`.

La remise à zéro de l'abonnement (`wecutil gs ... /format:XML` pour l'exporter, `wecutil ds`, `wecutil cs`) a été envisagée mais **non réalisée**.

![ForwardedEvents vide](../assets/07-forwardedevents-vide.png)
![Marque-page 111](../assets/07-evenement-111-marque-page.png)
![Événements 4663 anciens](../assets/07-forwardedevents-4663-anciens.png)
![Événements 4625 anciens](../assets/07-forwardedevents-4625-anciens.png)
![4625 du jour sur SRV02](../assets/07-srv02-4625-du-jour.png)
![Dernier événement reçu sur DC01](../assets/07-dc01-dernier-evenement.png)
![Nombre d'enregistrements stable](../assets/07-recordcount-stable.png)

### 7. Bilan de santé automatique (sur SRV02)

Script : [`../scripts/Get-Bilan.ps1`](../scripts/Get-Bilan.ps1), déposé dans `C:\Scripts`, rapports dans `C:\Rapports` (30 jours conservés). Il mesure la disponibilité, la charge, la mémoire, l'espace disque, liste les services automatiques arrêtés, compte les échecs 4625 des dernières 24 heures et liste les partages. **En cas d'échec de lecture, il écrit `ERREUR de lecture` au lieu d'un 0 rassurant.**

Rapport du 19/11/2026 : démarré depuis 1 h, processeur 0 %, mémoire libre 44,2 %, `C:` 89,2 % libre, 3 services automatiques arrêtés (`edgeupdate`, `RemoteRegistry`, `sppsvc`), 8 échecs 4625 sur 24 h, 4 partages. `edgeupdate` et `sppsvc` s'arrêtent d'eux-mêmes quand ils n'ont rien à faire. `RemoteRegistry` est un candidat à la désactivation par GPO (non fait).

Planification (tâche `Bilan-Sante-Quotidien`, compte SYSTEM, tous les jours à 07:00) :

```powershell
$action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -File C:\Scripts\Get-Bilan.ps1";
$declencheur = New-ScheduledTaskTrigger -Daily -At 07:00;
Register-ScheduledTask -TaskName "Bilan-Sante-Quotidien" -Action $action -Trigger $declencheur -User "SYSTEM" -RunLevel Highest -Description "Bilan de sante quotidien (phase 07)" -Force;
Start-ScheduledTask -TaskName "Bilan-Sante-Quotidien";
```

Résultat : `LastTaskResult 0` et nouveau rapport `bilan-SRV02-2026-11-19_12-45.txt`.

Trois essais ont été nécessaires (le collage dans la console a altéré le script : caractères `<`, `>` et `_` perdus, lignes fusionnées). Dépannage 024.

![Tâche planifiée](../assets/07-tache-planifiee.png)
![Rapport, essai 3](../assets/07-bilan-essai3-rapport.png)
![Rapport, essai 1](../assets/07-bilan-essai1-rapport.png)

## Points ouverts

1. **Collecte en temps réel non validée** (voir statut). À faire : exporter, supprimer et recréer l'abonnement, retester avec un événement frais, puis tester l'effacement du journal (événement 1102).
2. Cause exacte de la levée de l'erreur 5004 non isolée (groupe `NETWORK SERVICE` ou redémarrage).
3. Cause de la lecture d'événements anciens malgré `ReadExistingEvents false` non expliquée.

## Choix de lab et limites

- DC01 sert de collecteur : en production, un **serveur dédié** (un contrôleur de domaine ne devrait pas porter cette charge).
- Abonnement initié par le collecteur pour une source ; pour un parc, abonnement **initié par les sources** configuré par GPO.
- DC01 prend sa propre horloge pour référence : en production, **source NTP externe fiable** sur l'émulateur PDC.
- Les rapports restent sur le disque du serveur : en production, envoi vers un outil central (messagerie, SIEM).
- `RemoteRegistry` non désactivé ; liste d'exceptions connues du script (`edgeupdate`, `sppsvc`) non gérée.
- Les 4624 sont nombreux : en production, filtrer avant de les copier.

## Bonnes pratiques

- Distinguer « réglage reçu » de « réglage appliqué » ; après avoir modifié le groupe d'un compte de service, redémarrer la machine.
- Relire la liste des identifiants d'une requête (une seule faute change l'événement collecté).
- Tester avec un événement **créé après** la mise en place, pas seulement avec l'historique.
- Un script de supervision doit signaler ses propres échecs.

## Prochaine étape

Snapshot VMware `Phase07-OK`, puis phase 08 (sauvegarde et restauration).
