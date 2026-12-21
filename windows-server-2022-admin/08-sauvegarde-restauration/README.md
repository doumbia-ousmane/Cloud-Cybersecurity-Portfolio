# Phase 08 : Sauvegarde et restauration

## Objectif

Protéger les données des utilisateurs (`C:\Partages` sur SRV02) et l'annuaire (état du système de DC01) par des **sauvegardes croisées** (chaque serveur stocke la sauvegarde de l'autre), et **prouver** qu'on sait restaurer.

## Statut de validation (à lire en premier)

| Élément | Statut | Preuve |
|---|---|---|
| Sauvegarde de `C:\Partages` (SRV02) vers DC01 | Validé | `JobState Completed`, `HResult 0`, `NumberOfVersions 1` ; dossier `WindowsImageBackup\SRV02` présent sur DC01 |
| Restauration d'un fichier supprimé, avec contrôle de ses permissions | Validé | fichier de 74 octets récupéré, droits hérités corrects (`DL_RH_Modif` en M, `DL_RH_Lecture` en RX) |
| **Sauvegarde de l'état du système de DC01 (annuaire) vers SRV02** | **Échec, non validée** | arrêt prématuré après 44 minutes (voir étape 7) ; cause non identifiée |
| Restauration de l'annuaire | Non testée | dépend du point précédent |
| Planification automatique des sauvegardes | Non faite | les sauvegardes ont été lancées à la main |
| Conservation de plusieurs versions | Non | une seule version est gardée sur un partage distant |
| Copies instantanées (« versions précédentes » pour les utilisateurs) | Non faites | |
| Restauration directe à l'emplacement d'origine | Non testée | seule la restauration vers un dossier séparé a été faite |

Les GPO ont par ailleurs été sauvegardées séparément en phase 04 (`Backup-GPO`).

## Concepts

| Notion | Explication |
|---|---|
| **Snapshot ≠ sauvegarde** | Un snapshot VMware vit sur le même hôte que la machine ; il aide à revenir en arrière pendant le projet mais ne protège pas d'une perte de l'hôte et ne permet pas de restaurer un seul fichier |
| **Règle 3-2-1** | 3 copies, sur 2 supports différents, dont 1 hors du site |
| **RPO / RTO** | Perte de données maximale acceptable / durée maximale d'interruption acceptable ; ils décident de la fréquence et de la méthode |
| **Sauvegarde Windows Server** | Fonctionnalité intégrée (`Windows-Server-Backup`) : outil `wbadmin` et commandes PowerShell `*-WB*` |
| **État du système** | Base Active Directory, `SYSVOL` (GPO), registre, fichiers de démarrage : ce qu'il faut pour reconstruire un contrôleur de domaine |
| **VSS** | Service de cliché instantané : permet de copier des fichiers en cours d'utilisation de façon cohérente |
| **Restaurer à côté** | Restaurer vers un dossier séparé, vérifier, puis remettre en place : évite d'écraser un fichier plus récent |
| **DSRM** | Mode de restauration des services d'annuaire, nécessaire pour restaurer Active Directory |
| **Âge d'une sauvegarde AD** | Une sauvegarde d'annuaire plus vieille que la durée de vie des objets supprimés (180 jours par défaut, à vérifier dans le domaine) n'est plus utilisable |

## Procédure

### 1. État des lieux (lecture seule, 2026-11-20)

```powershell
Get-Volume | Select-Object DriveLetter, FileSystemLabel, FileSystem, SizeRemaining, Size;
Get-WindowsFeature Windows-Server-Backup | Select-Object Name, InstallState;
```

Constat, sur DC01 et SRV02 : un seul volume utilisable, `C:` (environ 99 Go, environ 87 Go libres sur DC01 et 89 Go sur SRV02), plus une partition réservée, une partition de 595 Mo, `D:` (DVD d'installation, UDF) et `A:`. La fonctionnalité de sauvegarde est `Available` (non installée).

Décision : **sauvegardes croisées** sur partages cachés. Limite : les deux machines sont sur le même hôte physique ; la méthode est correcte, la séparation est partielle.

![Inventaire DC01](../assets/08-inventaire-dc01.png)
![Inventaire SRV02](../assets/08-inventaire-srv02.png)

### 2. Cible des données de SRV02 (sur DC01)

```powershell
New-Item -Path C:\Sauvegardes\SRV02 -ItemType Directory -Force | Out-Null;
icacls C:\Sauvegardes /inheritance:r;
icacls C:\Sauvegardes /grant "*S-1-5-32-544:(OI)(CI)F" "*S-1-5-18:(OI)(CI)F";
$adm = (New-Object System.Security.Principal.SecurityIdentifier "S-1-5-32-544").Translate([System.Security.Principal.NTAccount]).Value;
New-SmbShare -Name 'Sauvegardes-SRV02$' -Path C:\Sauvegardes\SRV02 -FullAccess $adm -EncryptData $true -Description "Cible de sauvegarde des donnees de SRV02";
Get-SmbShareAccess -Name 'Sauvegardes-SRV02$';
icacls C:\Sauvegardes;
```

La sauvegarde de données sensibles est elle-même sensible : dossier réservé aux Administrateurs et à SYSTEM, partage caché (`$` final), trafic chiffré. Résultat : une seule autorisation, `BUILTIN\Administrateurs` en `Full`. Le `$` final fait partie du nom (voir dépannage 027).

![Cible sur DC01](../assets/08-cible-srv02-sur-dc01.png)

### 3. Installer Sauvegarde Windows Server (sur DC01 et SRV02)

```powershell
Install-WindowsFeature Windows-Server-Backup;
Get-WindowsFeature Windows-Server-Backup | Select-Object Name, InstallState;
```

Résultat sur les deux : `Success True`, `Restart Needed No`, `Installed`.

![Installation sur SRV02](../assets/08-installation-wsb-srv02.png)
![Installation sur DC01](../assets/08-installation-wsb-dc01.png)

### 4. Sauvegarde de `C:\Partages` (sur SRV02, 2026-11-20)

```powershell
Test-Path '\\DC01.doumbiacorp.local\Sauvegardes-SRV02$';
$cred = Get-Credential -UserName "DOUMBIACORP\Administrateur" -Message "Compte autorise sur la cible de sauvegarde";
$pol = New-WBPolicy;
$spec = New-WBFileSpec -FileSpec "C:\Partages";
Add-WBFileSpec -Policy $pol -FileSpec $spec;
$cible = New-WBBackupTarget -NetworkPath '\\DC01.doumbiacorp.local\Sauvegardes-SRV02$' -Credential $cred;
Add-WBBackupTarget -Policy $pol -Target $cible;
Start-WBBackup -Policy $pol;
Get-WBJob -Previous 1 | Select-Object JobType, JobState, HResult, StartTime, EndTime;
Get-WBSummary | Select-Object LastSuccessfulBackupTime, LastBackupResultHR, NumberOfVersions;
```

La stratégie se décrit en trois morceaux : **quoi** (`New-WBFileSpec`), **où** (`New-WBBackupTarget`), puis **lancement** (`Start-WBBackup`). Le mot de passe est saisi dans une fenêtre et n'apparaît dans aucune commande ni dans le dépôt.

Résultat : `Completed`, `HResult 0`, de 11:33 à 11:34, `NumberOfVersions 1`, et sur DC01 un dossier `WindowsImageBackup\SRV02\Backup 2026-11-20 113300` avec `Catalog` et `SPPMetadataCache`.

Deux avertissements de l'outil : (1) une sauvegarde sur dossier partagé distant n'est pas protégée de façon sécurisée (atténué par le partage caché, les droits réduits et le chiffrement du trafic ; le chiffrement ne protège pas les fichiers au repos sur le disque de DC01) ; (2) la sauvegarde de fichiers depuis un DVD n'est pas prise en charge (sans objet). Propriétés de la cible : `TargetType Network`, `PreserveExistingBackup False` : **une nouvelle sauvegarde remplace la précédente**.

![Sauvegarde](../assets/08-sauvegarde-partages-1.png)
![Résultat](../assets/08-sauvegarde-partages-1-resultat.png)
![Contenu sur DC01](../assets/08-sauvegarde-sur-dc01.png)

### 5. Fichier de test et deuxième sauvegarde (2026-11-21)

Les dossiers étant vides, un fichier de test est créé avant de sauvegarder de nouveau :

```powershell
"Document RH de test - restauration" | Out-File C:\Partages\RH\test-restauration.txt;
```

Un premier essai a échoué parce que la stratégie `$pol` avait été recréée vide (voir dépannage 025). Après reconstruction complète de la stratégie : `LastSuccessfulBackupTime 21/11/2026 10:49:49`, `LastBackupResultHR 0`, `NumberOfVersions 1`.

![Erreur de stratégie vide](../assets/08-erreur-politique-vide.png)
![Deuxième sauvegarde](../assets/08-sauvegarde-partages-2.png)

### 6. Restauration (sur SRV02)

```powershell
Remove-Item C:\Partages\RH\test-restauration.txt;
Test-Path C:\Partages\RH\test-restauration.txt;
$sets = Get-WBBackupSet -BackupTarget $cible;
$sets | Select-Object BackupTime, VersionId;
$set = $sets | Sort-Object BackupTime -Descending | Select-Object -First 1;
Start-WBFileRecovery -BackupSet $set -SourcePath "C:\Partages\RH\test-restauration.txt" -TargetPath "C:\Restauration" -Option CreateCopy;
```

Le dossier de destination `C:\Restauration` n'existait pas, d'où l'échec « Chemin d'accès spécifié non valide » (voir dépannage 026). La restauration a réussi vers `C:\Recovery` (dossier système Windows existant, à éviter) : le fichier est récupéré **à plat** (pas d'arborescence), 74 octets. Il a ensuite été remis dans `RH`, la copie de travail supprimée de `C:\Recovery` (qui ne contient plus que `ReAgentOld.xml`, fichier de Windows) :

```powershell
Copy-Item C:\Recovery\test-restauration.txt C:\Partages\RH\test-restauration.txt;
Remove-Item C:\Recovery\test-restauration.txt;
icacls C:\Partages\RH\test-restauration.txt;
```

Résultat : fichier de 74 octets avec sa date d'origine ; permissions **héritées** du dossier : `DL_RH_Modif:(I)(M)`, `DL_RH_Lecture:(I)(RX)`, `Système` et `Administrateurs` en `(I)(F)`. Le contenu lu par `Get-Content` n'apparaît pas sur la capture (taille et date concordent).

![Test de restauration](../assets/08-test-restauration.png)
![Vérification](../assets/08-restauration-verification.png)

### 7. Sauvegarde de l'état du système de DC01 (2026-12-11) : échec

Cible sur SRV02 (même méthode qu'à l'étape 2) : dossier `C:\Sauvegardes\DC01`, partage caché `Sauvegardes-DC01$`, administrateurs seuls, chiffrement. Puis, sur DC01 :

```powershell
Test-Path '\\SRV02.doumbiacorp.local\Sauvegardes-DC01$';
wbadmin start systemstatebackup '-backupTarget:\\SRV02.doumbiacorp.local\Sauvegardes-DC01$' -quiet;
```

La cible est joignable (`True`), la sauvegarde démarre le 11/12/2026 à 10:02 (le format de `wbadmin` est jour/mois/année) et **s'arrête prématurément à 10:46** : « Échec de la sauvegarde de l'état du système ». Messages finaux : « L'opération a réussi. La sauvegarde Windows ne peut pas démonter l'image de sauvegarde. Le périphérique n'est pas prêt. » (le « a réussi » désigne la dernière action de nettoyage, pas la sauvegarde). Journaux sur DC01 : `C:\Windows\Logs\WindowsServerBackup\Backup-11-12-2026_10-02-27.log` et `Backup_Error-11-12-2026_10-02-27.log`.

### 7 bis. Diagnostic (2026-12-17) : cause toujours non identifiée

**Constats, sur DC01** : le journal d'erreurs indique une erreur d'écriture `0x800701b1` (« un périphérique qui n'existe pas ») sur un fichier de l'image ; l'événement 5 donne ensuite `0x8078014C` (démontage de l'image impossible), probablement une conséquence. Les rédacteurs VSS sont tous stables au moment du contrôle (ce qui ne prouve rien pour le 11 décembre) et `C:` a environ 87 Go libres.

**Constats, sur SRV02** (11 décembre, 09:30 à 11:30) : démarrage à 09:52:45, avant la sauvegarde ; aucun arrêt, redémarrage ou arrêt brutal pendant l'opération ; un seul avertissement disque (événement 153, opération d'E/S retentée) à 10:03:21 ; les erreurs DNS, GPO et NTP de 09:53 sont celles d'un démarrage pendant que DC01 n'était pas prêt.

**Conclusion honnête** : l'hypothèse d'un redémarrage de SRV02 est écartée ; l'espace libre de SRV02, la connectivité SMB et la taille de l'image partielle n'ont **pas** été vérifiés. L'avertissement disque est un indice isolé, rien ne le relie à l'échec. La sauvegarde de l'état du système de DC01 reste **non validée**.

**Suite proposée (non faite)** : lire le journal `Microsoft-Windows-SMBClient/Connectivity` et le journal système de DC01 entre 10:00 et 10:50, vérifier `Get-Volume` et la taille des fichiers de `C:\Sauvegardes\DC01` sur SRV02, puis, à défaut, utiliser une cible locale (disque virtuel dédié ajouté à DC01).

![Journaux DC01](../assets/08-diag-journaux-dc01.png)
![VSS](../assets/08-diag-vss-1.png)
![VSS et volumes](../assets/08-diag-vss-2-volumes.png)
![Journal système SRV02](../assets/08-diag-srv02-systeme-1.png)
![Journal système SRV02 (suite)](../assets/08-diag-srv02-systeme-2.png)
![Journal système SRV02 (fin)](../assets/08-diag-srv02-systeme-3.png)
![Démarrage de SRV02](../assets/08-diag-srv02-demarrage.png)

Avant ce diagnostic : **La cause n'a pas été identifiée** : les journaux n'ont pas été lus et le diagnostic prévu n'a pas été lancé (la phase a été clôturée à ce stade). Hypothèses non vérifiées : liaison réseau instable du lab, redémarrage ou mise en veille de SRV02 pendant l'opération, espace insuffisant sur `C:` de SRV02, problème de cliché VSS sur DC01. Diagnostic prévu : lire le journal d'erreurs et le journal `Microsoft-Windows-Backup` sur DC01, puis l'uptime de SRV02, l'espace libre et les fichiers écrits sur SRV02. Alternative : cible locale (disque virtuel dédié ajouté à DC01), qui élimine le réseau comme cause possible.

![Cible sur SRV02](../assets/08-cible-dc01-sur-srv02.png)
![Cible joignable](../assets/08-test-path-cible-dc01.png)
![Démarrage](../assets/08-etat-systeme-demarrage.png)
![Échec](../assets/08-etat-systeme-echec.png)

## Points ouverts

1. **Sauvegarde de l'état du système de DC01 non réussie** ; restauration de l'annuaire jamais testée. Sans elle, la perte de DC01 ferait perdre les comptes, les groupes et les GPO ; seules les GPO (phase 04) et les scripts et données de création des utilisateurs du dépôt (`scripts/New-DoumbiaUsers.ps1`, `data/utilisateurs.csv`) permettraient de reconstruire une partie du domaine.
2. Aucune planification : les sauvegardes dépendent d'un lancement manuel.
3. Une seule version conservée (cible distante).
4. Copies instantanées (VSS) pour les « versions précédentes » non configurées.
5. Restauration directe à l'emplacement d'origine non testée.

## Choix de lab et limites

- Les deux serveurs sont sur le même hôte : en production, serveur ou stockage de sauvegarde **dédié**, copie hors site, règle 3-2-1.
- Disque de sauvegarde dédié en production (plusieurs versions conservées, pas de partage distant à version unique).
- Fichiers de sauvegarde non chiffrés au repos : en production, disque chiffré (BitLocker) et accès restreint à la cible.
- La restauration d'Active Directory exige le mode DSRM et un snapshot préalable pour un test : à documenter et à tester sur une copie.
- Un test de restauration régulier (et non unique) fait partie de la procédure.

## Bonnes pratiques

- Une sauvegarde n'est validée que par une **restauration réussie**.
- Ne jamais sauvegarder sur le disque qu'on protège.
- Restaurer à côté, vérifier le contenu et les permissions, puis remettre en place.
- Créer le dossier de destination avant de restaurer ; éviter les dossiers système comme `C:\Recovery`.
- Vérifier que le `$` final d'un partage caché figure dans la commande saisie.
- Noter la limite d'une sauvegarde sans test, ou d'un test sans sauvegarde de l'annuaire.

## Prochaine étape

Reprendre le point ouvert n° 1 (diagnostic et sauvegarde de l'état du système), puis la phase 09 (services avancés), puis le document de référence consolidé (simulation et production).
