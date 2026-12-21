<div align="center">

# ☁️ Cloud AWS — Architecture, Réseaux & Sécurité

Série de labs pratiques couvrant la conception réseau, la sécurité, la surveillance et le stockage sur **Amazon Web Services (AWS)**.

[⬅️ Retour au Portfolio principal](../README.md)

</div>

---

## 🎯 Objectifs

Ce dossier regroupe des travaux pratiques documentés étape par étape (avec schémas d'architecture et captures d'écran) autour des fondamentaux AWS :

* Concevoir et dépanner des architectures réseau isolées (**VPC**).
* Appliquer le principe du moindre privilège (**IAM**) et chiffrer les données.
* Mettre en place la traçabilité, la surveillance et la détection d'anomalies (**CloudTrail**, **CloudWatch**).
* Déployer des services managés et de l'hébergement statique (**S3**).

---

## 🗂️ Sommaire des Labs

### 🌐 Réseaux (`Réseaux/`)

| Lab | Description | Concepts & Services clés |
| --- | --- | --- |
| **[Création d'un VPC](./R%C3%A9seaux/Cr%C3%A9ation-VPC/README.md)** | Conception et déploiement complet d'un VPC isolé avec sous-réseaux publics et privés. | VPC, Subnets, Internet Gateway (IGW), Tables de routage |
| **[Dépannage d'un VPC](./R%C3%A9seaux/D%C3%A9pannage-d_un_VPC/README.md)** | Diagnostic et résolution de pannes de connectivité au sein d'un environnement réseau AWS. | Security Groups, NACLs, Routage, Troubleshooting |

---

### 🔐 Sécurité (`Security/`)

| Lab | Description | Concepts & Services clés |
| --- | --- | --- |
| **[Gestion des Identités (IAM)](./Security/Gestion-Identit%C3%A9-IAM/README.md)** | Mise en place d'une gestion fine des accès selon le principe du moindre privilège. | IAM Users, Groups, Roles, Policies |
| **[AWS CloudTrail & Journaux](./Security/AWS_CloudTrail_Jounaux/README.md)** | Activation de la journalisation des appels API et audit des actions effectuées sur le compte. | CloudTrail, Logs d'audit, Gouvernance |
| **[Surveillance d'Infrastructure AWS](./Security/Surveillance_Infrastructure_AWS/README.md)** | Supervision en temps réel des ressources via métriques, journaux et événements. | Amazon CloudWatch, Metrics, Logs, Events, Agent |
| **[Chiffrement des données](./Security/Chiffrement-des-donn%C3%A9es/README.md)** | Protection des données au repos et compréhension des mécanismes de chiffrement symétrique. | Chiffrement, Gestion des clés |
| **[Renforcement Réseaux](./Security/Renforcement-Reseaux/README.md)** | Durcissement des flux réseau et réduction de la surface d'attaque. | Hardening réseau, Filtrage |
| **[Renforcement Système](./Security/Renforcement-Syst%C3%A8me/README.md)** | Sécurisation des instances et bonnes pratiques de configuration système. | Hardening OS, Sécurité EC2 |
| **[Détection](./Security/D%C3%A9tection/README.md)** | Mise en place de mécanismes de détection d'activités suspectes. | Monitoring de sécurité, Alerting |
| **[Analyse](./Security/Analyse/README.md)** | Investigation et analyse des événements et journaux de sécurité. | Investigation, Analyse de logs |

---

### 🖥️ Serveur & Stockage (`Server/`)

| Lab | Description | Concepts & Services clés |
| --- | --- | --- |
| **[Créer un site web statique sur S3](./Server/Cr%C3%A9er_un%20site_web_sur_S3/README.md)** | Déploiement et hébergement d'un site web statique accessible publiquement via Amazon S3. | Amazon S3, Bucket Policies, Static Website Hosting |

---

## 🛠️ Services AWS mobilisés

![AWS](https://img.shields.io/badge/AWS-232F3E?style=flat-square&logo=amazon-aws&logoColor=white) ![Amazon VPC](https://img.shields.io/badge/Amazon_VPC-8C4FFF?style=flat-square&logo=amazon-aws&logoColor=white) ![AWS IAM](https://img.shields.io/badge/AWS_IAM-DD344C?style=flat-square&logo=amazon-aws&logoColor=white) ![Amazon S3](https://img.shields.io/badge/Amazon_S3-569A31?style=flat-square&logo=amazon-s3&logoColor=white) ![CloudWatch](https://img.shields.io/badge/CloudWatch-FF4F8B?style=flat-square&logo=amazon-cloudwatch&logoColor=white) ![CloudTrail](https://img.shields.io/badge/CloudTrail-E7157B?style=flat-square&logo=amazon-aws&logoColor=white)

---
