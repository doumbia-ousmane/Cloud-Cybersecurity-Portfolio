# Phase 09 : Services avancés

## Avancement

| Partie | Sujet | Statut |
|---|---|---|
| 9.1 | Deuxième contrôleur de domaine (DC02) | **Validée** (limites ci-dessous) |
| 9.2 | Serveur web IIS sur SRV02 | **Validée** (HTTP) |
| 9.3 | WSUS | Étude seulement, **non installé ni testé** |

## 9.1 Deuxième contrôleur de domaine

### Objectif, et quand le faire

Ne plus dépendre d'un seul contrôleur : si DC01 tombe, l'annuaire, le DNS et l'authentification restent disponibles. À mettre en place dès qu'un domaine porte une activité réelle.

**Un deuxième DC n'est pas une sauvegarde** : une suppression accidentelle se réplique aussi.

### Concepts

| Notion | Explication |
|---|---|
| Réplication | Les DC échangent les modifications de l'annuaire et de SYSVOL |
| Catalogue global | DC qui détient un index de tous les objets de la forêt |
| Rôles FSMO | Cinq rôles uniques ; ils restent ici sur DC01 |
| DSRM | Mode de réparation d'un DC, protégé par son propre mot de passe |
| Canal sécurisé | Relation de confiance entre une machine membre et le domaine |

### Procédure

**1. Contrôler DC01** (lecture seule) : `dcdiag /q`, `netdom query fsmo`, services, partages, DNS.

![Contrôle de DC01](../assets/09-controle-dc01.png)

**2. Préparer DC02** : nouveau nœud (jamais une copie d'un disque existant), 2 Go de RAM, relié à `Switch1`.

```powershell
Rename-Computer -NewName DC02 -Restart;
New-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 192.168.10.12 -PrefixLength 24 -DefaultGateway 192.168.10.1;
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 192.168.10.10;
Set-TimeZone -Id "Greenwich Standard Time";
```

Vérification : ping de DC01, résolution du domaine, SID local (`whoami /user`) différent du SID du domaine (`(Get-ADDomain).DomainSID.Value`).

![SID du domaine](../assets/09-sid-domaine.png)
![Adresse de DC02](../assets/09-dc02-ip.png)
![Vérifications de DC02](../assets/09-dc02-verif.png)

**3. Installer le rôle, tester, promouvoir**

```powershell
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools;
$cred = Get-Credential "DOUMBIACORP\Administrateur";
$mdp = Read-Host "Mot de passe DSRM" -AsSecureString;
Test-ADDSDomainControllerInstallation -DomainName "doumbiacorp.local" -InstallDns -Credential $cred -SafeModeAdministratorPassword $mdp;
Install-ADDSDomainController -DomainName "doumbiacorp.local" -InstallDns -Credential $cred -SafeModeAdministratorPassword $mdp -Force;
```

Le test a d'abord échoué (voir dépannage 029). La promotion elle-même n'a pas de capture ; son résultat est vérifié à l'étape 4.

![Test en échec](../assets/09-test-promotion-echec.png)
![Test réussi](../assets/09-test-promotion-ok.png)

**4. Vérifier la réplication**

```powershell
Get-ADDomainController -Filter * | Select-Object Name,IPv4Address,IsGlobalCatalog;
repadmin /replsummary;
Get-SmbShare SYSVOL,NETLOGON;
```

Résultat : DC01 et DC02 catalogues globaux, 0 échec sur 5, SYSVOL et NETLOGON présents sur DC02.

![Réplication](../assets/09-replication.png)

**5. DNS redondant**

| Machine | DNS |
|---|---|
| DC01 | 192.168.10.12, puis 127.0.0.1 |
| DC02 | 192.168.10.10, puis 127.0.0.1 |
| SRV02 | 192.168.10.10, puis 192.168.10.12 |
| Postes (option DHCP 6) | 192.168.10.10, 192.168.10.12 (confirmé sur CL01) |

Sur DC02, les redirecteurs `1.1.1.1` et `8.8.8.8` ont été réglés (ils sont propres à chaque serveur DNS).

![DNS de DC02](../assets/09-dns-dc02.png)
![DNS et DHCP de DC01](../assets/09-dns-dhcp-dc01.png)

### Test de panne (DC01 éteint)

| Vérification | Résultat |
|---|---|
| SRV02 trouve un contrôleur (`nltest /dsgetdc ... /force`) | DC02 |
| Modification d'un utilisateur sur DC02 | Réussie |
| Canal sécurisé de SRV02, premier essai | **False** (dépannage 030) |
| Après `nltest /sc_reset` | True (réparation manuelle) |
| Après redémarrage de SRV02, DC01 toujours éteint | **True sans intervention** |
| Retour de DC01 | Modification reçue, 0 échec, `dcdiag /q` sans message |

![Canal en échec](../assets/09-panne-canal-false.png)
![Modification sur DC02](../assets/09-panne-modification-dc02.png)
![Réinitialisation](../assets/09-panne-sc-reset.png)
![Après redémarrage](../assets/09-panne-apres-redemarrage.png)
![Retour de DC01](../assets/09-retour-dc01.png)

### Limites et points ouverts

- DHCP uniquement sur DC01 : sans lui, pas de nouveau bail.
- Rôles FSMO sur DC01 ; leur transfert ou leur saisie n'a pas été testé.
- CL01 reçoit les deux DNS ; son ouverture de session avec DC01 éteint n’est pas testée.
- Les deux DC sont sur le même hôte physique.
- DC02 ne reçoit pas la GPO des serveurs et n'a pas de sauvegarde.
- La sauvegarde de l'état du système de DC01 reste en échec (phase 08).

### Bonnes pratiques

- Configurer les deux DNS **avant** de tester une panne.
- Ne jamais restaurer le snapshot d'un seul DC ; si le lab doit revenir en arrière, ramener toutes les machines au même point.
- Conserver le mot de passe DSRM dans un coffre, hors du dépôt.

## 9.2 Serveur web IIS (intranet)

**Pourquoi** : publier une page interne sous un nom. **Quand** : quand l'entreprise a besoin d'un portail ou d'une application web. En production, on évite de l'installer sur un serveur de fichiers ; ici c'est un compromis dû à la mémoire du lab.

Sur SRV02 :

```powershell
Install-WindowsFeature Web-Server -IncludeManagementTools;
Get-Service W3SVC;
Get-NetTCPConnection -LocalPort 80 -State Listen;
Invoke-WebRequest http://localhost -UseBasicParsing | Select-Object StatusCode;
Set-Content -Path C:\inetpub\wwwroot\index.html -Value "Bienvenue sur l'intranet de DoumbiaCorp (SRV02)";
```

Sur DC01 :

```powershell
Add-DnsServerResourceRecordA -ZoneName doumbiacorp.local -Name intranet -IPv4Address 192.168.10.11;
Resolve-DnsName intranet.doumbiacorp.local -Server 192.168.10.12;
```

Depuis CL01 : `Invoke-WebRequest http://intranet.doumbiacorp.local -UseBasicParsing`.

**Résultat** : service actif, port 80 à l'écoute, `200` en local et depuis CL01 avec le texte attendu ; l'enregistrement DNS est répondu par DC02. Deux délais dépassés au début : DC02 n'était pas démarré.

![Installation](../assets/09-iis-installation.png)
![Page](../assets/09-iis-page.png)
![DNS](../assets/09-iis-dns.png)
![Test depuis CL01](../assets/09-iis-cl01.png)

**Limites** : HTTP sans chiffrement ni authentification ; les règles de pare-feu HTTPS sont activées mais aucun certificat n'a été configuré. En production : HTTPS avec certificat, suppression des ports inutiles, journaux surveillés.

## 9.3 WSUS (étude, non réalisé)

**Rôle** : WSUS télécharge les mises à jour Microsoft une fois, l'administrateur les approuve, puis les postes les installent depuis le réseau local.

**Quand** : parc devant contrôler l'approbation des mises à jour ou économiser la bande passante.

**Pourquoi non installé** : besoin important en disque et en Internet pour ce lab. Microsoft l'a déclaré obsolète en 2024 : encore présent dans Windows Server 2022, mais sans nouvelles fonctionnalités.

**Démarche si on le déploie** : rôle `UpdateServices` sur un serveur dédié, choix des produits et langues (limiter), synchronisation, groupes d'ordinateurs, approbation sur un groupe pilote, GPO indiquant l'adresse WSUS. Alternatives à étudier : Windows Update for Business, Azure Update Manager, Intune.
