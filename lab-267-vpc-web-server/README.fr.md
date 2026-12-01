# Lab 267 – Créer un VPC et lancer un serveur web

🇬🇧 [English version](README.md)

## Le problème
Avant de déployer une application, il faut un réseau où la placer. Dans ce lab, j'ai construit un VPC réparti sur **deux zones de disponibilité**, avec des sous-réseaux publics et privés, puis j'ai lancé un serveur web dans un sous-réseau public et je l'ai rendu accessible depuis Internet.

## Architecture

![Architecture du VPC](diagram.fr.png)

| Composant | Rôle |
|---|---|
| **Lab VPC** `10.0.0.0/16` | Le réseau (65 536 adresses) |
| **Sous-réseaux publics** `10.0.0.0/24`, `10.0.2.0/24` | Un par zone de disponibilité, avec une route `0.0.0.0/0` vers la passerelle Internet |
| **Sous-réseaux privés** `10.0.1.0/24`, `10.0.3.0/24` | Un par zone de disponibilité, avec un accès sortant par la passerelle NAT |
| **Passerelle NAT** | Dans un sous-réseau public, pour que les serveurs privés téléchargent leurs mises à jour |
| **Web Security Group** | Autorise HTTP (port 80) depuis partout, rien d'autre en entrée |
| **Serveur web** | Dans *Public Subnet 2*, installe Apache et l'application au démarrage (user data) |

Chaque sous-réseau `/24` compte 256 adresses, dont 251 utilisables : AWS en réserve 5 dans chaque sous-réseau.

## Étape par étape

### 1. Le serveur web au bon endroit
Le serveur tourne dans le **Lab VPC**, dans **Public Subnet 2**, avec une adresse privée (`10.0.2.119`) et une adresse publique :

![Instance dans le sous-réseau public](captures/01-instance-in-public-subnet.png)

### 2. Le groupe de sécurité
Seul HTTP (port 80) est ouvert en entrée, avec la description *Permit web requests* :

![Groupe de sécurité qui autorise HTTP](captures/02-security-group-http.png)

### 3. Le script de démarrage (user data)
Au premier lancement, le serveur installe Apache, PHP et MySQL, puis télécharge l'application dans `/var/www/html/` :

![User data](captures/04-user-data.png)

## Un vrai problème résolu

| Étape | Ce qui s'est passé |
|---|---|
| **Symptôme** | Le navigateur affichait `ERR_CONNECTION_REFUSED` sur l'adresse publique du serveur. |
| **Ce que ça m'apprend** | *Refusé* n'est pas un *délai dépassé* : la requête **arrivait bien jusqu'au serveur**, donc la route, la passerelle Internet et le groupe de sécurité fonctionnaient. Mais **aucun service web ne répondait** sur le port 80. |
| **Correctif** | J'ai remplacé l'instance par une nouvelle, lancée avec le même script de démarrage. |
| **Vérification** | La page de l'application s'est chargée et affichait les métadonnées du serveur (ID d'instance, zone de disponibilité `us-west-2a`). |

![Connexion refusée](captures/03-connection-refused.png)

![Instances remplacées](captures/05-relaunched-instances.png)

![Application web en marche](captures/06-web-app-running.png)

**Ce que j'en retiens :** le message d'erreur du navigateur est un outil de diagnostic. Un **délai dépassé** pointe en général vers le réseau (route, groupe de sécurité, NACL) ; une **connexion refusée** veut dire que le réseau fonctionne et que le problème est sur le serveur lui-même (le service web ne tourne pas, ou n'est pas encore installé).

## Ce que je ferais différemment en production
- Placer les serveurs web dans les **sous-réseaux privés**, derrière un **équilibreur de charge** dans les sous-réseaux publics
- Utiliser un **groupe Auto Scaling** sur les deux zones de disponibilité plutôt qu'un seul serveur
- Ajouter **une passerelle NAT par zone de disponibilité**
- Autoriser **HTTPS** (443) avec un certificat, et rediriger HTTP vers HTTPS
- Vérifier le résultat du script de démarrage dans `/var/log/cloud-init-output.log`, ou l'envoyer vers **CloudWatch Logs**

---
*Projet réalisé dans le cadre du programme AWS re/Start. L'énoncé du lab appartient à AWS ; ce dossier contient mon propre travail et mes résultats.*
