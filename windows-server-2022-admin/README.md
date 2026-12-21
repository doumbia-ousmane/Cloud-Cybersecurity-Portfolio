# Administration Windows Server 2022 : projet DoumbiaCorp

Projet pratique et documenté d'administration système Windows Server 2022, réalisé de A à Z dans un lab GNS3 / VMware.
L'objectif : construire l'infrastructure d'une entreprise fictive comme le ferait un administrateur système en entreprise, et documenter chaque étape (concepts, procédure, commandes PowerShell, vérification, problèmes rencontrés).

## Scénario

**DoumbiaCorp** est une PME fictive de 50 utilisateurs répartis en trois services : RH, Finance et IT.
Domaine Active Directory : `doumbiacorp.local`.

## Topologie

![Architecture du lab DoumbiaCorp](assets/topologie-lab.png)

```mermaid
graph LR
    NET((Internet)) --- NAT[Noeud NAT GNS3]
    NAT ---|ether1| GW[MikroTik CHR<br/>GW-DOUMBIACORP<br/>192.168.10.1]
    GW ---|ether2| SW[Ethernet switch]
    SW --- DC01[DC01<br/>Windows Server 2022<br/>192.168.10.10]
    SW --- DC02[DC02<br/>Windows Server 2022<br/>192.168.10.12]
    SW --- SRV02[SRV02<br/>Windows Server 2022<br/>192.168.10.11]
    SW --- CL01[CL01<br/>Windows 10<br/>DHCP]
```

Détails : [docs/architecture.md](docs/architecture.md) et [docs/plan-adressage.md](docs/plan-adressage.md).

## Environnement

| Élément | Valeur |
|---|---|
| Hyperviseur | VMware Workstation |
| Simulateur | GNS3 2.2.61 + GNS3 VM |
| Serveurs | Windows Server 2022 |
| Client | Windows 10 |
| Routeur / passerelle | MikroTik CHR 7.16 |
| Automatisation | PowerShell |

## Avancement

| Phase | Sujet | Statut |
|---|---|---|
| 00 | [Préparation du lab](00-lab-setup/README.md) | Terminé |
| 01 | [Installation et configuration de base](01-installation-base/README.md) | Terminé (mises à jour Windows partielles, voir dépannage 006) |
| 02 | [Active Directory Domain Services](02-active-directory/README.md) | Terminé |
| 03 | [DHCP et jonction d'un poste au domaine](03-dns-dhcp/README.md) | Terminé (reste : reconstruction du routeur, voir dépannage 012) |
| 04 | [Stratégies de groupe (GPO) et sécurité des comptes](04-gpo/README.md) | Terminé |
| 05 | [Serveur de fichiers, permissions NTFS (AGDLP) et lecteurs réseau](05-fichiers-permissions/README.md) | Terminé |
| 06 | [Sécurité et durcissement](06-securite-hardening/README.md) | Terminé |
| 07 | [Supervision et journaux](07-supervision/README.md) | Terminé, avec un point ouvert (collecte en temps réel non validée) |
| 08 | [Sauvegarde et restauration](08-sauvegarde-restauration/README.md) | Partiel : données sauvegardées et restaurées (validé) ; sauvegarde de l'annuaire en échec, non validée |
| 09 | [Services avancés](09-services-avances/README.md) (2e DC, IIS, WSUS) | 2e DC et IIS validés ; WSUS en étude seulement |
| Scripts | Automatisation PowerShell | Continu |

## Structure du dépôt

```
├── 00-lab-setup/ ... 09-services-avances/   documentation par phase
├── scripts/                                 scripts PowerShell commentés
├── docs/                                    architecture, adressage, dépannage
└── assets/                                  captures d'écran et schémas
```

## Avertissement

Toutes les adresses, noms et mots de passe de ce dépôt sont des valeurs de laboratoire fictives.

## Auteur

Ousmane Doumbia
