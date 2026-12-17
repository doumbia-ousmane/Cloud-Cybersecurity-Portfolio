# Scripts PowerShell

| Script | Rôle | Données |
|---|---|---|
| `New-DoumbiaUsers.ps1` | Création en masse des utilisateurs, rangement dans l'OU du service et ajout au groupe `GG_<service>` | `../data/utilisateurs.csv` |
| `Get-Bilan.ps1` | Bilan de santé d'un serveur (disponibilité, charge, mémoire, disques, services automatiques arrêtés, échecs 4625 sur 24 h, partages) ; écrit un rapport dans `C:\Rapports` et signale ERREUR en cas d'échec de lecture | aucune |

Propriétés du script : idempotent (relançable sans doublons), erreurs gérées par compte, mot de passe jamais écrit dans un fichier ni dans le dépôt.
Toutes les données sont fictives.
